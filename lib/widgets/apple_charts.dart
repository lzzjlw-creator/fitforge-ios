import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/calculators.dart';
import '../state/fitness_store.dart';
import '../theme/apple_theme.dart';

/// 苹果健康/健身风格平滑折线趋势图（支持次曲线 7 日均线与目标参考虚线）
class AppleTrendLineChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final List<double>? secondaryValues;
  final double? goalLine;
  final Color lineColor;
  final Color secondaryColor;
  final String unit;
  final double height;

  const AppleTrendLineChart({
    super.key,
    required this.values,
    required this.labels,
    this.secondaryValues,
    this.goalLine,
    this.lineColor = AppleFitnessTheme.acidLime,
    this.secondaryColor = AppleFitnessTheme.standCyan,
    this.unit = 'kg',
    this.height = 175,
  });

  @override
  Widget build(BuildContext context) {
    final fontFamily = DefaultTextStyle.of(context).style.fontFamily;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendLinePainter(
          values: values,
          labels: labels,
          secondaryValues: secondaryValues,
          goalLine: goalLine,
          lineColor: lineColor,
          secondaryColor: secondaryColor,
          unit: unit,
          fontFamily: fontFamily,
        ),
      ),
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final List<double>? secondaryValues;
  final double? goalLine;
  final Color lineColor;
  final Color secondaryColor;
  final String unit;
  final String? fontFamily;

  _TrendLinePainter({
    required this.values,
    required this.labels,
    this.secondaryValues,
    this.goalLine,
    required this.lineColor,
    required this.secondaryColor,
    required this.unit,
    this.fontFamily,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      _drawText(canvas, '完成更多记录后自动呈现趋势曲线', Offset(size.width / 2, size.height / 2), 13, AppleFitnessTheme.labelTertiary, alignCenter: true);
      return;
    }

    const padL = 42.0, padR = 14.0, padT = 16.0, padB = 26.0;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padT - padB;

    final all = [...values, if (secondaryValues != null) ...secondaryValues!, if (goalLine != null) goalLine!];
    double minV = all.reduce(math.min);
    double maxV = all.reduce(math.max);
    final span = math.max(2.0, maxV - minV);
    minV -= span * 0.14;
    maxV += span * 0.14;

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 0.8;

    for (int i = 0; i <= 3; i++) {
      final y = padT + plotH * i / 3;
      final val = maxV - (maxV - minV) * i / 3;
      canvas.drawLine(Offset(padL, y), Offset(size.width - padR, y), gridPaint);
      _drawText(
        canvas,
        val >= 100 ? val.round().toString() : val.toStringAsFixed(1),
        Offset(padL - 8, y - 6),
        11,
        AppleFitnessTheme.labelTertiary,
        alignRight: true,
      );
    }

    double xAt(int i, int len) => len <= 1 ? padL + plotW / 2 : padL + (i / (len - 1)) * plotW;
    double yAt(double v) => padT + ((maxV - v) / (maxV - minV)) * plotH;

    // 目标线
    if (goalLine != null && goalLine! >= minV && goalLine! <= maxV) {
      final gy = yAt(goalLine!);
      final dp = Paint()
        ..color = AppleFitnessTheme.appleAmber.withValues(alpha: 0.85)
        ..strokeWidth = 1.4;
      for (double x = padL; x < size.width - padR; x += 9) {
        canvas.drawLine(Offset(x, gy), Offset(math.min(x + 5, size.width - padR), gy), dp);
      }
      _drawText(canvas, '目标 ${goalLine!.toStringAsFixed(1)}$unit', Offset(size.width - padR, gy - 14), 10.5, AppleFitnessTheme.appleAmber, alignRight: true);
    }

    // X 轴标签
    final step = math.max(1, (labels.length / 5).ceil());
    for (int i = 0; i < labels.length; i++) {
      if (i % step == 0 || i == labels.length - 1) {
        _drawText(canvas, labels[i], Offset(xAt(i, labels.length), size.height - 14), 10.5, AppleFitnessTheme.labelTertiary, alignCenter: true);
      }
    }

    // 主曲线 + 柔和渐晕
    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final pt = Offset(xAt(i, values.length), yAt(values[i]));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        final prev = Offset(xAt(i - 1, values.length), yAt(values[i - 1]));
        final cx = (prev.dx + pt.dx) / 2;
        path.cubicTo(cx, prev.dy, cx, pt.dy, pt.dx, pt.dy);
      }
    }

    if (values.length > 1) {
      final area = Path.from(path)
        ..lineTo(xAt(values.length - 1, values.length), padT + plotH)
        ..lineTo(xAt(0, values.length), padT + plotH)
        ..close();
      final grad = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [lineColor.withValues(alpha: 0.28), lineColor.withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(padL, padT, plotW, plotH));
      canvas.drawPath(area, Paint()..shader = grad);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // 7 日均线次曲线
    if (secondaryValues != null && secondaryValues!.length > 1) {
      final secPath = Path();
      for (int i = 0; i < secondaryValues!.length; i++) {
        final pt = Offset(xAt(i, secondaryValues!.length), yAt(secondaryValues![i]));
        if (i == 0) secPath.moveTo(pt.dx, pt.dy);
        else secPath.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(
        secPath,
        Paint()
          ..color = secondaryColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }

    // 节点圆点
    for (int i = 0; i < values.length; i++) {
      final pt = Offset(xAt(i, values.length), yAt(values[i]));
      final isLast = i == values.length - 1;
      canvas.drawCircle(pt, isLast ? 4.5 : 3.0, Paint()..color = lineColor);
      canvas.drawCircle(pt, isLast ? 4.5 : 3.0, Paint()..color = AppleFitnessTheme.cardDark..style = PaintingStyle.stroke..strokeWidth = 1.5);
    }
  }

  void _drawText(Canvas canvas, String text, Offset pos, double size, Color color, {bool alignCenter = false, bool alignRight = false}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w500, fontFamily: fontFamily)),
      textDirection: TextDirection.ltr,
    )..layout();
    double dx = pos.dx;
    if (alignCenter) dx -= tp.width / 2;
    if (alignRight) dx -= tp.width;
    tp.paint(canvas, Offset(dx, pos.dy));
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) => true;
}

/// 苹果风格胶囊柱状图（近 8 周训练容量）
class AppleCapsuleBarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double height;

  const AppleCapsuleBarChart({super.key, required this.values, required this.labels, this.height = 150});

  @override
  Widget build(BuildContext context) {
    final maxV = values.isEmpty ? 1.0 : math.max(1.0, values.reduce(math.max));
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final isLatest = i == values.length - 1;
          final ratio = (values[i] / maxV).clamp(0.06, 1.0);
          final labelVal = values[i] >= 1000 ? '${(values[i] / 1000).toStringAsFixed(1)}k' : '${values[i].round()}';
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    values[i] > 0 ? labelVal : '',
                    style: TextStyle(
                      fontSize: 10,
                      color: isLatest ? AppleFitnessTheme.acidLime : AppleFitnessTheme.labelTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: ratio,
                        child: Container(
                          width: 18,
                          decoration: BoxDecoration(
                            color: isLatest
                                ? AppleFitnessTheme.acidLime
                                : AppleFitnessTheme.standCyan.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(labels[i], style: const TextStyle(fontSize: 10, color: AppleFitnessTheme.labelTertiary)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// IPF 标准配色杠铃配片可视化（原生 CustomPainter，清晰不重叠）
class BarbellPlateVisualizer extends StatelessWidget {
  final PlateCalcResult result;
  final String unit;

  const BarbellPlateVisualizer({super.key, required this.result, required this.unit});

  @override
  Widget build(BuildContext context) {
    final fontFamily = DefaultTextStyle.of(context).style.fontFamily;
    return SizedBox(
      height: 120,
      width: double.infinity,
      child: CustomPaint(painter: _BarbellPainter(result: result, unit: unit, fontFamily: fontFamily)),
    );
  }
}

class _BarbellPainter extends CustomPainter {
  final PlateCalcResult result;
  final String unit;
  final String? fontFamily;

  _BarbellPainter({required this.result, required this.unit, this.fontFamily});

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final cx = size.width / 2;
    final sleeveHalf = math.min(62.0, size.width * 0.16);
    final leftCollar = cx - sleeveHalf;
    final rightCollar = cx + sleeveHalf;

    // 杠铃杆
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(10, cy - 4.5, size.width - 20, 9), const Radius.circular(4)),
      Paint()..color = const Color(0xFF8E8E93),
    );
    // 握把段
    canvas.drawRect(
      Rect.fromLTRB(leftCollar + 4, cy - 4.5, rightCollar - 4, cy + 4.5),
      Paint()..color = const Color(0xFF48484A),
    );
    // 挡圈
    final collarPaint = Paint()..color = const Color(0xFFD1D1D6);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(leftCollar - 5, cy - 13, 7, 26), const Radius.circular(2)), collarPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rightCollar - 2, cy - 13, 7, 26), const Radius.circular(2)), collarPaint);

    // 杆重文字
    final barTp = TextPainter(
      text: TextSpan(
        text: '杆 ${result.barWeight.toStringAsFixed(0)}$unit',
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: fontFamily),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    barTp.paint(canvas, Offset(cx - barTp.width / 2, cy - 22));

    // 对称装片
    final maxH = size.height * 0.82;
    double offset = 8;
    for (final p in result.perSide) {
      final pw = math.min(p.widthPx, (leftCollar - 16) / math.max(1, result.perSide.length) - 2).clamp(13.0, 22.0);
      final ph = maxH * p.heightRatio;
      final lx = leftCollar - offset - pw;
      final rx = rightCollar + offset;
      final top = cy - ph / 2;

      for (final x in [lx, rx]) {
        final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, top, pw, ph), const Radius.circular(4));
        canvas.drawRRect(rect, Paint()..color = p.color);
        canvas.drawRRect(
          rect,
          Paint()
            ..color = Colors.black.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
        final tp = TextPainter(
          text: TextSpan(text: p.label, style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: p.textColor, fontFamily: fontFamily)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + (pw - tp.width) / 2, cy - tp.height / 2));
      }
      offset += pw + 2.5;
    }
  }

  @override
  bool shouldRepaint(covariant _BarbellPainter oldDelegate) => true;
}

/// 苹果暗黑美学版：可点击正背面解剖肌群热力图（容量 / 恢复状态 / 薄弱提醒）
class AppleMuscleMap extends StatelessWidget {
  final Map<String, MuscleStatus> statuses;
  final String mode; // volume | recovery | untrained
  final String selectedMuscle;
  final ValueChanged<String> onSelect;

  const AppleMuscleMap({
    super.key,
    required this.statuses,
    required this.mode,
    required this.selectedMuscle,
    required this.onSelect,
  });

  static Color colorFor(MuscleStatus? st, String mode) {
    if (st == null) return const Color(0xFF2C2C2E);
    if (mode == 'recovery') {
      if (st.status == 'fatigued') return AppleFitnessTheme.moveRed;
      if (st.status == 'recovering') return AppleFitnessTheme.appleAmber;
      if (st.status == 'detrained') return const Color(0xFF48484A);
      return AppleFitnessTheme.exerciseGreen;
    }
    if (mode == 'untrained') {
      if (st.sets <= 0) return AppleFitnessTheme.moveRed;
      if (st.sets < st.info.targetMin) return AppleFitnessTheme.appleAmber;
      return AppleFitnessTheme.exerciseGreen.withValues(alpha: 0.35);
    }
    if (st.sets <= 0) return const Color(0xFF2C2C2E);
    final ratio = (st.sets / math.max(1, st.info.targetMax)).clamp(0.0, 1.0);
    if (ratio < 0.35) return AppleFitnessTheme.standCyan.withValues(alpha: 0.55);
    if (ratio < 0.70) return AppleFitnessTheme.standCyan;
    return AppleFitnessTheme.acidLime;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  const Text('正面', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary)),
                  const SizedBox(height: 4),
                  _BodySilhouette(
                    isFront: true,
                    statuses: statuses,
                    mode: mode,
                    selected: selectedMuscle,
                    onSelect: onSelect,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  const Text('背面', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary)),
                  const SizedBox(height: 4),
                  _BodySilhouette(
                    isFront: false,
                    statuses: statuses,
                    mode: mode,
                    selected: selectedMuscle,
                    onSelect: onSelect,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // 快捷肌群点选胶囊，单手拇指 100% 精准切换
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: ['chest', 'back', 'shoulders', 'quads', 'hamstrings', 'glutes', 'biceps', 'triceps', 'abs', 'calves'].map((id) {
            final st = statuses[id];
            final active = selectedMuscle == id;
            final dotColor = colorFor(st, mode);
            return GestureDetector(
              onTap: () => onSelect(id),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: active ? AppleFitnessTheme.acidLime : AppleFitnessTheme.cardElevated,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 7, height: 7, decoration: BoxDecoration(color: active ? Colors.black : dotColor, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text(
                      st?.info.name ?? id,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.black : AppleFitnessTheme.labelPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BodySilhouette extends StatelessWidget {
  final bool isFront;
  final Map<String, MuscleStatus> statuses;
  final String mode;
  final String selected;
  final ValueChanged<String> onSelect;

  const _BodySilhouette({
    required this.isFront,
    required this.statuses,
    required this.mode,
    required this.selected,
    required this.onSelect,
  });

  List<(String, Rect)> _zones(Size s) {
    final w = s.width, h = s.height;
    Rect r(double x, double y, double rw, double rh) => Rect.fromLTWH(w * x, h * y, w * rw, h * rh);
    if (isFront) {
      return [
        ('traps', r(0.32, 0.14, 0.36, 0.05)),
        ('shoulders', r(0.20, 0.18, 0.12, 0.10)),
        ('shoulders', r(0.68, 0.18, 0.12, 0.10)),
        ('chest', r(0.33, 0.19, 0.16, 0.11)),
        ('chest', r(0.51, 0.19, 0.16, 0.11)),
        ('biceps', r(0.19, 0.29, 0.11, 0.12)),
        ('biceps', r(0.70, 0.29, 0.11, 0.12)),
        ('forearms', r(0.16, 0.42, 0.10, 0.12)),
        ('forearms', r(0.74, 0.42, 0.10, 0.12)),
        ('abs', r(0.36, 0.31, 0.28, 0.19)),
        ('quads', r(0.32, 0.52, 0.16, 0.22)),
        ('quads', r(0.52, 0.52, 0.16, 0.22)),
        ('calves', r(0.34, 0.76, 0.13, 0.18)),
        ('calves', r(0.53, 0.76, 0.13, 0.18)),
      ];
    }
    return [
      ('traps', r(0.32, 0.14, 0.36, 0.12)),
      ('shoulders', r(0.20, 0.18, 0.12, 0.10)),
      ('shoulders', r(0.68, 0.18, 0.12, 0.10)),
      ('back', r(0.31, 0.26, 0.18, 0.14)),
      ('back', r(0.51, 0.26, 0.18, 0.14)),
      ('lower_back', r(0.38, 0.40, 0.24, 0.09)),
      ('triceps', r(0.19, 0.29, 0.11, 0.12)),
      ('triceps', r(0.70, 0.29, 0.11, 0.12)),
      ('forearms', r(0.16, 0.42, 0.10, 0.12)),
      ('forearms', r(0.74, 0.42, 0.10, 0.12)),
      ('glutes', r(0.32, 0.50, 0.17, 0.11)),
      ('glutes', r(0.51, 0.50, 0.17, 0.11)),
      ('hamstrings', r(0.33, 0.62, 0.15, 0.13)),
      ('hamstrings', r(0.52, 0.62, 0.15, 0.13)),
      ('calves', r(0.34, 0.76, 0.13, 0.18)),
      ('calves', r(0.53, 0.76, 0.13, 0.18)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = math.min(constraints.maxWidth, 145.0);
        final h = w * 1.68;
        final size = Size(w, h);
        final zones = _zones(size);

        return GestureDetector(
          onTapUp: (details) {
            final p = details.localPosition;
            for (final (id, rect) in zones) {
              if (rect.inflate(4).contains(p)) {
                onSelect(id);
                return;
              }
            }
          },
          child: SizedBox(
            width: w,
            height: h,
            child: CustomPaint(
              painter: _SilhouettePainter(zones: zones, statuses: statuses, mode: mode, selected: selected),
            ),
          ),
        );
      },
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  final List<(String, Rect)> zones;
  final Map<String, MuscleStatus> statuses;
  final String mode;
  final String selected;

  _SilhouettePainter({required this.zones, required this.statuses, required this.mode, required this.selected});

  @override
  void paint(Canvas canvas, Size size) {
    // 头部轮廓
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.07),
      size.width * 0.095,
      Paint()..color = const Color(0xFF2C2C2E),
    );
    for (final (id, rect) in zones) {
      final fill = AppleMuscleMap.colorFor(statuses[id], mode);
      final isSel = id == selected;
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      canvas.drawRRect(rr, Paint()..color = fill);
      if (isSel) {
        canvas.drawRRect(
          rr,
          Paint()
            ..color = AppleFitnessTheme.acidLime
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SilhouettePainter oldDelegate) => true;
}

/// 苹果 Fitness 风格 3D 金属光泽奖章徽章（纯矢量 Cupertino 图标）
class AppleAwardMedal extends StatelessWidget {
  final AwardItem award;

  const AppleAwardMedal({super.key, required this.award});

  static IconData _iconFor(String id) {
    switch (id) {
      case 'first':
        return CupertinoIcons.bolt_fill;
      case 'w10':
        return CupertinoIcons.flame_fill;
      case 'w50':
        return CupertinoIcons.star_fill;
      case 'vol50k':
        return CupertinoIcons.shield_fill;
      case 'vol200k':
        return CupertinoIcons.sparkles;
      case 'bench100':
        return CupertinoIcons.rosette;
      case 'squat140':
        return CupertinoIcons.hare_fill;
      default:
        return CupertinoIcons.checkmark_seal_fill;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c1 = Color(award.gradientHex[0]);
    final c2 = Color(award.gradientHex[1]);
    return Column(
      children: [
        Opacity(
          opacity: award.unlocked ? 1.0 : 0.32,
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: award.unlocked ? [c1, c2] : [const Color(0xFF3A3A3C), const Color(0xFF1C1C1E)],
              ),
              boxShadow: award.unlocked
                  ? [BoxShadow(color: c1.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 4))]
                  : null,
              border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Center(
              child: Icon(
                _iconFor(award.id),
                size: 32,
                color: award.unlocked ? Colors.white : Colors.white54,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          award.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: award.unlocked ? AppleFitnessTheme.labelPrimary : AppleFitnessTheme.labelTertiary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          award.subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: AppleFitnessTheme.labelTertiary),
        ),
      ],
    );
  }
}
