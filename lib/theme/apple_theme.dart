import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Apple Fitness（苹果健身）纯正 OLED 深色视觉设计系统
class AppleFitnessTheme {
  // === 核心表面色彩 ===
  static const Color bgBlack = Color(0xFF000000);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color cardElevated = Color(0xFF2C2C2E);
  static const Color hairline = Color(0xFF38383A);

  // === 文字层级 ===
  static const Color labelPrimary = Color(0xFFFFFFFF);
  static const Color labelSecondary = Color(0xFFAEAEB2);
  static const Color labelTertiary = Color(0xFF8E8E93);

  // === Apple Activity Rings 标志性三环色 ===
  static const Color moveRed = Color(0xFFFA114F);
  static const Color moveRedBright = Color(0xFFFF375F);
  static const Color exerciseGreen = Color(0xFF92E82A);
  static const Color exerciseGreenBright = Color(0xFFA6FF00);
  static const Color standCyan = Color(0xFF00D4FF);
  static const Color standCyanBright = Color(0xFF5AC8FA);

  // === Apple Fitness 功能强调色 ===
  static const Color acidLime = Color(0xFFA6FF00);
  static const Color appleAmber = Color(0xFFFF9F0A);
  static const Color appleBlue = Color(0xFF0A84FF);
  static const Color applePurple = Color(0xFFBF5AF2);
  static const Color appleTeal = Color(0xFF30D158);
  static const Color appleCoral = Color(0xFFFF453A);

  // === 费力程度 1–10 光谱配色（复刻 iOS 18 / watchOS 11 Apple Fitness）===
  static Color effortColor(int level) {
    final l = level.clamp(1, 10);
    if (l <= 3) return const Color(0xFF30D158); // 轻松：清新绿
    if (l <= 5) return const Color(0xFF0A84FF); // 适中：活力蓝
    if (l <= 7) return const Color(0xFFBF5AF2); // 较吃力：能量紫
    if (l <= 9) return const Color(0xFFFF375F); // 高强度：玫瑰红
    return const Color(0xFFFA114F);             // 极限：品红
  }

  static String effortTitle(int level) {
    switch (level.clamp(1, 10)) {
      case 1:
      case 2:
        return '非常轻松';
      case 3:
        return '轻松恢复';
      case 4:
      case 5:
        return '中等强度';
      case 6:
        return '略感吃力';
      case 7:
        return '高强度推进';
      case 8:
        return '非常吃力';
      case 9:
        return '接近极限';
      default:
        return '竭尽全力';
    }
  }

  static String effortDesc(int level) {
    switch (level.clamp(1, 10)) {
      case 1:
      case 2:
      case 3:
        return '呼吸平稳，可轻松聊天，适合恢复与热身。';
      case 4:
      case 5:
      case 6:
        return '稳定输出、略有灼烧感，核心肌群充分募集。';
      case 7:
      case 8:
        return '最后几次需要高度专注，达到高效肌肥大刺激。';
      default:
        return '几乎无保留次数 (RIR 0–1)，需要充足睡眠与营养恢复。';
    }
  }

  // === 字体排版辅助（开启等宽数字防止计时/重量跳动）===
  static TextStyle tabularNumber({
    double size = 28,
    FontWeight weight = FontWeight.w700,
    Color color = labelPrimary,
    double letterSpacing = -0.5,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgBlack,
      colorScheme: const ColorScheme.dark(
        surface: cardDark,
        primary: acidLime,
        onPrimary: Color(0xFF000000),
        secondary: standCyan,
        error: appleCoral,
      ),
      cupertinoOverrideTheme: const CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: acidLime,
        scaffoldBackgroundColor: bgBlack,
        barBackgroundColor: Color(0xCC161618),
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: hairline,
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
    );
  }
}

/// 苹果风格大圆角卡片容器
class AppleCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;
  final double radius;
  final Gradient? gradient;

  const AppleCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.onTap,
    this.radius = 22,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? AppleFitnessTheme.cardDark) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 0.6,
        ),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: box,
    );
  }
}

/// 苹果风格区块标题 + 右侧「显示更多」
class AppleSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppleSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2, right: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppleFitnessTheme.labelPrimary,
            ),
          ),
          if (actionLabel != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppleFitnessTheme.acidLime,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
