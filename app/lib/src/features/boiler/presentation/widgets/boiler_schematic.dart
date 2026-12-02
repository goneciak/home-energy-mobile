import 'dart:math' as math;

import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_snapshot.dart';
import 'package:gi_home/src/features/boiler/presentation/boiler_labels.dart';
import 'package:material_ui/material_ui.dart';

/// Colour of the return pipe: cool blue next to the warm supply colour. The
/// pipes are also named by their labels, so colour is never the only cue.
const boilerReturnColor = Color(0xFF5AA9E6);

/// Simplified installation diagram of a GI Boiler: fuel hopper, feeder,
/// boiler with a flame, fan, hot water tank, 4-way valve, heating pump and
/// the return pipe, with the temperatures and the computed commands as
/// labels.
///
/// Everything the controller computes is drawn dashed: a flame or an
/// actuator outline says what the controller computes, never that an output
/// is on. It is also labelled "hipotet." unless the controller reports armed
/// outputs. The diagram scales with
/// the available width; its labels follow the system text size up to 1.2
/// times so they stay inside their places (the lists below the diagram show
/// every value at the full text size). A screen reader gets one sentence.
class BoilerSchematic extends StatelessWidget {
  const new({required this.snapshot, super.key});

  final BoilerSnapshot snapshot;

  /// Height of the diagram as a multiple of its width.
  static const aspect = 1.1;

  /// Largest text scale of the labels inside the diagram.
  static const maxTextScale = 1.2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final describe = snapshot.isArmed
        ? l10n.boilerSchemaSemanticsArmed
        : l10n.boilerSchemaSemantics;
    final spoken = describe(
      boilerSpoken(l10n, snapshot.boiler),
      boilerSpoken(l10n, snapshot.returnPipe),
      boilerSpoken(l10n, snapshot.valve),
      boilerSpoken(l10n, snapshot.dhw),
    );
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: maxTextScale);
    return Semantics(
      container: true,
      image: true,
      label: spoken,
      child: ExcludeSemantics(
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scaler),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = width * aspect;
              final fontSize = (width / 30).clamp(9.0, 13.0);
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.background,
                  borderRadius: BorderRadius.circular(tokens.radius),
                  border: Border.all(color: tokens.surfaceRaised),
                ),
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: BoilerSchematicPainter(
                            supply: tokens.ember,
                            returnPipe: boilerReturnColor,
                            line: tokens.textMuted,
                            flame: tokens.emberHot,
                            burning: _burns(snapshot.state),
                            feeder: snapshot.feeder == BoilerCommand.requested,
                            fan: snapshot.fan == BoilerCommand.requested,
                            pump: snapshot.pumpCo == BoilerCommand.requested,
                          ),
                        ),
                      ),
                      ..._labels(context, width, height, fontSize),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Whether the computed state of the controller has a flame.
  static bool _burns(String? state) => switch (state?.toUpperCase()) {
    'IGNITION' || 'WORKING' || 'SUSTAIN' => true,
    _ => false,
  };

  List<Widget> _labels(
    BuildContext context,
    double width,
    double height,
    double fontSize,
  ) {
    final l10n = context.l10n;
    Widget at(
      double x,
      double y,
      Widget child, {
      Alignment anchor = Alignment.center,
      double maxWidth = 0.34,
    }) => Positioned(
      left: x * width,
      top: y * height,
      child: FractionalTranslation(
        translation: Offset(-(anchor.x + 1) / 2, -(anchor.y + 1) / 2),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width * maxWidth),
          child: child,
        ),
      ),
    );

    _Label label(
      String title,
      String value, {
      String? note,
      BoilerOrigin? origin,
      bool hypothetical = false,
    }) => _Label(
      title: title,
      value: value,
      note: note,
      fontSize: fontSize,
      origin: origin,
      hypothetical: hypothetical,
    );

    final hypothetical = l10n.boilerSchemaHypothetical;
    // With armed outputs a bare command would read as the state of an output.
    String computed(String text) => '$text (${l10n.boilerSchemaComputedArmed})';
    String command(BoilerCommand value) {
      final text = boilerCommandLabel(l10n, value, armed: snapshot.isArmed);
      return snapshot.isArmed && value != BoilerCommand.unknown
          ? computed(text)
          : text;
    }

    return [
      at(
        0.29,
        0.075,
        label(
          l10n.boilerSchemaHopper,
          snapshot.fuelEstimateKg.value == null
              ? l10n.boilerNoValue
              : l10n.boilerEstimateKg(
                  snapshot.fuelEstimateKg.value!.round().toString(),
                ),
        ),
        anchor: Alignment.centerLeft,
      ),
      at(
        0.20,
        0.205,
        label(
          l10n.boilerSchemaFeeder,
          command(snapshot.feeder),
          hypothetical: true,
        ),
        anchor: Alignment.centerLeft,
        maxWidth: 0.26,
      ),
      at(
        0.27,
        0.45,
        label(
          l10n.boilerSchemaBoiler,
          boilerTemperature(l10n, snapshot.boiler),
          note: snapshot.state == null
              ? null
              : snapshot.isArmed
              ? computed(boilerStateLabel(l10n, snapshot.state))
              : '${boilerStateLabel(l10n, snapshot.state)} ($hypothetical)',
          origin: snapshot.boiler.origin,
        ),
      ),
      at(
        0.02,
        0.805,
        label(l10n.boilerSchemaFan, command(snapshot.fan), hypothetical: true),
        anchor: Alignment.centerLeft,
        maxWidth: 0.30,
      ),
      at(
        0.64,
        0.23,
        label(
          l10n.boilerSchemaValve,
          boilerTemperature(l10n, snapshot.valve),
          origin: snapshot.valve.origin,
        ),
        maxWidth: 0.30,
      ),
      at(
        0.80,
        0.47,
        label(
          l10n.boilerSchemaPumpCo,
          command(snapshot.pumpCo),
          hypothetical: true,
        ),
      ),
      at(
        0.80,
        0.71,
        label(
          l10n.boilerSchemaDhw,
          boilerTemperature(l10n, snapshot.dhw),
          origin: snapshot.dhw.origin,
        ),
        maxWidth: 0.18,
      ),
      at(
        0.66,
        0.92,
        label(
          l10n.boilerSchemaReturn,
          boilerTemperature(l10n, snapshot.returnPipe),
          origin: snapshot.returnPipe.origin,
        ),
      ),
    ];
  }
}

/// One label of the diagram: a title and a value, and an optional note. A
/// label of a computed command has a dashed border, and one of a simulated
/// or computed temperature a different icon from a measured one.
class _Label extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.fontSize,
    required this.origin,
    required this.hypothetical,
    this.note,
  });

  final String title;
  final String value;
  final String? note;
  final double fontSize;
  final BoilerOrigin? origin;
  final bool hypothetical;

  @override
  Widget build(BuildContext context) {
    final tokens = GiTokens.of(context);
    final base = TextStyle(
      fontSize: fontSize,
      color: tokens.text,
      height: 1.15,
    );
    final dashed = hypothetical || origin == BoilerOrigin.computed;
    return CustomPaint(
      foregroundPainter: dashed
          ? _DashedBorderPainter(color: tokens.textMuted)
          : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.surfaceRaised.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(6),
          border: dashed ? null : Border.all(color: tokens.textMuted),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: base.copyWith(
                    color: tokens.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (origin != null && origin != BoilerOrigin.measured) ...[
                      Icon(
                        boilerOriginIcon(origin),
                        size: fontSize + 1,
                        color: tokens.textMuted,
                      ),
                      const SizedBox(width: 2),
                    ],
                    Text(
                      value,
                      style: base.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                if (note != null) Text(note!, style: base),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      );
    _dash(
      canvas,
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
      dash: 4,
      gap: 3,
    );
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Draws [path] as a dashed line.
void _dash(
  Canvas canvas,
  Path path,
  Paint paint, {
  required double dash,
  required double gap,
}) {
  for (final metric in path.computeMetrics()) {
    var at = 0.0;
    while (at < metric.length) {
      canvas.drawPath(
        metric.extractPath(at, math.min(at + dash, metric.length)),
        paint,
      );
      at += dash + gap;
    }
  }
}

/// Draws the pipes and the symbols of [BoilerSchematic] in a unit square
/// scaled to the available size.
class BoilerSchematicPainter extends CustomPainter {
  const new({
    required this.supply,
    required this.returnPipe,
    required this.line,
    required this.flame,
    required this.burning,
    required this.feeder,
    required this.fan,
    required this.pump,
  });

  final Color supply;
  final Color returnPipe;
  final Color line;
  final Color flame;

  /// The computed state has a flame (a hypothetical one).
  final bool burning;

  /// The computed commands: they only thicken the dashed outline.
  final bool feeder;
  final bool fan;
  final bool pump;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Offset p(double x, double y) => Offset(x * w, y * h);
    final pipe = w / 70;

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Path poly(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      return path;
    }

    void arrow(Offset tip, double angle, Color color) {
      final size = pipe * 1.6;
      final path = Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(
          tip.dx - size * math.cos(angle - 0.5),
          tip.dy - size * math.sin(angle - 0.5),
        )
        ..lineTo(
          tip.dx - size * math.cos(angle + 0.5),
          tip.dy - size * math.sin(angle + 0.5),
        )
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    // Warm supply: boiler -> valve -> heating pump -> house.
    final warm = stroke(supply, pipe);
    canvas
      ..drawPath(poly([p(0.47, 0.36), p(0.585, 0.36)]), warm)
      ..drawPath(poly([p(0.695, 0.36), p(0.755, 0.36)]), warm)
      ..drawPath(poly([p(0.845, 0.36), p(0.97, 0.36)]), warm)
      ..drawPath(poly([p(0.64, 0.405), p(0.64, 0.66), p(0.70, 0.66)]), warm);
    arrow(p(0.56, 0.36), 0, supply);
    arrow(p(0.93, 0.36), 0, supply);

    // Cool return: house -> down -> back to the boiler, and from the tank.
    final cool = stroke(returnPipe, pipe);
    canvas
      ..drawPath(
        poly([p(0.97, 0.36), p(0.97, 0.92), p(0.37, 0.92), p(0.37, 0.62)]),
        cool,
      )
      ..drawPath(poly([p(0.80, 0.84), p(0.80, 0.92)]), cool);
    arrow(p(0.58, 0.92), math.pi, returnPipe);
    arrow(p(0.37, 0.70), -math.pi / 2, returnPipe);

    final outline = stroke(line, math.max(1.2, w / 220));

    // Hopper and feeder (computed command: dashed auger, thicker if
    // requested).
    final hopper = Path()
      ..moveTo(0.07 * w, 0.02 * h)
      ..lineTo(0.27 * w, 0.02 * h)
      ..lineTo(0.23 * w, 0.13 * h)
      ..lineTo(0.11 * w, 0.13 * h)
      ..close();
    canvas.drawPath(hopper, outline);
    _dash(
      canvas,
      poly([p(0.17, 0.13), p(0.17, 0.28)]),
      stroke(line, feeder ? pipe : pipe / 2),
      dash: 5,
      gap: 4,
    );

    // Boiler body with a flame: a solid flame only when the computed state
    // has one; the flame is hypothetical, so it is a dashed outline.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(0.07 * w, 0.28 * h, 0.47 * w, 0.62 * h),
      Radius.circular(w / 28),
    );
    canvas.drawRRect(body, stroke(line, math.max(1.6, w / 150)));
    final flamePath = Path()
      ..moveTo(0.27 * w, 0.30 * h)
      ..cubicTo(0.34 * w, 0.36 * h, 0.35 * w, 0.42 * h, 0.27 * w, 0.43 * h)
      ..cubicTo(0.19 * w, 0.42 * h, 0.20 * w, 0.36 * h, 0.27 * w, 0.30 * h)
      ..close();
    _dash(
      canvas,
      flamePath,
      stroke(
        burning ? flame : line.withValues(alpha: 0.5),
        burning ? math.max(1.8, w / 150) : 1,
      ),
      dash: 4,
      gap: 3,
    );

    // Fan: a dashed circle with blades, an air arrow into the boiler.
    final fanCenter = p(0.17, 0.70);
    final fanRadius = 0.05 * w;
    _dash(
      canvas,
      Path()..addOval(Rect.fromCircle(center: fanCenter, radius: fanRadius)),
      stroke(line, fan ? pipe / 1.5 : 1.2),
      dash: 4,
      gap: 3,
    );
    for (var blade = 0; blade < 3; blade++) {
      final angle = blade * 2 * math.pi / 3;
      canvas.drawLine(
        fanCenter,
        fanCenter +
            Offset(math.cos(angle), math.sin(angle)) * (fanRadius * 0.8),
        outline,
      );
    }
    canvas.drawLine(p(0.17, 0.64), p(0.17, 0.62), outline);

    // 4-way valve: a diamond.
    final valve = Path()
      ..moveTo(0.64 * w, 0.405 * h)
      ..lineTo(0.695 * w, 0.36 * h)
      ..lineTo(0.64 * w, 0.315 * h)
      ..lineTo(0.585 * w, 0.36 * h)
      ..close();
    canvas
      ..drawPath(valve, stroke(line, math.max(1.6, w / 150)))
      ..drawLine(p(0.60, 0.36), p(0.68, 0.36), outline);

    // Heating pump: a dashed circle with a triangle.
    final pumpCenter = p(0.80, 0.36);
    final pumpRadius = 0.045 * w;
    _dash(
      canvas,
      Path()..addOval(Rect.fromCircle(center: pumpCenter, radius: pumpRadius)),
      stroke(line, pump ? pipe / 1.5 : 1.2),
      dash: 4,
      gap: 3,
    );
    canvas.drawPath(
      Path()
        ..moveTo(
          pumpCenter.dx - pumpRadius * 0.4,
          pumpCenter.dy - pumpRadius * 0.6,
        )
        ..lineTo(pumpCenter.dx + pumpRadius * 0.6, pumpCenter.dy)
        ..lineTo(
          pumpCenter.dx - pumpRadius * 0.4,
          pumpCenter.dy + pumpRadius * 0.6,
        )
        ..close(),
      outline,
    );

    // Hot water tank with a coil.
    final tank = RRect.fromRectAndRadius(
      Rect.fromLTRB(0.70 * w, 0.58 * h, 0.90 * w, 0.84 * h),
      Radius.circular(w / 40),
    );
    canvas
      ..drawRRect(tank, stroke(line, math.max(1.6, w / 150)))
      ..drawPath(
        poly([p(0.72, 0.62), p(0.88, 0.62), p(0.72, 0.66), p(0.88, 0.66)]),
        stroke(line.withValues(alpha: 0.6), 1),
      );
  }

  @override
  bool shouldRepaint(BoilerSchematicPainter oldDelegate) =>
      oldDelegate.supply != supply ||
      oldDelegate.returnPipe != returnPipe ||
      oldDelegate.line != line ||
      oldDelegate.flame != flame ||
      oldDelegate.burning != burning ||
      oldDelegate.feeder != feeder ||
      oldDelegate.fan != fan ||
      oldDelegate.pump != pump;
}
