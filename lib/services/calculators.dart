import 'dart:math' as math;
import 'package:flutter/material.dart';

class PlateSpec {
  final double weight;
  final Color color;
  final Color textColor;
  final double heightRatio;
  final double widthPx;
  final String label;

  const PlateSpec({
    required this.weight,
    required this.color,
    required this.textColor,
    required this.heightRatio,
    required this.widthPx,
    required this.label,
  });
}

class PlateCalcResult {
  final List<PlateSpec> perSide;
  final double barWeight;
  final double loadedTotal;
  final double remainder;

  const PlateCalcResult({
    required this.perSide,
    required this.barWeight,
    required this.loadedTotal,
    required this.remainder,
  });

  /// 按重量从大到小输出单侧配片说明
  String breakdownText(String unit) {
    if (perSide.isEmpty) return '仅空杆，无需装片';
    final counts = <double, int>{};
    final labels = <double, String>{};
    for (final p in perSide) {
      counts[p.weight] = (counts[p.weight] ?? 0) + 1;
      labels[p.weight] = p.label;
    }
    final keys = counts.keys.toList()..sort((a, b) => b.compareTo(a));
    return keys.map((k) => '${labels[k]}$unit×${counts[k]}').join(' + ');
  }
}

class TdeeResult {
  final int bmr;
  final int tdee;
  final int targetKcal;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final double bmi;

  const TdeeResult({
    required this.bmr,
    required this.tdee,
    required this.targetKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.bmi,
  });
}

class OverloadSuggestion {
  final String kind; // 'up' | 'reps' | 'hold' | 'deload'
  final String message;
  final double targetWeightKg;
  final int targetReps;

  const OverloadSuggestion({
    required this.kind,
    required this.message,
    required this.targetWeightKg,
    required this.targetReps,
  });
}

/// 纯 Dart 健身计算引擎：1RM 多公式、IPF 杠铃配片、热身阶梯、TDEE、心率区间、7日均线
class FitnessCalculators {
  static double estimate1RM(double weight, int reps, {String formula = 'epley', double rpe = 10.0}) {
    if (weight <= 0 || reps <= 0) return 0;
    final rir = (rpe >= 5 && rpe < 10) ? (10.0 - rpe) : 0.0;
    final effReps = reps + rir;
    if (effReps <= 1) return (weight * 10).roundToDouble() / 10;

    double res;
    switch (formula) {
      case 'brzycki':
        res = effReps >= 37 ? weight * (1 + effReps / 30) : weight * (36 / (37 - effReps));
        break;
      case 'lombardi':
        res = weight * math.pow(effReps, 0.10);
        break;
      case 'oconner':
        res = weight * (1 + effReps / 40);
        break;
      case 'epley':
      default:
        res = weight * (1 + effReps / 30);
        break;
    }
    return (res * 10).roundToDouble() / 10;
  }

  static List<Map<String, dynamic>> rmPercentageTable(double oneRM) {
    const defs = [
      (1, 100, '极限测试'),
      (2, 95, '最大力量'),
      (3, 93, '绝对力量'),
      (5, 87, '5×5 力量'),
      (6, 85, '力量肌肥大'),
      (8, 80, '黄金肌肥大'),
      (10, 75, '肌肥大区间'),
      (12, 70, '肌肥大泵感'),
      (15, 65, '肌耐力'),
    ];
    return defs.map((d) {
      final w = ((oneRM * d.$2 / 100) * 2).round() / 2.0;
      return {'reps': d.$1, 'pct': d.$2, 'weight': w, 'goal': d.$3};
    }).toList();
  }

  static const List<PlateSpec> ipfKg = [
    PlateSpec(weight: 25, color: Color(0xFFFF3B30), textColor: Colors.white, heightRatio: 1.0, widthPx: 22, label: '25'),
    PlateSpec(weight: 20, color: Color(0xFF0A84FF), textColor: Colors.white, heightRatio: 1.0, widthPx: 20, label: '20'),
    PlateSpec(weight: 15, color: Color(0xFFFFD60A), textColor: Colors.black, heightRatio: 0.88, widthPx: 19, label: '15'),
    PlateSpec(weight: 10, color: Color(0xFF30D158), textColor: Colors.black, heightRatio: 0.78, widthPx: 18, label: '10'),
    PlateSpec(weight: 5, color: Color(0xFFF2F2F7), textColor: Colors.black, heightRatio: 0.65, widthPx: 16, label: '5'),
    PlateSpec(weight: 2.5, color: Color(0xFF48484A), textColor: Colors.white, heightRatio: 0.55, widthPx: 20, label: '2.5'),
    PlateSpec(weight: 1.25, color: Color(0xFF8E8E93), textColor: Colors.black, heightRatio: 0.46, widthPx: 24, label: '1.25'),
  ];

  static const List<PlateSpec> ipfLb = [
    PlateSpec(weight: 45, color: Color(0xFF0A84FF), textColor: Colors.white, heightRatio: 1.0, widthPx: 22, label: '45'),
    PlateSpec(weight: 35, color: Color(0xFFFFD60A), textColor: Colors.black, heightRatio: 0.88, widthPx: 20, label: '35'),
    PlateSpec(weight: 25, color: Color(0xFF30D158), textColor: Colors.black, heightRatio: 0.78, widthPx: 19, label: '25'),
    PlateSpec(weight: 10, color: Color(0xFFF2F2F7), textColor: Colors.black, heightRatio: 0.65, widthPx: 17, label: '10'),
    PlateSpec(weight: 5, color: Color(0xFF48484A), textColor: Colors.white, heightRatio: 0.55, widthPx: 17, label: '5'),
    PlateSpec(weight: 2.5, color: Color(0xFF8E8E93), textColor: Colors.black, heightRatio: 0.46, widthPx: 20, label: '2.5'),
  ];

  static PlateCalcResult calculatePlates(double targetWeight, double barWeight, {String unit = 'kg'}) {
    final catalog = unit == 'lb' ? ipfLb : ipfKg;
    if (targetWeight <= barWeight) {
      return PlateCalcResult(perSide: const [], barWeight: barWeight, loadedTotal: barWeight, remainder: 0);
    }
    double remPerSide = (targetWeight - barWeight) / 2.0;
    final perSide = <PlateSpec>[];
    for (final p in catalog) {
      while (remPerSide >= p.weight - 0.001) {
        perSide.add(p);
        remPerSide = ((remPerSide - p.weight) * 1000).round() / 1000.0;
      }
    }
    final sideSum = perSide.fold<double>(0, (s, p) => s + p.weight);
    final loaded = ((barWeight + sideSum * 2) * 100).round() / 100.0;
    final rem = ((targetWeight - loaded) * 100).round() / 100.0;
    return PlateCalcResult(perSide: perSide, barWeight: barWeight, loadedTotal: loaded, remainder: rem);
  }

  static List<Map<String, dynamic>> generateWarmupSets(double workingKg, {double barKg = 20.0}) {
    double roundStep(double v) => math.max(barKg, (v / 2.5).round() * 2.5);
    if (workingKg <= barKg * 1.25) {
      return [
        {'weightKg': barKg, 'reps': 10, 'pct': 100, 'note': '空杆激活神经与关节'},
      ];
    }
    final out = <Map<String, dynamic>>[
      {'weightKg': barKg, 'reps': 10, 'pct': (barKg / workingKg * 100).round(), 'note': '空杆建立轨迹'},
    ];
    final w50 = roundStep(workingKg * 0.50);
    if (w50 > barKg && w50 < workingKg) {
      out.add({'weightKg': w50, 'reps': 6, 'pct': 50, 'note': '轻负荷热身'});
    }
    final w72 = roundStep(workingKg * 0.72);
    if (w72 > w50 && w72 < workingKg) {
      out.add({'weightKg': w72, 'reps': 3, 'pct': 72, 'note': '中负荷神经募集'});
    }
    final w88 = roundStep(workingKg * 0.88);
    if (w88 > w72 && w88 < workingKg) {
      out.add({'weightKg': w88, 'reps': 1, 'pct': 88, 'note': '重负荷适应不累'});
    }
    return out;
  }

  static TdeeResult calculateTdee({
    required bool isMale,
    required int age,
    required double heightCm,
    required double weightKg,
    required double activityFactor,
    required String goal, // cut | maintain | bulk
  }) {
    final bmr = isMale
        ? 10 * weightKg + 6.25 * heightCm - 5 * age + 5
        : 10 * weightKg + 6.25 * heightCm - 5 * age - 161;
    final tdee = (bmr * activityFactor).round();
    int target = tdee;
    double pPerKg = 2.0;
    if (goal == 'cut') {
      target = math.max(1200, tdee - 400);
      pPerKg = 2.2;
    } else if (goal == 'bulk') {
      target = tdee + 300;
      pPerKg = 1.9;
    }
    final protein = (weightKg * pPerKg).round();
    final fat = ((target * 0.25) / 9).round();
    final carbs = math.max(50, ((target - protein * 4 - fat * 9) / 4).round());
    final bmi = ((weightKg / math.pow(heightCm / 100, 2)) * 10).round() / 10.0;
    return TdeeResult(
      bmr: bmr.round(),
      tdee: tdee,
      targetKcal: target,
      proteinG: protein,
      carbsG: carbs,
      fatG: fat,
      bmi: bmi,
    );
  }

  static List<double> movingAverage(List<double> values, {int window = 7}) {
    final res = <double>[];
    for (int i = 0; i < values.length; i++) {
      final start = math.max(0, i - window + 1);
      double sum = 0;
      for (int j = start; j <= i; j++) {
        sum += values[j];
      }
      res.add((sum / (i - start + 1) * 100).round() / 100.0);
    }
    return res;
  }
}
