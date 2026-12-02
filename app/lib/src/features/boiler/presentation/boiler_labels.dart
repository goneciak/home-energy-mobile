import 'package:gi_home/src/core/formatting/time_format.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_snapshot.dart';
import 'package:gi_home/src/features/devices/presentation/device_labels.dart';
import 'package:material_ui/material_ui.dart';

/// "12 s temu" below a minute, then "5 min temu", "3 godz. temu".
String boilerAge(AppLocalizations l10n, DateTime seen, DateTime now) {
  final age = now.difference(seen);
  return age < const Duration(minutes: 1)
      ? l10n.boilerAgeSeconds(age.isNegative ? 0 : age.inSeconds)
      : formatRelativeTime(l10n, seen, now);
}

/// A temperature, "62,5 °C", or "--" when the reading has no current value.
/// Never zero for a missing reading.
String boilerTemperature(AppLocalizations l10n, BoilerReading reading) =>
    reading.value == null
    ? l10n.boilerNoValue
    : l10n.boilerTemperatureValue(formatTemperature(l10n, reading.value!));

/// [value] as a temperature, or "--" for `null`.
String boilerTemperatureOf(AppLocalizations l10n, double? value) =>
    value == null
    ? l10n.boilerNoValue
    : l10n.boilerTemperatureValue(formatTemperature(l10n, value));

/// A reading as read out by a screen reader: its value, or that there is no
/// current data.
String boilerSpoken(AppLocalizations l10n, BoilerReading reading) =>
    reading.isCurrent
    ? boilerTemperature(l10n, reading)
    : l10n.boilerNoCurrentData;

/// The line under a reading: where it comes from and how old it is, or why
/// there is no value.
String boilerReadingNote(
  AppLocalizations l10n,
  BoilerReading reading,
  DateTime now, {
  required bool armed,
}) {
  final seen = reading.lastSeenAt;
  return switch (reading.state) {
    BoilerReadingState.current => [
      ?_origin(l10n, reading.origin, armed: armed),
      boilerAge(l10n, seen!, now),
    ].join(' · '),
    BoilerReadingState.stale => [
      l10n.boilerNoCurrentData,
      l10n.boilerLastReading(boilerAge(l10n, seen!, now)),
    ].join(' · '),
    BoilerReadingState.unavailable => l10n.boilerNoCurrentData,
  };
}

/// The origin of a current [reading] when it is not a measurement, so a
/// simulated or computed number is never read as measured.
String? boilerOriginNote(
  AppLocalizations l10n,
  BoilerReading reading, {
  required bool armed,
}) => reading.isCurrent && reading.origin != BoilerOrigin.measured
    ? _origin(l10n, reading.origin, armed: armed)
    : null;

String? _origin(
  AppLocalizations l10n,
  BoilerOrigin? origin, {
  required bool armed,
}) => switch (origin) {
  BoilerOrigin.measured => l10n.boilerOriginMeasured,
  BoilerOrigin.simulated => l10n.boilerOriginSimulated,
  BoilerOrigin.computed =>
    armed ? l10n.boilerOriginComputedArmed : l10n.boilerOriginComputed,
  null => null,
};

/// The origin of a temperature as an icon, so the origin is not carried by
/// colour alone.
IconData boilerOriginIcon(BoilerOrigin? origin) => switch (origin) {
  BoilerOrigin.measured || null => Icons.sensors,
  BoilerOrigin.simulated => Icons.science_outlined,
  BoilerOrigin.computed => Icons.calculate_outlined,
};

/// A computed command, marked hypothetical unless the controller reports
/// [armed] outputs; "--" when it is not known.
String boilerCommandLabel(
  AppLocalizations l10n,
  BoilerCommand command, {
  required bool armed,
}) => switch (command) {
  BoilerCommand.requested =>
    armed ? l10n.boilerCmdRequestedArmed : l10n.boilerCmdRequested,
  BoilerCommand.notRequested =>
    armed ? l10n.boilerCmdNotRequestedArmed : l10n.boilerCmdNotRequested,
  BoilerCommand.unknown => l10n.boilerNoValue,
};

/// `shadow.valve_cmd` (`open`, `close`, `hold`).
String boilerValveLabel(
  AppLocalizations l10n,
  String? command, {
  required bool armed,
}) => switch (command) {
  'open' => armed ? l10n.boilerValveOpenArmed : l10n.boilerValveOpen,
  'close' => armed ? l10n.boilerValveCloseArmed : l10n.boilerValveClose,
  'hold' => armed ? l10n.boilerValveHoldArmed : l10n.boilerValveHold,
  _ => l10n.boilerNoValue,
};

/// `shadow.state`; an unknown name is shown as it came.
String boilerStateLabel(AppLocalizations l10n, String? state) =>
    switch (state?.toUpperCase()) {
      null => l10n.boilerNoValue,
      'OFF' => l10n.boilerStateOff,
      'IGNITION' => l10n.boilerStateIgnition,
      'WORKING' => l10n.boilerStateWorking,
      'SUSTAIN' => l10n.boilerStateSustain,
      'EXTINCTION' => l10n.boilerStateExtinction,
      'ALARM' => l10n.boilerStateAlarm,
      _ => state!,
    };

/// `diag.supervisor_level`; an unknown name is shown as it came.
String boilerSupervisorLabel(AppLocalizations l10n, String? level) =>
    switch (level) {
      null => l10n.boilerNoValue,
      'ok' => l10n.boilerSupervisorOk,
      'feed-limited' => l10n.boilerSupervisorFeedLimited,
      'suspected-outage' => l10n.boilerSupervisorSuspectedOutage,
      'confirmed-outage' => l10n.boilerSupervisorConfirmedOutage,
      _ => level,
    };

String boilerAlarmLabel(AppLocalizations l10n, BoilerAlarm alarm) =>
    switch (alarm) {
      BoilerAlarm.boilerSensor => l10n.boilerAlarmBoilerSensor,
      BoilerAlarm.overheat => l10n.boilerAlarmOverheat,
      BoilerAlarm.feederOverheat => l10n.boilerAlarmFeederOverheat,
      BoilerAlarm.ignitionFailed => l10n.boilerAlarmIgnitionFailed,
      BoilerAlarm.hardwareNotApproved => l10n.boilerAlarmHardwareNotApproved,
      BoilerAlarm.valveBlocked => l10n.boilerAlarmValveBlocked,
      BoilerAlarm.noFuel => l10n.boilerAlarmNoFuel,
      BoilerAlarm.combustionOutage => l10n.boilerAlarmCombustionOutage,
      BoilerAlarm.hardOverheat => l10n.boilerAlarmHardOverheat,
    };

String boilerWarningLabel(AppLocalizations l10n, BoilerWarning warning) =>
    switch (warning) {
      BoilerWarning.modeUnknown => l10n.boilerWarnModeUnknown,
      BoilerWarning.modeNotShadow => l10n.boilerWarnModeNotShadow,
      BoilerWarning.armed => l10n.boilerWarnArmed,
      BoilerWarning.actuatorState => l10n.boilerWarnActuator,
    };
