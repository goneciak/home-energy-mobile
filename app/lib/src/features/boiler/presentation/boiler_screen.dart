import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/freshness_banner.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/core/widgets/permission_state.dart';
import 'package:gi_home/src/core/widgets/section_header.dart';
import 'package:gi_home/src/core/widgets/skeleton.dart';
import 'package:gi_home/src/core/widgets/state_views.dart';
import 'package:gi_home/src/core/widgets/status_chip.dart';
import 'package:gi_home/src/features/boiler/application/boiler_providers.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_device.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_snapshot.dart';
import 'package:gi_home/src/features/boiler/presentation/boiler_labels.dart';
import 'package:gi_home/src/features/boiler/presentation/widgets/boiler_schematic.dart';
import 'package:gi_home/src/features/devices/application/device_detail_notifier.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "GI Boiler": a read-only view of a GI Boiler running in SHADOW mode. A
/// diagram of the installation, the readings with their age and what the
/// controller computes (hypothetical), all read from the device entities and
/// `GET /devices/:id/boiler/config`.
///
/// Nothing on this screen writes: there is no switch, field or button that
/// sends anything, whatever the roles of the user. The banner that says the
/// existing controller runs the boiler cannot be dismissed; while the
/// controller reports armed outputs a warning takes its place.
class BoilerScreen extends ConsumerWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  /// Widest the content grows on a tablet.
  static const maxContentWidth = 640.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detail = ref.watch(deviceDetailProvider(deviceId));
    final config = ref.watch(boilerConfigProvider(deviceId));
    final access = ref.watch(accessContextProvider);
    final now = ref.watch(clockProvider)();
    final notifier = ref.read(deviceDetailProvider(deviceId).notifier);

    Future<void> refresh() => Future.wait([
      notifier.refresh(),
      ref.read(boilerConfigProvider(deviceId).notifier).refresh(),
    ]);

    final data = detail.data;
    final error = detail.error;
    final Widget body;
    if (data != null &&
        !access.allows(HomeOperation.readBoiler, homeId: data.value.homeId)) {
      body = Center(
        child: PermissionState(
          action: OutlinedButton(
            onPressed: () => context.go(AppRoutes.device(deviceId)),
            child: Text(l10n.actionClose),
          ),
        ),
      );
    } else if (data != null && !isGiBoiler(data.value)) {
      body = Center(
        child: EmptyState(
          icon: Icons.search_off,
          title: l10n.boilerNotABoiler,
          action: OutlinedButton(
            onPressed: () => context.go(AppRoutes.device(deviceId)),
            child: Text(l10n.actionClose),
          ),
        ),
      );
    } else if (data != null) {
      final freshness = notifier.freshnessOf(data.fetchedAt);
      final snapshot = BoilerSnapshot.build(
        detail: data.value,
        config: config.data?.value,
        now: now,
      );
      body = RefreshIndicator(
        onRefresh: refresh,
        child: _BoilerView(
          snapshot: snapshot,
          banners: [
            FreshnessBanner(
              fetchedAt: data.fetchedAt,
              error: error,
              isStale: freshness.isStale(data.fetchedAt, now),
              now: now,
            ),
          ],
          configUnavailable: config.error != null && config.data == null,
          now: now,
        ),
      );
    } else if (error is NotFoundFailure) {
      body = Center(
        child: EmptyState(
          icon: Icons.search_off,
          title: l10n.deviceNotFound,
          action: OutlinedButton(
            onPressed: () => context.go(AppRoutes.home),
            child: Text(l10n.actionClose),
          ),
        ),
      );
    } else if (error is ForbiddenFailure) {
      body = Center(
        child: PermissionState(
          error: error,
          action: OutlinedButton(
            onPressed: () => context.go(AppRoutes.home),
            child: Text(l10n.actionClose),
          ),
        ),
      );
    } else if (error != null) {
      body = Center(
        child: SingleChildScrollView(
          child: ErrorState(error: error, onRetry: refresh),
        ),
      );
    } else {
      body = const _BoilerSkeleton();
    }

    // Any touch or scroll keeps the 5 s cadence of the details poll.
    void active() => notifier.userActive();
    return Listener(
      onPointerDown: (_) => active(),
      onPointerMove: (_) => active(),
      onPointerSignal: (_) => active(),
      child: NotificationListener<ScrollNotification>(
        onNotification: (_) {
          active();
          return false;
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.boilerScreenTitle)),
          body: body,
        ),
      ),
    );
  }
}

class _BoilerSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = GiTokens.of(context);
    return Skeleton(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(tokens.gap),
        children: [
          const SkeletonBlock.card(height: 64),
          SizedBox(height: tokens.gap),
          const SkeletonBlock.card(height: 80),
          SizedBox(height: tokens.gap),
          const SkeletonBlock.card(height: 280),
        ],
      ),
    );
  }
}

class _BoilerView extends StatelessWidget {
  const new({
    required this.snapshot,
    required this.banners,
    required this.configUnavailable,
    required this.now,
  });

  final BoilerSnapshot snapshot;
  final List<Widget> banners;
  final bool configUnavailable;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final side = ((width - BoilerScreen.maxContentWidth) / 2).clamp(
      tokens.gap,
      double.infinity,
    );
    final edge = EdgeInsets.symmetric(horizontal: side);
    Widget padded(Widget child, {double bottom = 8}) => Padding(
      padding: edge.add(EdgeInsets.only(bottom: bottom)),
      child: child,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: tokens.gap / 2, bottom: tokens.gap * 2),
      children: [
        padded(
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(snapshot.deviceName, style: textTheme.titleLarge),
              if (snapshot.isArmed)
                StatusChip(
                  label: l10n.boilerArmedPill,
                  icon: Icons.warning_amber_rounded,
                  tone: StatusTone.danger,
                )
              else
                StatusChip(
                  label: l10n.boilerObservationPill,
                  icon: Icons.visibility_outlined,
                  tone: StatusTone.info,
                ),
            ],
          ),
        ),
        // Permanent: it cannot be dismissed and nothing hides it. Armed
        // outputs replace the claim of observation with a warning.
        padded(
          snapshot.isArmed
              ? MessageBanner(
                  key: const ValueKey('boiler-warning-armed'),
                  message: boilerWarningLabel(l10n, BoilerWarning.armed),
                )
              : MessageBanner(
                  key: const ValueKey('boiler-observation-banner'),
                  tone: MessageTone.info,
                  message: l10n.boilerObservationBanner,
                ),
        ),
        for (final warning in snapshot.warnings)
          if (warning != BoilerWarning.armed)
            padded(
              MessageBanner(
                key: ValueKey('boiler-warning-${warning.name}'),
                tone: MessageTone.warning,
                message: boilerWarningLabel(l10n, warning),
              ),
            ),
        for (final banner in banners) padded(banner),
        if (snapshot.hasNoCurrentTemperature)
          padded(
            MessageBanner(
              key: const ValueKey('boiler-no-data'),
              tone: MessageTone.warning,
              message: l10n.boilerNoDataBanner,
            ),
          ),
        if (configUnavailable)
          padded(
            MessageBanner(
              key: const ValueKey('boiler-config-unavailable'),
              tone: MessageTone.info,
              message: l10n.boilerConfigUnavailable,
            ),
          ),
        padded(_Tiles(snapshot: snapshot, now: now), bottom: 12),
        padded(BoilerSchematic(snapshot: snapshot), bottom: 4),
        padded(_Measurements(snapshot: snapshot, now: now), bottom: 4),
        padded(_Computed(snapshot: snapshot, now: now), bottom: 4),
        padded(_Alarms(alarms: snapshot.alarms), bottom: 4),
        padded(_Diagnostics(snapshot: snapshot, now: now), bottom: 12),
        padded(
          Text(
            snapshot.isArmed
                ? l10n.boilerFooterNoteArmed
                : l10n.boilerFooterNote,
            key: const ValueKey('boiler-footer-note'),
            style: textTheme.bodySmall?.copyWith(color: tokens.textMuted),
          ),
        ),
        padded(
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusChip(
              key: const ValueKey('boiler-read-only'),
              label: l10n.boilerReadOnlyPill,
              icon: Icons.lock_outline,
            ),
          ),
        ),
        padded(
          Text(
            l10n.boilerReadOnlyNote,
            style: textTheme.bodySmall?.copyWith(color: tokens.textMuted),
          ),
        ),
      ],
    );
  }
}

/// Home temperature with its setpoint, outdoor temperature and forecast.
class _Tiles extends StatelessWidget {
  const new({required this.snapshot, required this.now});

  final BoilerSnapshot snapshot;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final setpoint = snapshot.roomSetpoint;
    final tiles = [
      _Tile(
        key: const ValueKey('boiler-tile-home'),
        title: l10n.boilerTileHome,
        value: boilerTemperature(l10n, snapshot.room),
        note: [
          ?boilerOriginNote(l10n, snapshot.room, armed: snapshot.isArmed),
          if (setpoint != null)
            l10n.boilerSetpointValue(boilerTemperatureOf(l10n, setpoint)),
        ].join(' · ').nullIfEmpty,
        spoken: boilerSpoken(l10n, snapshot.room),
      ),
      _Tile(
        key: const ValueKey('boiler-tile-outdoor'),
        title: l10n.boilerTileOutdoor,
        value: boilerTemperature(l10n, snapshot.outdoor),
        note: boilerOriginNote(l10n, snapshot.outdoor, armed: snapshot.isArmed),
        spoken: boilerSpoken(l10n, snapshot.outdoor),
      ),
      _Tile(
        key: const ValueKey('boiler-tile-forecast'),
        title: l10n.boilerTileForecast,
        value: boilerTemperature(l10n, snapshot.forecastOutdoor),
        note: snapshot.forecastOutdoor.isCurrent
            ? (snapshot.isArmed
                  ? l10n.boilerOriginComputedArmed
                  : l10n.boilerOriginComputed)
            : null,
        spoken: boilerSpoken(l10n, snapshot.forecastOutdoor),
      ),
    ];
    // Three in a row when they fit at the current text size, else stacked.
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final narrow = MediaQuery.sizeOf(context).width < 420 || scale > 1.3;
    if (narrow) {
      return Column(
        children: [
          for (final tile in tiles)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: tile),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: tiles[i]),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.spoken,
    super.key,
    this.note,
  });

  final String title;
  final String value;
  final String spoken;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: [title, spoken, ?note].join(', '),
      child: ExcludeSemantics(
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelMedium?.copyWith(
                    color: tokens.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(value, style: textTheme.titleLarge),
                if (note != null)
                  Text(
                    note!,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One label and value of a list, with an optional second line. Read out as
/// one sentence.
class _ValueRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.note,
    this.icon,
    this.spoken,
  });

  final String label;
  final String value;
  final String? note;
  final IconData? icon;

  /// What a screen reader says for [value] when it differs from the text.
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final tokens = GiTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: [label, spoken ?? value, ?note].join(', '),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: tokens.textMuted),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: textTheme.bodyMedium),
                    if (note != null)
                      Text(
                        note!,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A titled group of [_ValueRow]s.
class _Group extends StatelessWidget {
  const new({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeader(title, padding: const EdgeInsets.only(top: 12, bottom: 4)),
      ...children,
    ],
  );
}

class _Measurements extends StatelessWidget {
  const new({required this.snapshot, required this.now});

  final BoilerSnapshot snapshot;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    _ValueRow temperature(String label, BoilerReading reading) => _ValueRow(
      label: label,
      value: boilerTemperature(l10n, reading),
      note: boilerReadingNote(l10n, reading, now, armed: snapshot.isArmed),
      icon: boilerOriginIcon(reading.origin),
      spoken: boilerSpoken(l10n, reading),
    );
    final fuel = snapshot.fuelEstimateKg;
    return _Group(
      key: const ValueKey('boiler-measurements'),
      title: l10n.boilerMeasurementsSection,
      children: [
        temperature(l10n.boilerLabelBoiler, snapshot.boiler),
        temperature(l10n.boilerLabelReturn, snapshot.returnPipe),
        temperature(l10n.boilerLabelValve, snapshot.valve),
        temperature(l10n.boilerLabelDhw, snapshot.dhw),
        temperature(l10n.boilerLabelRoom, snapshot.room),
        temperature(l10n.boilerLabelOutdoor, snapshot.outdoor),
        temperature(
          snapshot.flueIsGas
              ? l10n.boilerLabelFlueGas
              : l10n.boilerLabelFlueSurface,
          snapshot.flueTemperature,
        ),
        temperature(l10n.boilerLabelFeeder, snapshot.feederTemperature),
        _ValueRow(
          label: l10n.boilerLabelFuel,
          value: fuel.value == null
              ? l10n.boilerNoValue
              : l10n.boilerEstimateKg(fuel.value!.round().toString()),
          note: boilerReadingNote(l10n, fuel, now, armed: snapshot.isArmed),
          spoken: fuel.isCurrent
              ? l10n.boilerEstimateKg(fuel.value!.round().toString())
              : l10n.boilerNoCurrentData,
        ),
      ],
    );
  }
}

/// What the controller computes; hypothetical unless it reports armed
/// outputs.
class _Computed extends StatelessWidget {
  const new({required this.snapshot, required this.now});

  final BoilerSnapshot snapshot;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final power = snapshot.powerDemand;
    return _Group(
      key: const ValueKey('boiler-computed'),
      title: snapshot.isArmed
          ? l10n.boilerComputedSectionArmed
          : l10n.boilerComputedSection,
      children: [
        _ValueRow(
          label: l10n.boilerLabelState,
          value: boilerStateLabel(l10n, snapshot.state),
          icon: Icons.calculate_outlined,
        ),
        _ValueRow(
          label: l10n.boilerLabelEffectiveSetpoint,
          value: boilerTemperature(l10n, snapshot.effectiveSetpoint),
          note: boilerReadingNote(
            l10n,
            snapshot.effectiveSetpoint,
            now,
            armed: snapshot.isArmed,
          ),
          icon: Icons.calculate_outlined,
          spoken: boilerSpoken(l10n, snapshot.effectiveSetpoint),
        ),
        _ValueRow(
          label: l10n.boilerLabelPower,
          value: power.value == null
              ? l10n.boilerNoValue
              : l10n.boilerPercentValue(power.value!.round().toString()),
          note: boilerReadingNote(l10n, power, now, armed: snapshot.isArmed),
          icon: Icons.calculate_outlined,
          spoken: power.isCurrent
              ? l10n.boilerPercentValue(power.value!.round().toString())
              : l10n.boilerNoCurrentData,
        ),
        _ValueRow(
          label: l10n.boilerLabelFeederCmd,
          value: boilerCommandLabel(
            l10n,
            snapshot.feeder,
            armed: snapshot.isArmed,
          ),
          icon: Icons.calculate_outlined,
        ),
        _ValueRow(
          label: l10n.boilerLabelFanCmd,
          value: boilerCommandLabel(
            l10n,
            snapshot.fan,
            armed: snapshot.isArmed,
          ),
          icon: Icons.calculate_outlined,
        ),
        _ValueRow(
          label: l10n.boilerLabelPumpCoCmd,
          value: boilerCommandLabel(
            l10n,
            snapshot.pumpCo,
            armed: snapshot.isArmed,
          ),
          icon: Icons.calculate_outlined,
        ),
        _ValueRow(
          label: l10n.boilerLabelPumpDhwCmd,
          value: boilerCommandLabel(
            l10n,
            snapshot.pumpDhw,
            armed: snapshot.isArmed,
          ),
          icon: Icons.calculate_outlined,
        ),
        _ValueRow(
          label: l10n.boilerLabelValveCmd,
          value: boilerValveLabel(
            l10n,
            snapshot.valveCommand,
            armed: snapshot.isArmed,
          ),
          icon: Icons.calculate_outlined,
        ),
        _ValueRow(
          label: snapshot.isArmed
              ? l10n.boilerLabelWeatherTarget
              : '${l10n.boilerLabelWeatherTarget} '
                    '(${l10n.boilerSchemaHypothetical})',
          value: boilerTemperature(l10n, snapshot.weatherSupplyTarget),
          note: boilerReadingNote(
            l10n,
            snapshot.weatherSupplyTarget,
            now,
            armed: snapshot.isArmed,
          ),
          icon: Icons.calculate_outlined,
          spoken: boilerSpoken(l10n, snapshot.weatherSupplyTarget),
        ),
      ],
    );
  }
}

class _Alarms extends StatelessWidget {
  const new({required this.alarms});

  final BoilerAlarms alarms;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final lines = <(IconData, String, Color)>[
      for (final alarm in alarms.active)
        (
          Icons.warning_amber_rounded,
          boilerAlarmLabel(l10n, alarm),
          tokens.warning,
        ),
      for (final bit in alarms.unknownBits)
        (
          Icons.warning_amber_rounded,
          l10n.boilerAlarmUnknownBit(bit),
          tokens.warning,
        ),
    ];
    return _Group(
      key: const ValueKey('boiler-alarms'),
      title: l10n.boilerAlarmsSection,
      children: [
        if (!alarms.known)
          _ValueRow(
            label: l10n.boilerAlarmsSection,
            value: l10n.boilerNoCurrentData,
            icon: Icons.help_outline,
          )
        else if (lines.isEmpty)
          _ValueRow(
            label: l10n.boilerAlarmsNone,
            value: l10n.boilerNoValue,
            icon: Icons.check_circle_outline,
            spoken: l10n.boilerAlarmsNone,
          )
        else
          for (final (icon, text, color) in lines)
            Semantics(
              container: true,
              label: text,
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(icon, color: color, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(text)),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _Diagnostics extends StatelessWidget {
  const new({required this.snapshot, required this.now});

  final BoilerSnapshot snapshot;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online = snapshot.configOnline;
    final revision = snapshot.revision;
    return _Group(
      key: const ValueKey('boiler-diagnostics'),
      title: l10n.boilerDiagnosticsSection,
      children: [
        _ValueRow(
          label: l10n.boilerLabelDeviceMode,
          value: snapshot.mode ?? l10n.boilerNoValue,
          spoken: snapshot.mode ?? l10n.boilerNoCurrentData,
        ),
        _ValueRow(
          label: l10n.boilerLabelSupervisor,
          value: boilerSupervisorLabel(l10n, snapshot.supervisorLevel),
          spoken: snapshot.supervisorLevel == null
              ? l10n.boilerNoCurrentData
              : null,
        ),
        _ValueRow(
          label: l10n.boilerLabelConfigRevision,
          value: revision == null ? l10n.boilerNoValue : '$revision',
        ),
        _ValueRow(
          label: l10n.boilerLabelConfigFresh,
          value: online == null
              ? l10n.boilerNoValue
              : online
              ? l10n.boilerConfigFresh
              : l10n.boilerConfigNotFresh,
        ),
      ],
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
