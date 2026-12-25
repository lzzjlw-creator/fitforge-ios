import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/apple_theme.dart';

/// 苹果健身标志性三色同心活动圆环（带平滑动画、渐变扫掠与端帽柔光阴影）
class AppleActivityRings extends StatelessWidget {
  final double moveProgress;
  final double exerciseProgress;
  final double standProgress;
  final double size;
  final double strokeWidth;
  final bool animate;

  const AppleActivityRings({
    super.key,
    required this.moveProgress,
    required this.exerciseProgress,
    required this.standProgress,
    this.size = 152,
    this.strokeWidth = 15,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!animate) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ActivityRingsPainter(
            move: moveProgress,
            exercise: exerciseProgress,
            stand: standProgress,
            strokeWidth: strokeWidth,
          ),
        ),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _ActivityRingsPainter(
              move: moveProgress * t,
              exercise: exerciseProgress * t,
              stand: standProgress * t,
              strokeWidth: strokeWidth,
            ),
          ),
        );
      },
    );
  }
}

class _ActivityRingsPainter extends CustomPainter {
  final double move;
  final double exercise;
  final double stand;
  final double strokeWidth;

  _ActivityRingsPainter({
    required this.move,
    required this.exercise,
    required this.stand,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final gap = strokeWidth * 0.24;
    final outerR = (math.min(size.width, size.height) - strokeWidth) / 2;
    final midR = outerR - strokeWidth - gap;
    final innerR = midR - strokeWidth - gap;

    _drawRing(
      canvas,
      center,
      outerR,
      move,
      AppleFitnessTheme.moveRed,
      AppleFitnessTheme.moveRedBright,
    );
    if (midR > strokeWidth * 0.6) {
      _drawRing(
        canvas,
        center,
        midR,
        exercise,
        AppleFitnessTheme.exerciseGreen,
        AppleFitnessTheme.exerciseGreenBright,
      );
    }
    if (innerR > strokeWidth * 0.5) {
      _drawRing(
        canvas,
        center,
        innerR,
        stand,
        AppleFitnessTheme.standCyan,
        AppleFitnessTheme.standCyanBright,
      );
    }
  }

  void _drawRing(
    Canvas canvas,
    Offset center,
    double radius,
    double progress,
    Color startColor,
    Color endColor,
  ) {
    // 暗轨背景
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = startColor.withValues(alpha: 0.20);
    canvas.drawCircle(center, radius, trackPaint);

    final clamped = progress.clamp(0.0, 1.45);
    if (clamped <= 0.005) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = clamped * 2 * math.pi;
    const startAngle = -math.pi / 2;

    final shader = SweepGradient(
      startAngle: 0,
      endAngle: 2 * math.pi,
      colors: [startColor, endColor, startColor],
      stops: const [0.0, 0.72, 1.0],
      transform: const GradientRotation(startAngle),
    ).createShader(rect);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = shader;

    canvas.drawArc(rect, startAngle, math.min(sweep, 2 * math.pi), false, ringPaint);

    // 超过 100% 时绘制叠加高亮弧段和末端阴影（还原 Apple Watch 闭环超额效果）
    if (clamped > 1.0) {
      final overAngle = (clamped - 1.0) * 2 * math.pi;
      final tipAngle = startAngle + overAngle;
      final tipCenter = Offset(
        center.dx + radius * math.cos(tipAngle),
        center.dy + radius * math.sin(tipAngle),
      );
      canvas.drawCircle(
        tipCenter,
        strokeWidth * 0.54,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      final overPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = endColor;
      canvas.drawArc(rect, startAngle, overAngle, false, overPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityRingsPainter oldDelegate) {
    return oldDelegate.move != move ||
        oldDelegate.exercise != exercise ||
        oldDelegate.stand != stand ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// 顶部紧凑单圆环进度（用于组间休息倒计时）
class SingleGlowRing extends StatelessWidget {
  final double progress;
  final Color color;
  final double size;
  final double strokeWidth;
  final Widget? child;

  const SingleGlowRing({
    super.key,
    required this.progress,
    required this.color,
    this.size = 56,
    this.strokeWidth = 5.5,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _SingleRingPainter(progress: progress, color: color, strokeWidth: strokeWidth),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _SingleRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _SingleRingPainter({required this.progress, required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = (math.min(size.width, size.height) - strokeWidth) / 2;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = color.withValues(alpha: 0.2),
    );
    final sweep = progress.clamp(0.0, 1.0) * 2 * math.pi;
    if (sweep > 0.01) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SingleRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
