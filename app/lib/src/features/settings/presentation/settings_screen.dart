import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/config/config_providers.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/core/widgets/section_header.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/connection_router.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/appliance/presentation/change_appliance_dialog.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/auth/application/switch_user_controller.dart';
import 'package:gi_home/src/features/automations/application/automations_notifier.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/diagnostics/presentation/diagnostic_report_tile.dart';
import 'package:gi_home/src/features/experimental/presentation/experimental_features_screen.dart';
import 'package:gi_home/src/features/homes/presentation/home_picker.dart';
import 'package:gi_home/src/features/pairing/presentation/add_device_entry.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:gi_home/src/features/settings/application/settings_providers.dart';
import 'package:gi_home/src/features/settings/presentation/language_tile.dart';
import 'package:gi_home/src/features/settings/presentation/switch_user_dialog.dart';
import 'package:gi_home/src/features/settings/presentation/updates_card.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Ustawienia" (plan §20 M2 item 6): appliance (name, address, the HTTP
/// indicator, best-effort software version and time zone for the roles
/// allowed to read them), account (role, session expiry, logout, switch
/// user), change appliance, language, app version, open-source licences,
/// diagnostic report.
class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  /// The address in use, how it is protected, and the GI Cloud actions.
  List<Widget> _connectionTiles(
    BuildContext context,
    WidgetRef ref,
    ApplianceProfile profile,
  ) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final relayed = profile.isRouted
        ? ref.watch(activeRouteProvider) is RouteRelay
        : !profile.hasLan;
    final address = relayed
        ? ApplianceAddress.parse(profile.remoteUrl ?? profile.baseUrl)
        : profile.address;
    final cloudSignedOut =
        profile.remote != null &&
        ref.watch(activeRemoteStateProvider) ==
            RemoteAccessState.signInRequired;
    return [
      ListTile(
        leading: const Icon(Icons.router_outlined),
        title: Text(l10n.settingsApplianceAddress),
        subtitle: Text(address.authority, style: GiFonts.monospace()),
      ),
      ListTile(
        leading: Icon(
          address.isCleartext ? Icons.lock_open_outlined : Icons.lock_outline,
          color: address.isCleartext ? tokens.warning : tokens.teal,
        ),
        title: Text(
          address.isCleartext ? l10n.settingsCleartext : l10n.settingsEncrypted,
        ),
        subtitle: Text(
          profile.remote == null
              ? l10n.settingsLanOnly
              : relayed
              ? l10n.remoteBadge
              : l10n.settingsHomeFirst,
        ),
      ),
      if (profile.remote == null)
        ListTile(
          key: const ValueKey('settings-add-remote'),
          leading: const Icon(Icons.cloud_outlined),
          title: Text(l10n.settingsAddRemote),
          subtitle: Text(l10n.settingsAddRemoteSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(context.push(AppRoutes.remoteConnect)),
        ),
      if (profile.remote != null && !profile.hasLan)
        ListTile(
          key: const ValueKey('settings-use-home-wifi'),
          leading: const Icon(Icons.wifi),
          title: Text(l10n.settingsUseHomeWifi),
          subtitle: Text(l10n.settingsUseHomeWifiSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(context.push(AppRoutes.findAppliance)),
        ),
      // At home nothing else offers it.
      if (cloudSignedOut)
        ListTile(
          key: const ValueKey('settings-cloud-sign-in'),
          leading: const Icon(Icons.cloud_outlined),
          title: Text(l10n.settingsCloudSignIn),
          subtitle: Text(l10n.remoteErrorSignInRequired),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(context.push(AppRoutes.cloudSignIn)),
        ),
      if (profile.remote != null && !cloudSignedOut)
        ListTile(
          key: const ValueKey('settings-cloud-sign-out'),
          leading: const Icon(Icons.cloud_off_outlined),
          title: Text(l10n.remoteSignOut),
          subtitle: Text(
            profile.hasLan
                ? l10n.remoteSignOutHomeOnlySubtitle
                : l10n.remoteSignOutSubtitle,
          ),
          onTap: () =>
              unawaited(ref.read(activeRemoteSessionProvider)?.signOut()),
        ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final profile = ref.watch(applianceProfileProvider);
    final user = ref.watch(currentUserProvider);
    final appInfo = ref.watch(appInfoProvider);
    final sessionExpiry = ref.watch(sessionExpiryProvider);
    final coreVersion = ref.watch(applianceRunningVersionProvider).value;
    final system = ref.watch(systemSettingsProvider).value;

    Future<void> logout() async {
      final result = await ref.read(authSessionProvider.notifier).logout();
      if (!result.serverSessionEnded && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          localizedSnackBar((l10n) => l10n.settingsLogoutLocalOnly),
        );
      }
    }

    Future<void> switchUser(String email) async {
      final confirmed = await confirmSwitchUser(context, email: email);
      if (!confirmed || !context.mounted) return;
      // The login screen replaces this one; the message is shown there.
      final messenger = ScaffoldMessenger.of(context);
      final result = await ref
          .read(switchUserControllerProvider.notifier)
          .switchUser();
      if (!result.serverSessionEnded) {
        // Worded when it shows: the login screen it appears on may be in
        // another language than this screen (plan §13.2).
        messenger.showSnackBar(
          localizedSnackBar((l10n) => l10n.settingsLogoutLocalOnly),
        );
      }
    }

    Future<void> changeAppliance() async {
      final confirmed = await confirmChangeAppliance(
        context,
        applianceLabel: profile?.displayName ?? '',
        canLogOut: user != null,
      );
      if (confirmed && context.mounted) {
        await ref.read(authSessionProvider.notifier).forgetAppliance();
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: EdgeInsets.symmetric(vertical: tokens.gap / 2),
        children: [
          if (profile != null) ...[
            SectionHeader(l10n.settingsApplianceSection),
            ListTile(
              leading: const Icon(Icons.local_fire_department_outlined),
              title: Text(l10n.settingsApplianceName),
              subtitle: Text(profile.displayName),
            ),
            ..._connectionTiles(context, ref, profile),
            if (coreVersion != null)
              ListTile(
                key: const ValueKey('settings-core-version'),
                leading: const Icon(Icons.memory_outlined),
                title: Text(l10n.settingsCoreVersion),
                subtitle: Text(l10n.settingsCoreVersionSubtitle(coreVersion)),
              ),
            if (system != null)
              ListTile(
                key: const ValueKey('settings-timezone'),
                leading: const Icon(Icons.public),
                title: Text(l10n.settingsTimezone),
                subtitle: Text(system.timezone),
              ),
          ],
          if (user != null) ...[
            SectionHeader(l10n.settingsAccountSection),
            // The way to "Profil i bezpieczeństwo" (plan §20 M3.5).
            ListTile(
              key: const ValueKey('settings-account'),
              leading: const Icon(Icons.manage_accounts_outlined),
              title: Text(l10n.settingsAccountManage),
              subtitle: Text([user.firstName, ?user.lastName].join(' ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(AppRoutes.account)),
            ),
            ListTile(
              leading: const Icon(Icons.alternate_email),
              title: Text(l10n.settingsUserEmail),
              subtitle: Text(user.email),
            ),
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(l10n.settingsUserRole),
              subtitle: Text(roleLabel(l10n, user.role)),
            ),
            if (sessionExpiry != null)
              ListTile(
                key: const ValueKey('settings-session-expiry'),
                leading: Icon(
                  Icons.schedule,
                  color: sessionExpiry.isWarning ? tokens.warning : null,
                ),
                title: Text(
                  l10n.settingsSessionValidUntil(
                    sessionExpiry.expiresAt.toLocal(),
                  ),
                ),
                subtitle: sessionExpiry.daysLeft == null
                    ? null
                    : Text(
                        l10n.settingsSessionRenewSoon(sessionExpiry.daysLeft!),
                      ),
              ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.settingsLogout),
              onTap: logout,
            ),
            ListTile(
              key: const ValueKey('settings-switch-user'),
              leading: const Icon(Icons.switch_account_outlined),
              title: Text(l10n.settingsSwitchUser),
              subtitle: Text(l10n.settingsSwitchUserSubtitle),
              onTap: () => switchUser(user.email),
            ),
          ],
          if (ActiveHomeTile.isShown(ref)) ...[
            SectionHeader(l10n.homesSection),
            const ActiveHomeTile(),
            ListTile(
              key: const ValueKey('settings-homes'),
              minTileHeight: 56,
              leading: const Icon(Icons.group_outlined),
              title: Text(l10n.homesManageEntryTitle),
              subtitle: Text(l10n.homesManageEntrySubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(AppRoutes.homesManage)),
            ),
          ],
          const UpdatesCard(),
          const AddDeviceEntry(key: ValueKey('settings-add-device')),
          ListTile(
            key: const ValueKey('settings-rooms'),
            leading: const Icon(Icons.meeting_room_outlined),
            title: Text(l10n.roomsTitle),
            subtitle: Text(l10n.settingsRoomsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(context.push(AppRoutes.rooms)),
          ),
          if (ref.watch(automationsAllowedProvider))
            ListTile(
              key: const ValueKey('settings-automations'),
              leading: const Icon(Icons.auto_mode_outlined),
              title: Text(l10n.automationsTitle),
              subtitle: Text(l10n.settingsAutomationsSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(AppRoutes.automations)),
            ),
          // The demo has no saved appliances; leaving it is its only change.
          if (ref.watch(isDemoProvider))
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text(l10n.settingsChangeAppliance),
              onTap: changeAppliance,
            )
          else
            ListTile(
              key: const ValueKey('settings-instances'),
              leading: const Icon(Icons.swap_horiz),
              title: Text(l10n.instancesTitle),
              subtitle: Text(l10n.instancesSettingsSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(AppRoutes.instances)),
            ),
          SectionHeader(l10n.settingsAppSection),
          ListTile(
            key: const ValueKey('settings-notifications'),
            leading: const Icon(Icons.notifications_outlined),
            title: Text(l10n.notifSettingsTitle),
            subtitle: Text(l10n.notifSettingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                unawaited(context.push(AppRoutes.notificationSettings)),
          ),
          const LanguageTile(),
          const _AppVersionTile(),
          ListTile(
            key: const ValueKey('settings-licenses'),
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.settingsLicenses),
            subtitle: Text(l10n.settingsLicensesSubtitle),
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
              applicationVersion: l10n.settingsAppVersionValue(
                appInfo.version,
                appInfo.buildNumber,
              ),
            ),
          ),
          const DiagnosticReportTile(),
        ],
      ),
    );
  }
}

/// The app version. In dev and beta, tapping it
/// [ExperimentalFeaturesScreen.versionTapsToOpen] times opens the hidden
/// experimental features screen; in prod it is not tappable.
class _AppVersionTile extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_AppVersionTile> createState() => _AppVersionTileState();
}

class _AppVersionTileState extends ConsumerState<_AppVersionTile> {
  var _taps = 0;

  void _onTap() {
    if (++_taps < ExperimentalFeaturesScreen.versionTapsToOpen) return;
    _taps = 0;
    unawaited(context.push(AppRoutes.experimental));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appInfo = ref.watch(appInfoProvider);
    final opensExperimental = ref.watch(appFlavorProvider).allowsFlagOverrides;
    return ListTile(
      key: const ValueKey('settings-app-version'),
      leading: const Icon(Icons.info_outline),
      title: Text(l10n.settingsAppVersion),
      subtitle: Text(
        l10n.settingsAppVersionValue(appInfo.version, appInfo.buildNumber),
        style: GiFonts.monospace(),
      ),
      onTap: opensExperimental ? _onTap : null,
    );
  }
}

/// Human-readable role name.
String roleLabel(AppLocalizations l10n, UserRole role) => switch (role) {
  UserRole.owner => l10n.roleOwner,
  UserRole.admin => l10n.roleAdmin,
  UserRole.user => l10n.roleUser,
  UserRole.service => l10n.roleService,
  UserRole.unknown => l10n.roleUnknown,
};
