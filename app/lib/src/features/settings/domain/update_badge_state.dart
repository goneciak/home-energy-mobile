import 'package:gi_core_api/gi_core_api.dart';

/// What `GET /appliance/updates/status` says about a pending appliance
/// update, reduced to what the app shows. Read-only: the app never checks
/// for or installs updates.
sealed class UpdateBadgeState {
  const new();

  /// Derives the state from [status]. An update counts as available only
  /// when the last check says so (`lastCheck.updateAvailable`); `lastError`
  /// is free text that may be stale and never decides anything here.
  factory from(ApplianceUpdateStatus status) {
    final check = status.lastCheck;
    if (!status.configured || check == null) return const UpdatesUnknown();
    if (!check.updateAvailable) {
      return UpdatesUpToDate(checkedAt: check.checkedAt);
    }
    return UpdatesAvailable(
      checkedAt: check.checkedAt,
      services: [
        for (final service in check.services)
          if (service.updateAvailable) service,
      ],
    );
  }

  /// Whether the "update available" badge is shown.
  bool get isAvailable => this is UpdatesAvailable;
}

/// Not configured on the appliance, or no check has run yet.
final class UpdatesUnknown extends UpdateBadgeState {
  const new();
}

/// The last check found nothing new.
final class UpdatesUpToDate extends UpdateBadgeState {
  const new({required this.checkedAt});

  final DateTime checkedAt;
}

/// The last check found an update for [services] (possibly none listed).
final class UpdatesAvailable extends UpdateBadgeState {
  const new({required this.checkedAt, required this.services});

  final DateTime checkedAt;
  final List<ServiceUpdateStatus> services;
}
