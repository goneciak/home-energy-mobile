import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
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
            result.error ?? result.kind ?? 'UNKNOWN',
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
        _testMessage = l10n.notifTestRejected(failure.code);
      });
    } finally {
      if (mounted) setState(() => _sendingTest = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final push = ref.watch(pushLifecycleProvider);
    final installations =
        ref.watch(pushInstallationsProvider).value ?? const [];
    final prefs = ref.watch(notificationPreferencesProvider).value ?? const [];
    final overrides =
        ref.watch(notificationOverridesProvider).value ?? const [];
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
              ref
                  .read(pushLifecycleProvider.notifier)
                  .setEnabledForThisPhone(enabled),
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
            enabled: !_sendingTest && push.appInstallId != null,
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
          SectionHeader(l10n.notifGlobalSection),
          _TriStateSwitchTile(
            title: l10n.notifPushEnabled,
            value: globalOverride?.pushEnabled,
            onChanged: (next) => unawaited(
              ref
                  .read(notificationOverridesProvider.notifier)
                  .updateOverride(
                    NotificationOverrideInput(
                      scopeType: NotificationOverrideScope.global,
                      inAppEnabled: globalOverride?.inAppEnabled,
                      pushEnabled: next,
                      minSeverity: globalOverride?.minSeverity,
                    ),
                  ),
            ),
          ),
          _SeverityPickerTile(
            title: l10n.notifMinSeverity,
            value: globalOverride?.minSeverity,
            allowInherit: true,
            onChanged: (next) => unawaited(
              ref
                  .read(notificationOverridesProvider.notifier)
                  .updateOverride(
                    NotificationOverrideInput(
                      scopeType: NotificationOverrideScope.global,
                      inAppEnabled: globalOverride?.inAppEnabled,
                      pushEnabled: globalOverride?.pushEnabled,
                      minSeverity: next,
                    ),
                  ),
            ),
          ),
          SectionHeader(l10n.notifCategoriesSection),
          for (final category in NotificationCategory.known)
            _CategoryTile(
              category: category,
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
  const new({required this.category, required this.preference});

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

    return ExpansionTile(
      title: Text(notificationCategoryLabel(l10n, category)),
      subtitle: Text(
        '${pref.pushEnabled ? l10n.notifPushOn : l10n.notifPushOff}'
        ' · ${notificationSeverityLabel(l10n, pref.minSeverity)}',
      ),
      children: [
        SwitchListTile(
          title: Text(l10n.notifPushEnabled),
          value: pref.pushEnabled,
          onChanged: (value) => unawaited(
            ref
                .read(notificationPreferencesProvider.notifier)
                .updatePatch(
                  NotificationPreferencePatch(
                    category: category,
                    pushEnabled: value,
                  ),
                ),
          ),
        ),
        SwitchListTile(
          title: Text(l10n.notifInAppEnabled),
          value: pref.inAppEnabled,
          onChanged: (value) => unawaited(
            ref
                .read(notificationPreferencesProvider.notifier)
                .updatePatch(
                  NotificationPreferencePatch(
                    category: category,
                    inAppEnabled: value,
                  ),
                ),
          ),
        ),
        _SeverityPickerTile(
          title: l10n.notifMinSeverity,
          value: pref.minSeverity,
          allowInherit: false,
          onChanged: (next) {
            if (next == null) return;
            unawaited(
              ref
                  .read(notificationPreferencesProvider.notifier)
                  .updatePatch(
                    NotificationPreferencePatch(
                      category: category,
                      minSeverity: next,
                    ),
                  ),
            );
          },
        ),
        ListTile(
          title: Text(l10n.notifQuietHours),
          subtitle: Text('$quietLabel · ${l10n.notifQuietHoursCriticalNote}'),
          trailing: Switch(
            value: pref.quietStartMin != null && pref.quietEndMin != null,
            onChanged: (enabled) => unawaited(
              ref
                  .read(notificationPreferencesProvider.notifier)
                  .updatePatch(
                    NotificationPreferencePatch(
                      category: category,
                      clearQuietHours: !enabled,
                      quietStartMin: enabled ? 1320 : null,
                      quietEndMin: enabled ? 360 : null,
                      utcOffsetMin: DateTime.now().timeZoneOffset.inMinutes,
                    ),
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScopeOverrideTile extends ConsumerWidget {
  const new({
    required this.title,
    required this.scopeType,
    required this.scopeId,
    required this.current,
  });

  final String title;
  final NotificationOverrideScope scopeType;
  final String scopeId;
  final NotificationOverride? current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return _TriStateSwitchTile(
      title: title,
      subtitle: current?.pushEnabled == null
          ? l10n.notifInherit
          : (current!.pushEnabled! ? l10n.notifPushOn : l10n.notifPushOff),
      value: current?.pushEnabled,
      onChanged: (next) => unawaited(
        ref
            .read(notificationOverridesProvider.notifier)
            .updateOverride(
              NotificationOverrideInput(
                scopeType: scopeType,
                scopeId: scopeId,
                inAppEnabled: current?.inAppEnabled,
                pushEnabled: next,
                minSeverity: current?.minSeverity,
              ),
            ),
      ),
    );
  }
}

class _TriStateSwitchTile extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool? value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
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
  final ValueChanged<NotificationSeverity?> onChanged;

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
