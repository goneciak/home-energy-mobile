import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/core/widgets/section_header.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/devices/application/device_list_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/notifications/application/notifications_providers.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/notifications/domain/effective_notification_preference.dart';
import 'package:gi_home/src/features/notifications/domain/push_registration_state.dart';
import 'package:gi_home/src/features/notifications/presentation/notification_action.dart';
import 'package:gi_home/src/features/notifications/presentation/notification_labels.dart';
import 'package:material_ui/material_ui.dart';

/// Notification settings: this phone's push status & test push button,
/// registered phones, global overrides, per-category preferences with quiet
/// hours, and per-home / per-device overrides.
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _sendingTest = false;
  String? _testMessage;
  MessageTone _testTone = MessageTone.info;

  Future<void> _sendTest() async {
    final client = ref.read(giCoreClientProvider);
    final installId = ref.read(pushInstallStoreProvider).installId;
    final l10n = context.l10n;
    if (client == null || installId == null) return;
    setState(() {
      _sendingTest = true;
      _testMessage = null;
    });
    try {
      final result = await client.testPushInstallation(installId);
      if (!mounted) return;
      if (result.accepted) {
        setState(() {
          _testTone = MessageTone.info;
          _testMessage = l10n.notifTestAccepted;
        });
      } else {
        if (result.needsTokenRefresh) {
          unawaited(
            ref.read(pushLifecycleProvider.notifier).reregisterFreshToken(),
          );
        }
        setState(() {
          _testTone = MessageTone.warning;
          _testMessage = l10n.notifTestRejected(
            _testReason(l10n, result.error, result.kind),
          );
        });
      }
    } on RateLimitedFailure {
      if (!mounted) return;
      setState(() {
        _testTone = MessageTone.warning;
        _testMessage = l10n.notifTestTooFrequent;
      });
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _testTone = MessageTone.error;
        _testMessage = l10n.notifTestRejected(
          failure.code == GiErrorCodes.pushInstallationNotFound
              ? l10n.notifTestErrNotRegistered
              : failureMessage(l10n, failure),
        );
      });
    } finally {
      if (mounted) setState(() => _sendingTest = false);
    }
  }

  /// What a provider verdict of the test means (contract §10).
  static String _testReason(
    AppLocalizations l10n,
    String? error,
    String? kind,
  ) => switch (error) {
    'SUPERVISOR_UNREACHABLE' ||
    'CLOUD_UNREACHABLE' => l10n.notifTestErrUnreachable,
    'APPLIANCE_NOT_CLAIMED' ||
    'CERTIFICATE_REVOKED' => l10n.notifTestErrNotClaimed,
    'PUSH_NOT_CONFIGURED' ||
    'PUSH_PROVIDER_NOT_CONFIGURED' ||
    'PROVIDER_PLATFORM_MISMATCH' => l10n.notifTestErrNotConfigured,
    'PUSH_NOT_ENTITLED' => l10n.notifTestErrNotEntitled,
    'PUSH_RATE_LIMITED' => l10n.notifTestErrRateLimited,
    'TOKEN_INVALIDATED' => l10n.notifTestErrToken,
    _ when kind == 'INVALID_TOKEN' => l10n.notifTestErrToken,
    _ => l10n.notifTestErrProvider,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final push = ref.watch(pushLifecycleProvider);
    final installations =
        ref.watch(pushInstallationsProvider).value ?? const [];
    final prefsAsync = ref.watch(notificationPreferencesProvider);
    final overridesAsync = ref.watch(notificationOverridesProvider);
    final prefs = prefsAsync.value ?? const [];
    final overrides = overridesAsync.value ?? const [];
    // Nothing is editable before the server values are known: a write made
    // from defaults would replace them.
    final prefsReady = prefsAsync.hasValue && !prefsAsync.hasError;
    final overridesReady = overridesAsync.hasValue && !overridesAsync.hasError;
    final loadError = prefsAsync.error ?? overridesAsync.error;
    void save(NotificationOverrideInput input) => unawaited(
      runNotificationAction(
        context,
        () => ref
            .read(notificationOverridesProvider.notifier)
            .updateOverride(input),
      ),
    );
    final homes = ref.watch(homeContextProvider);
    final devices = ref.watch(deviceListProvider).data?.value ?? const [];
    final store = ref.watch(pushInstallStoreProvider);

    final homeList = switch (homes) {
      HomesActive(:final homes) || HomesNeedSelection(:final homes) => homes,
      _ => const <HomeSummary>[],
    };

    final globalOverride = overrides
        .where(
          (o) =>
              o.scopeType == NotificationOverrideScope.global &&
              o.category == '*',
        )
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notifSettingsTitle)),
      body: ListView(
        padding: EdgeInsets.only(bottom: tokens.gap * 3),
        children: [
          SectionHeader(l10n.notifThisPhoneSection),
          if (push.isSystemDisabled)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.gap),
              child: MessageBanner(
                tone: MessageTone.warning,
                message: l10n.notifSystemDisabledBanner,
              ),
            ),
          if (push.bridgeStatus == PushBridgeStatus.notConfigured)
            Padding(
              padding: EdgeInsets.fromLTRB(tokens.gap, 8, tokens.gap, 0),
              child: MessageBanner(
                tone: MessageTone.info,
                message: l10n.notifFirebaseNotConfigured,
              ),
            ),
          if (push.syncStatus == PushSyncStatus.pendingRetry ||
              push.syncStatus == PushSyncStatus.failed)
            Padding(
              padding: EdgeInsets.fromLTRB(tokens.gap, 8, tokens.gap, 0),
              child: MessageBanner(
                tone: MessageTone.warning,
                message: l10n.notifRegistrationErrorBanner,
              ),
            ),
          SwitchListTile(
            key: const ValueKey('notif-phone-toggle'),
            title: Text(l10n.notifEnableOnPhone),
            subtitle: Text(_syncLabel(l10n, push.syncStatus)),
            value: !store.disabledByUser && push.isPermissionGranted,
            onChanged: (enabled) => unawaited(
              runNotificationAction(
                context,
                () => ref
                    .read(pushLifecycleProvider.notifier)
                    .setEnabledForThisPhone(enabled),
              ),
            ),
          ),
          if (push.isSystemDisabled)
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(l10n.notifOpenSystemSettings),
              onTap: () => unawaited(
                ref
                    .read(pushMessagingBridgeProvider)
                    .openNotificationSettings(),
              ),
            ),
          ListTile(
            key: const ValueKey('notif-send-test'),
            leading: _sendingTest
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_outlined),
            title: Text(l10n.notifSendTest),
            subtitle: Text(l10n.notifSendTestSubtitle),
            enabled:
                !_sendingTest &&
                push.appInstallId != null &&
                push.syncStatus == PushSyncStatus.registered,
            onTap: () => unawaited(_sendTest()),
          ),
          if (_testMessage != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.gap),
              child: MessageBanner(tone: _testTone, message: _testMessage!),
            ),
          if (installations.isNotEmpty) ...[
            SectionHeader(l10n.notifRegisteredPhonesSection),
            for (final inst in installations)
              ListTile(
                leading: Icon(
                  inst.platform == PushPlatform.ios
                      ? Icons.phone_iphone
                      : Icons.phone_android,
                  color: inst.invalidated ? tokens.warning : null,
                ),
                title: Text(
                  '${inst.platform.wireValue} · ${inst.provider.wireValue}'
                  '${inst.appInstallId == push.appInstallId ? ' '
                            '(${l10n.notifThisDeviceTag})' : ''}',
                ),
                subtitle: Text(
                  inst.invalidated
                      ? l10n.notifTokenInvalidated
                      : inst.appVersion ?? inst.appInstallId,
                ),
              ),
          ],
          if (loadError != null)
            Padding(
              padding: EdgeInsets.fromLTRB(tokens.gap, 8, tokens.gap, 0),
              child: MessageBanner(
                message: failureMessage(l10n, loadError),
                action: TextButton(
                  key: const ValueKey('notif-settings-retry'),
                  onPressed: () => ref
                    ..invalidate(notificationPreferencesProvider)
                    ..invalidate(notificationOverridesProvider),
                  child: Text(l10n.actionRetry),
                ),
              ),
            ),
          SectionHeader(l10n.notifGlobalSection),
          _TriStateSwitchTile(
            title: l10n.notifPushEnabled,
            value: globalOverride?.pushEnabled,
            onChanged: overridesReady
                ? (next) => save(
                    NotificationOverrideInput(
                      scopeType: NotificationOverrideScope.global,
                      inAppEnabled: globalOverride?.inAppEnabled,
                      pushEnabled: next,
                      minSeverity: globalOverride?.minSeverity,
                    ),
                  )
                : null,
          ),
          _TriStateSwitchTile(
            title: l10n.notifInAppEnabled,
            value: globalOverride?.inAppEnabled,
            onChanged: overridesReady
                ? (next) => save(
                    NotificationOverrideInput(
                      scopeType: NotificationOverrideScope.global,
                      inAppEnabled: next,
                      pushEnabled: globalOverride?.pushEnabled,
                      minSeverity: globalOverride?.minSeverity,
                    ),
                  )
                : null,
          ),
          _SeverityPickerTile(
            title: l10n.notifMinSeverity,
            value: globalOverride?.minSeverity,
            allowInherit: true,
            onChanged: overridesReady
                ? (next) => save(
                    NotificationOverrideInput(
                      scopeType: NotificationOverrideScope.global,
                      inAppEnabled: globalOverride?.inAppEnabled,
                      pushEnabled: globalOverride?.pushEnabled,
                      minSeverity: next,
                    ),
                  )
                : null,
          ),
          SectionHeader(l10n.notifCategoriesSection),
          for (final category in NotificationCategory.known)
            _CategoryTile(
              category: category,
              enabled: prefsReady,
              preference: prefs
                  .where((p) => p.category == category)
                  .firstOrNull,
            ),
          if (homeList.isNotEmpty) ...[
            SectionHeader(l10n.notifHomesSection),
            for (final home in homeList)
              _ScopeOverrideTile(
                title: home.name,
                scopeType: NotificationOverrideScope.home,
                scopeId: home.id,
                enabled: overridesReady,
                onSave: save,
                current: overrides
                    .where(
                      (o) =>
                          o.scopeType == NotificationOverrideScope.home &&
                          o.scopeId == home.id &&
                          o.category == '*',
                    )
                    .firstOrNull,
              ),
          ],
          if (devices.isNotEmpty) ...[
            SectionHeader(l10n.notifDevicesSection),
            for (final device in devices)
              _ScopeOverrideTile(
                title: device.name,
                scopeType: NotificationOverrideScope.device,
                scopeId: device.id,
                enabled: overridesReady,
                onSave: save,
                current: overrides
                    .where(
                      (o) =>
                          o.scopeType == NotificationOverrideScope.device &&
                          o.scopeId == device.id &&
                          o.category == '*',
                    )
                    .firstOrNull,
              ),
          ],
        ],
      ),
    );
  }

  static String _syncLabel(AppLocalizations l10n, PushSyncStatus status) =>
      switch (status) {
        PushSyncStatus.registered => l10n.notifSyncRegistered,
        PushSyncStatus.registering => l10n.commonLoading,
        PushSyncStatus.invalidated => l10n.notifTokenInvalidated,
        PushSyncStatus.pendingRetry => l10n.notifSyncPendingRetry,
        PushSyncStatus.routeAbsent => l10n.notifUnsupportedTitle,
        PushSyncStatus.failed => l10n.notifRegistrationErrorBanner,
        PushSyncStatus.unregistered => l10n.notifSyncUnregistered,
      };
}

class _CategoryTile extends ConsumerWidget {
  const new({
    required this.category,
    required this.preference,
    required this.enabled,
  });

  final bool enabled;

  final NotificationCategory category;
  final NotificationPreference? preference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pref =
        preference ??
        NotificationPreference(
          category: category,
          inAppEnabled: true,
          pushEnabled: true,
          minSeverity: NotificationSeverity.info,
        );
    final quietLabel = pref.quietStartMin != null && pref.quietEndMin != null
        ? '${formatMinutesOfDay(pref.quietStartMin!)}–'
              '${formatMinutesOfDay(pref.quietEndMin!)}'
        : l10n.notifQuietHoursOff;

    void patch(NotificationPreferencePatch patch) => unawaited(
      runNotificationAction(
        context,
        () => ref
            .read(notificationPreferencesProvider.notifier)
            .updatePatch(patch),
      ),
    );
    int offset() => ref.read(clockProvider)().timeZoneOffset.inMinutes;
    final quietStart = pref.quietStartMin;
    final quietEnd = pref.quietEndMin;

    Future<void> pickTime({required bool start}) async {
      final current = start ? quietStart! : quietEnd!;
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      );
      if (picked == null || !context.mounted) return;
      final minutes = picked.hour * 60 + picked.minute;
      patch(
        NotificationPreferencePatch(
          category: category,
          quietStartMin: start ? minutes : quietStart,
          quietEndMin: start ? quietEnd : minutes,
          utcOffsetMin: offset(),
        ),
      );
    }

    return ExpansionTile(
      enabled: enabled,
      title: Text(notificationCategoryLabel(l10n, category)),
      subtitle: enabled
          ? Text(
              '${pref.pushEnabled ? l10n.notifPushOn : l10n.notifPushOff}'
              ' · ${notificationSeverityLabel(l10n, pref.minSeverity)}',
            )
          : null,
      children: [
        SwitchListTile(
          title: Text(l10n.notifPushEnabled),
          value: pref.pushEnabled,
          onChanged: (value) => patch(
            NotificationPreferencePatch(category: category, pushEnabled: value),
          ),
        ),
        SwitchListTile(
          title: Text(l10n.notifInAppEnabled),
          value: pref.inAppEnabled,
          onChanged: (value) => patch(
            NotificationPreferencePatch(
              category: category,
              inAppEnabled: value,
            ),
          ),
        ),
        _SeverityPickerTile(
          title: l10n.notifMinSeverity,
          value: pref.minSeverity,
          allowInherit: false,
          onChanged: (next) {
            if (next == null) return;
            patch(
              NotificationPreferencePatch(
                category: category,
                minSeverity: next,
              ),
            );
          },
        ),
        ListTile(
          title: Text(l10n.notifQuietHours),
          subtitle: Text('$quietLabel · ${l10n.notifQuietHoursCriticalNote}'),
          trailing: Switch(
            value: quietStart != null && quietEnd != null,
            onChanged: (on) => patch(
              NotificationPreferencePatch(
                category: category,
                clearQuietHours: !on,
                quietStartMin: on ? 1320 : null,
                quietEndMin: on ? 360 : null,
                utcOffsetMin: offset(),
              ),
            ),
          ),
        ),
        if (quietStart != null && quietEnd != null) ...[
          ListTile(
            key: ValueKey('notif-quiet-start-${category.name}'),
            title: Text(l10n.notifQuietHoursStart),
            trailing: Text(formatMinutesOfDay(quietStart)),
            onTap: () => unawaited(pickTime(start: true)),
          ),
          ListTile(
            key: ValueKey('notif-quiet-end-${category.name}'),
            title: Text(l10n.notifQuietHoursEnd),
            trailing: Text(formatMinutesOfDay(quietEnd)),
            onTap: () => unawaited(pickTime(start: false)),
          ),
        ],
      ],
    );
  }
}

class _ScopeOverrideTile extends StatelessWidget {
  const new({
    required this.title,
    required this.scopeType,
    required this.scopeId,
    required this.current,
    required this.enabled,
    required this.onSave,
  });

  final String title;
  final NotificationOverrideScope scopeType;
  final String scopeId;
  final NotificationOverride? current;
  final bool enabled;
  final ValueChanged<NotificationOverrideInput> onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final push = current?.pushEnabled;
    final inApp = current?.inAppEnabled;
    final severity = current?.minSeverity;

    void save({bool? push, bool? inApp, NotificationSeverity? severity}) =>
        onSave(
          NotificationOverrideInput(
            scopeType: scopeType,
            scopeId: scopeId,
            inAppEnabled: inApp,
            pushEnabled: push,
            minSeverity: severity,
          ),
        );

    return ExpansionTile(
      key: ValueKey('notif-scope-$scopeId'),
      enabled: enabled,
      title: Text(title),
      subtitle: enabled
          ? Text(
              push == null
                  ? l10n.notifInherit
                  : (push ? l10n.notifPushOn : l10n.notifPushOff),
            )
          : null,
      children: [
        _TriStateSwitchTile(
          title: l10n.notifPushEnabled,
          value: push,
          onChanged: (next) =>
              save(push: next, inApp: inApp, severity: severity),
        ),
        _TriStateSwitchTile(
          title: l10n.notifInAppEnabled,
          value: inApp,
          onChanged: (next) =>
              save(push: push, inApp: next, severity: severity),
        ),
        _SeverityPickerTile(
          title: l10n.notifMinSeverity,
          value: severity,
          allowInherit: true,
          onChanged: (next) => save(push: push, inApp: inApp, severity: next),
        ),
      ],
    );
  }
}

class _TriStateSwitchTile extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool? value;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      title: Text(title),
      trailing: DropdownButton<bool?>(
        value: value,
        onChanged: onChanged,
        items: [
          DropdownMenuItem<bool?>(child: Text(l10n.notifInherit)),
          DropdownMenuItem<bool?>(value: true, child: Text(l10n.notifPushOn)),
          DropdownMenuItem<bool?>(value: false, child: Text(l10n.notifPushOff)),
        ],
      ),
    );
  }
}

class _SeverityPickerTile extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.allowInherit,
    required this.onChanged,
  });

  final String title;
  final NotificationSeverity? value;
  final bool allowInherit;
  final ValueChanged<NotificationSeverity?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      title: Text(title),
      trailing: DropdownButton<NotificationSeverity?>(
        value: value,
        onChanged: onChanged,
        items: [
          if (allowInherit)
            DropdownMenuItem<NotificationSeverity?>(
              child: Text(l10n.notifInherit),
            ),
          for (final severity in NotificationSeverity.known)
            DropdownMenuItem<NotificationSeverity?>(
              value: severity,
              child: Text(notificationSeverityLabel(l10n, severity)),
            ),
        ],
      ),
    );
  }
}
