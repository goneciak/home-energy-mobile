import 'package:freezed_annotation/freezed_annotation.dart';

part 'system_models.freezed.dart';
part 'system_models.g.dart';

/// `GET /health/live`.
@freezed
abstract class HealthLive with _$HealthLive {
  const factory({required String status}) = _HealthLive;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$HealthLiveFromJson(json);

  bool get isLive => status == 'ok';
}

/// `GET /setup/status` (public). `initializedAt` + `deviceName` form the
/// appliance fingerprint (plan §9.3).
@freezed
abstract class SetupStatus with _$SetupStatus {
  const factory({
    required bool initialized,
    DateTime? initializedAt,
    String? deviceName,
    String? locale,
    String? timezone,
  }) = _SetupStatus;

  factory fromJson(Map<String, dynamic> json) => _$SetupStatusFromJson(json);
}

/// `{items, page, limit, total, totalPages}` wrapper used by paginated lists.
@Freezed(genericArgumentFactories: true)
abstract class ListPage<T> with _$ListPage<T> {
  const factory({
    required List<T> items,
    required int page,
    required int limit,
    required int total,
    required int totalPages,
  }) = _ListPage<T>;

  const new _();

  factory fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$ListPageFromJson(json, fromJsonT);

  /// Whether the server holds more items than this page returned.
  bool get isTruncated => page < totalPages;
}

/// `GET /settings/system` (`SystemSettingsDto`).
@freezed
abstract class SystemSettings with _$SystemSettings {
  const factory({
    required String locale,
    required String timezone,
    String? deviceName,
  }) = _SystemSettings;

  factory fromJson(Map<String, dynamic> json) => _$SystemSettingsFromJson(json);
}

/// `GET /appliance/updates/status` (`ApplianceUpdateStatus` in
/// `appliance-update.service.ts`). Everything but [configured] is `null`
/// until the first check or install.
@freezed
abstract class ApplianceUpdateStatus with _$ApplianceUpdateStatus {
  const factory({
    required bool configured,
    UpdateCheckResult? lastCheck,
    UpdateInstallResult? lastInstall,
    String? lastError,

    /// The latest update operations, newest first; `null` from a GI Core
    /// that does not record them.
    List<UpdateHistoryEntry>? history,

    /// The operation running right now; `null` when idle or not reported.
    @JsonKey(unknownEnumValue: UpdateOperation.unknown) UpdateOperation? busy,

    /// Whether the updater service is set up; `null` when not reported.
    bool? updaterConfigured,
  }) = _ApplianceUpdateStatus;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$ApplianceUpdateStatusFromJson(json);

  /// Best-effort running version of [service] from the last check (plan
  /// §16); `null` when unknown. It may be stale: it is only as fresh as
  /// [UpdateCheckResult.checkedAt].
  String? runningVersion([String service = 'gi-core']) {
    for (final status in lastCheck?.services ?? const <ServiceUpdateStatus>[]) {
      if (status.service == service) return status.runningVersion;
    }
    return null;
  }
}

/// An update operation of the appliance.
enum UpdateOperation { check, install, unknown }

/// One finished update operation (`history` of the update status).
@freezed
abstract class UpdateHistoryEntry with _$UpdateHistoryEntry {
  const factory({
    required DateTime at,
    required String channel,
    required int durationMs,
    @JsonKey(unknownEnumValue: UpdateOperation.unknown)
    @Default(UpdateOperation.unknown)
    UpdateOperation kind,

    /// `ok` or `failed`.
    String? outcome,
    String? service,
    String? detail,
  }) = _UpdateHistoryEntry;

  factory fromJson(Map<String, dynamic> json) =>
      _$UpdateHistoryEntryFromJson(json);
}

/// One update check by the Supervisor.
@freezed
abstract class UpdateCheckResult with _$UpdateCheckResult {
  const factory({
    required DateTime checkedAt,
    required String channel,
    required bool updateAvailable,
    @Default(<ServiceUpdateStatus>[]) List<ServiceUpdateStatus> services,
  }) = _UpdateCheckResult;

  factory fromJson(Map<String, dynamic> json) =>
      _$UpdateCheckResultFromJson(json);
}

/// Update state of one appliance service.
@freezed
abstract class ServiceUpdateStatus with _$ServiceUpdateStatus {
  const factory({
    required String service,
    required String channel,
    required bool updateAvailable,
    String? runningImageId,
    String? availableImageId,
    String? runningVersion,
    String? availableVersion,

    /// Set by newer versions when the service has no running container.
    bool? notRunning,
  }) = _ServiceUpdateStatus;

  factory fromJson(Map<String, dynamic> json) =>
      _$ServiceUpdateStatusFromJson(json);
}

/// The last install run by the Supervisor.
@freezed
abstract class UpdateInstallResult with _$UpdateInstallResult {
  const factory({
    required DateTime startedAt,
    required DateTime finishedAt,
    required String channel,
    @Default(<String>[]) List<String> services,

    /// Newer versions: image ids the install replaced, by service.
    Map<String, String?>? previousImageIds,

    /// Newer versions: the database backup taken before the install.
    String? databaseBackup,
  }) = _UpdateInstallResult;

  factory fromJson(Map<String, dynamic> json) =>
      _$UpdateInstallResultFromJson(json);
}
