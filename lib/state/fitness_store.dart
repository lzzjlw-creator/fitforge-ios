import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/fitness_catalog.dart';
import '../models/fitness_models.dart';
import '../services/calculators.dart';

class DayRingSnapshot {
  final String dateKey;
  final int moveKcal;
  final int moveGoal;
  final int exerciseMin;
  final int exerciseGoal;
  final int waterMl;
  final int waterGoal;
  final int steps;

  const DayRingSnapshot({
    required this.dateKey,
    required this.moveKcal,
    required this.moveGoal,
    required this.exerciseMin,
    required this.exerciseGoal,
    required this.waterMl,
    required this.waterGoal,
    required this.steps,
  });

  double get moveProgress => moveGoal > 0 ? moveKcal / moveGoal : 0;
  double get exerciseProgress => exerciseGoal > 0 ? exerciseMin / exerciseGoal : 0;
  double get standProgress => waterGoal > 0 ? waterMl / waterGoal : 0;
  bool get allClosed => moveProgress >= 1.0 && exerciseProgress >= 1.0 && standProgress >= 1.0;
}

class MuscleStatus {
  final MuscleGroupInfo info;
  final double sets;
  final int volumeKg;
  final int recoveryPct;
  final String status; // fatigued | recovering | fresh | detrained

  const MuscleStatus({
    required this.info,
    required this.sets,
    required this.volumeKg,
    required this.recoveryPct,
    required this.status,
  });
}

class TrendMetric {
  final String title;
  final String valueText;
  final String compareText;
  final bool isUp;
  final bool isPositive;

  const TrendMetric({
    required this.title,
    required this.valueText,
    required this.compareText,
    required this.isUp,
    required this.isPositive,
  });
}

class AwardItem {
  final String id;
  final String title;
  final String subtitle;
  final String symbol;
  final List<int> gradientHex;
  final bool unlocked;
  final double progress;

  const AwardItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.symbol,
    required this.gradientHex,
    required this.unlocked,
    required this.progress,
  });
}

class ExercisePR {
  final String exerciseId;
  double max1RM;
  String? max1RMDate;
  double maxWeightKg;
  int maxWeightReps;
  double maxSetVolumeKg;

  ExercisePR({
    required this.exerciseId,
    this.max1RM = 0,
    this.max1RMDate,
    this.maxWeightKg = 0,
    this.maxWeightReps = 0,
    this.maxSetVolumeKg = 0,
  });
}

/// 本地持久化核心状态管理（零浏览器依赖，全平台原生离线运行）
class FitnessStore extends ChangeNotifier {
  static const String _storageKey = 'fitforge_ios_state_v1';

  AppSettings settings = AppSettings();
  List<ExerciseDef> customExercises = [];
  Map<String, String> exerciseNotes = {
    'bench_press': '中指对准滚花环，脚踩实地面锁紧肩胛。',
    'squat': '瓦氏呼吸绷紧核心，膝盖对准脚尖方向。',
  };
  List<RoutineTemplate> routines = FitnessCatalog.defaultRoutines();
  List<WorkoutSession> workouts = [];
  List<BodyWeightEntry> bodyWeights = [];
  List<BodyMeasurementEntry> bodyMeasurements = [];
  Map<String, List<FoodLogEntry>> nutritionLogs = {};
  Map<String, DailyActivityLog> dailyLogs = {};

  // 当前正在进行的实时训练（本地草稿防丢失）
  WorkoutSession? activeWorkout;
  DateTime? activeStartedAt;
  bool activePaused = false;
  int activeAccumulatedSec = 0;

  bool initialized = false;

  FitnessStore({bool loadSeedSync = false}) {
    if (loadSeedSync) {
      _applySeed(withData: true);
      initialized = true;
    }
  }

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _loadFromJsonMap(jsonDecode(raw) as Map<String, dynamic>);
      } else {
        _applySeed(withData: true);
        await _persist();
      }
    } catch (_) {
      _applySeed(withData: true);
    }
    initialized = true;
    notifyListeners();
  }

  void _applySeed({required bool withData}) {
    settings = AppSettings();
    customExercises = [];
    routines = FitnessCatalog.defaultRoutines();
    activeWorkout = null;
    if (withData) {
      final bundle = FitnessCatalog.generateSeedBundle();
      workouts = (bundle['workouts'] as List<WorkoutSession>);
      bodyWeights = (bundle['weights'] as List<BodyWeightEntry>);
      bodyMeasurements = (bundle['measures'] as List<BodyMeasurementEntry>);
      nutritionLogs = (bundle['nutrition'] as Map<String, List<FoodLogEntry>>);
      dailyLogs = (bundle['dailyLogs'] as Map<String, DailyActivityLog>);
    } else {
      workouts = [];
      bodyWeights = [];
      bodyMeasurements = [];
      nutritionLogs = {};
      dailyLogs = {};
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, exportJson());
    } catch (_) {}
  }

  void _commit() {
    notifyListeners();
    _persist();
  }

  Future<void> resetData({required bool withDemo}) async {
    _applySeed(withData: withDemo);
    await _persist();
    notifyListeners();
  }

  // === 单位换算 ===
  String get weightUnit => settings.weightUnit;
  String get lengthUnit => settings.lengthUnit;

  double displayWeight(double kg) {
    final v = settings.weightUnit == 'lb' ? kg * 2.20462 : kg;
    return (v * 10).round() / 10.0;
  }

  double toKg(double displayVal) {
    final v = settings.weightUnit == 'lb' ? displayVal / 2.20462 : displayVal;
    return (v * 100).round() / 100.0;
  }

  double displayLength(double cm) {
    final v = settings.lengthUnit == 'in' ? cm / 2.54 : cm;
    return (v * 10).round() / 10.0;
  }

  double toCm(double displayVal) {
    final v = settings.lengthUnit == 'in' ? displayVal * 2.54 : displayVal;
    return (v * 10).round() / 10.0;
  }

  String fmtWeight(double kg, {bool unit = true}) {
    final v = displayWeight(kg);
    final str = v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
    return unit ? '$str $weightUnit' : str;
  }

  String fmtVolume(int kg) {
    final v = displayWeight(kg.toDouble());
    if (v >= 10000) return '${(v / 1000).toStringAsFixed(1)}k $weightUnit';
    return '${v.round()} $weightUnit';
  }

  // === 动作库查询 ===
  List<ExerciseDef> get allExercises => [...FitnessCatalog.defaultExercises, ...customExercises];

  ExerciseDef? getExercise(String id) {
    for (final e in allExercises) {
      if (e.id == id) return e;
    }
    return null;
  }

  double get latestBodyWeightKg {
    if (bodyWeights.isEmpty) return 73.5;
    final sorted = [...bodyWeights]..sort((a, b) => a.date.compareTo(b.date));
    return sorted.last.weightKg;
  }

  // === Apple Activity Rings 每日三环快照 ===
  DayRingSnapshot getRingSnapshot(DateTime date) {
    final k = FitnessCatalog.dateKey(date);
    final base = dailyLogs[k] ?? DailyActivityLog(date: k, baseMoveKcal: 160, baseExerciseMin: 6, waterMl: 0, steps: 4200);
    int workoutKcal = 0;
    int workoutMin = 0;
    for (final w in workouts) {
      if (FitnessCatalog.dateKey(w.date) == k) {
        workoutKcal += w.activeKcal;
        workoutMin += (w.durationSec / 60).round();
      }
    }
    return DayRingSnapshot(
      dateKey: k,
      moveKcal: base.baseMoveKcal + workoutKcal,
      moveGoal: settings.moveGoalKcal,
      exerciseMin: base.baseExerciseMin + workoutMin,
      exerciseGoal: settings.exerciseGoalMin,
      waterMl: base.waterMl,
      waterGoal: settings.waterGoalMl,
      steps: base.steps,
    );
  }

  List<DayRingSnapshot> getRecent7DaysRings() {
    final now = DateTime.now();
    return List.generate(7, (i) => getRingSnapshot(now.subtract(Duration(days: 6 - i))));
  }

  // === 训练统计计算（排除热身组 W）===
  int calcSessionVolumeKg(WorkoutSession w) {
    double vol = 0;
    final bw = latestBodyWeightKg;
    for (final ex in w.exercises) {
      final def = getExercise(ex.exerciseId);
      for (final s in ex.sets) {
        if (!s.done || s.setType == 'W') continue;
        if (def?.type == ExerciseRecordType.cardio || def?.type == ExerciseRecordType.duration) continue;
        final effW = def?.type == ExerciseRecordType.bodyweightReps ? math.max(0.0, bw + s.weightKg) : s.weightKg;
        vol += effW * s.reps;
      }
    }
    return vol.round();
  }

  int calcSessionWorkingSets(WorkoutSession w) {
    int count = 0;
    for (final ex in w.exercises) {
      for (final s in ex.sets) {
        if (s.done && s.setType != 'W') count++;
      }
    }
    return count;
  }

  // === 单动作历史与渐进超负荷引擎 ===
  List<({String date, double best1RM, double maxWeight, int volume, List<WorkoutSet> workingSets})> getExerciseHistory(String exerciseId) {
    final def = getExercise(exerciseId);
    final bw = latestBodyWeightKg;
    final sorted = [...workouts]..sort((a, b) => a.date.compareTo(b.date));
    final out = <({String date, double best1RM, double maxWeight, int volume, List<WorkoutSet> workingSets})>[];

    for (final w in sorted) {
      final match = w.exercises.where((e) => e.exerciseId == exerciseId).toList();
      if (match.isEmpty) continue;
      final working = match.first.sets.where((s) => s.done && s.setType != 'W').toList();
      if (working.isEmpty) continue;

      double best1rm = 0;
      double maxW = 0;
      double vol = 0;
      for (final s in working) {
        final effW = def?.type == ExerciseRecordType.bodyweightReps ? math.max(0.0, bw + s.weightKg) : s.weightKg;
        final e1 = FitnessCalculators.estimate1RM(effW, s.reps, formula: settings.oneRMFormula, rpe: s.rpe);
        if (e1 > best1rm) best1rm = e1;
        if (effW > maxW) maxW = effW;
        vol += effW * s.reps;
      }
      out.add((
        date: FitnessCatalog.dateKey(w.date),
        best1RM: best1rm,
        maxWeight: maxW,
        volume: vol.round(),
        workingSets: working,
      ));
    }
    return out;
  }

  List<WorkoutSet> getLastWorkingSets(String exerciseId) {
    final hist = getExerciseHistory(exerciseId);
    return hist.isEmpty ? const [] : hist.last.workingSets;
  }

  OverloadSuggestion? getOverloadSuggestion(
    String exerciseId, {
    String mode = 'dp',
    double incrementKg = 2.5,
    String repRange = '8-12',
  }) {
    final def = getExercise(exerciseId);
    if (def == null || def.type == ExerciseRecordType.cardio || def.type == ExerciseRecordType.duration) {
      return null;
    }
    final hist = getExerciseHistory(exerciseId);
    if (hist.isEmpty) return null;
    final lastSets = hist.last.workingSets;
    if (lastSets.isEmpty) return null;

    final parts = repRange.split('-').map((p) => int.tryParse(p.trim())).whereType<int>().toList();
    final minRep = parts.isNotEmpty ? parts.first : 8;
    final maxRep = parts.length > 1 ? parts[1] : minRep;

    final topW = lastSets.map((s) => s.weightKg).reduce(math.max);
    final minDoneReps = lastSets.map((s) => s.reps).reduce(math.min);
    final avgReps = (lastSets.fold<int>(0, (s, x) => s + x.reps) / lastSets.length).round();

    if (hist.length >= 3) {
      final r3 = hist.sublist(hist.length - 3);
      if (r3[2].best1RM <= r3[1].best1RM && r3[1].best1RM <= r3[0].best1RM) {
        final deloadW = ((topW * 0.9) * 2).round() / 2.0;
        return OverloadSuggestion(
          kind: 'deload',
          message: '停滞提醒 · 建议减载至 ${fmtWeight(deloadW)}',
          targetWeightKg: deloadW,
          targetReps: minRep,
        );
      }
    }

    if (mode == 'lp') {
      if (minDoneReps >= minRep) {
        final nextW = ((topW + incrementKg) * 2).round() / 2.0;
        return OverloadSuggestion(
          kind: 'up',
          message: '线性突破 · 建议加重至 ${fmtWeight(nextW)} × $minRep次',
          targetWeightKg: nextW,
          targetReps: minRep,
        );
      }
      return OverloadSuggestion(
        kind: 'hold',
        message: '稳固负荷 · 保持 ${fmtWeight(topW)} 冲满 $minRep次',
        targetWeightKg: topW,
        targetReps: minRep,
      );
    }

    if (minDoneReps >= maxRep) {
      final nextW = ((topW + incrementKg) * 2).round() / 2.0;
      return OverloadSuggestion(
        kind: 'up',
        message: '双重渐进 · 建议进阶至 ${fmtWeight(nextW)} × $minRep次',
        targetWeightKg: nextW,
        targetReps: minRep,
      );
    }
    final nextReps = math.min(maxRep, avgReps + 1);
    return OverloadSuggestion(
      kind: 'reps',
      message: '双重渐进 · 保持 ${fmtWeight(topW)} 冲刺 $nextReps次',
      targetWeightKg: topW,
      targetReps: nextReps,
    );
  }

  // === 全量 PR 与单组破纪录检测 ===
  Map<String, ExercisePR> getAllPRs({String? excludeWorkoutId}) {
    final prs = <String, ExercisePR>{};
    final bw = latestBodyWeightKg;
    for (final w in workouts) {
      if (excludeWorkoutId != null && w.id == excludeWorkoutId) continue;
      final dKey = FitnessCatalog.dateKey(w.date);
      for (final ex in w.exercises) {
        final def = getExercise(ex.exerciseId);
        if (def?.type == ExerciseRecordType.cardio || def?.type == ExerciseRecordType.duration) continue;
        for (final s in ex.sets) {
          if (!s.done || s.setType == 'W') continue;
          final effW = def?.type == ExerciseRecordType.bodyweightReps ? math.max(0.0, bw + s.weightKg) : s.weightKg;
          if (effW <= 0 || s.reps <= 0) continue;
          final rec = prs.putIfAbsent(ex.exerciseId, () => ExercisePR(exerciseId: ex.exerciseId));
          final e1 = FitnessCalculators.estimate1RM(effW, s.reps, formula: settings.oneRMFormula, rpe: s.rpe);
          final vol = effW * s.reps;
          if (e1 > rec.max1RM) {
            rec.max1RM = e1;
            rec.max1RMDate = dKey;
          }
          if (effW > rec.maxWeightKg || (effW == rec.maxWeightKg && s.reps > rec.maxWeightReps)) {
            rec.maxWeightKg = effW;
            rec.maxWeightReps = s.reps;
          }
          if (vol > rec.maxSetVolumeKg) rec.maxSetVolumeKg = vol;
        }
      }
    }
    return prs;
  }

  List<String> detectSetPRs(String exerciseId, WorkoutSet set) {
    if (set.setType == 'W') return const [];
    final def = getExercise(exerciseId);
    if (def == null || def.type == ExerciseRecordType.cardio || def.type == ExerciseRecordType.duration) {
      return const [];
    }
    final prev = getAllPRs()[exerciseId];
    if (prev == null) return const [];
    final bw = latestBodyWeightKg;
    final effW = def.type == ExerciseRecordType.bodyweightReps ? math.max(0.0, bw + set.weightKg) : set.weightKg;
    if (effW <= 0 || set.reps <= 0) return const [];

    final badges = <String>[];
    final e1 = FitnessCalculators.estimate1RM(effW, set.reps, formula: settings.oneRMFormula, rpe: set.rpe);
    if (e1 > prev.max1RM + 0.1) badges.add('1RM 新纪录');
    if (effW > prev.maxWeightKg) badges.add('最大重量 PR');
    if (effW * set.reps > prev.maxSetVolumeKg) badges.add('单组容量 PR');
    return badges;
  }

  // === 肌群容量与恢复度分析 ===
  Map<String, MuscleStatus> getMuscleStatuses({int daysWindow = 7}) {
    final now = DateTime.now();
    final bw = latestBodyWeightKg;
    final setsMap = <String, double>{};
    final volMap = <String, double>{};
    final lastTime = <String, DateTime>{};

    for (final w in workouts) {
      final diffHours = now.difference(w.date).inMinutes / 60.0;
      if (diffHours < 0) continue;
      for (final ex in w.exercises) {
        final def = getExercise(ex.exerciseId);
        if (def == null) continue;
        final working = ex.sets.where((s) => s.done && s.setType != 'W').toList();
        if (working.isEmpty) continue;

        double exVol = 0;
        for (final s in working) {
          final effW = def.type == ExerciseRecordType.bodyweightReps ? math.max(0.0, bw + s.weightKg) : s.weightKg;
          exVol += effW * math.max(1, s.reps);
        }

        void apply(String mId, double factor) {
          if (diffHours <= daysWindow * 24) {
            setsMap[mId] = (setsMap[mId] ?? 0) + working.length * factor;
            volMap[mId] = (volMap[mId] ?? 0) + exVol * factor;
          }
          if (factor >= 0.5 && (lastTime[mId] == null || w.date.isAfter(lastTime[mId]!))) {
            lastTime[mId] = w.date;
          }
        }

        apply(def.muscle, 1.0);
        for (final sec in def.secondary) {
          apply(sec, 0.5);
        }
      }
    }

    final result = <String, MuscleStatus>{};
    for (final m in FitnessCatalog.muscleGroups.values) {
      final lt = lastTime[m.id];
      int pct = 100;
      String status = 'detrained';
      if (lt != null) {
        final hrs = now.difference(lt).inMinutes / 60.0;
        pct = math.min(100, (hrs / m.recoveryHours * 100).round());
        if (pct < 55) {
          status = 'fatigued';
        } else if (pct < 90) {
          status = 'recovering';
        } else if (hrs > 240) {
          status = 'detrained';
        } else {
          status = 'fresh';
        }
      }
      result[m.id] = MuscleStatus(
        info: m,
        sets: ((setsMap[m.id] ?? 0) * 10).round() / 10.0,
        volumeKg: (volMap[m.id] ?? 0).round(),
        recoveryPct: pct,
        status: status,
      );
    }
    return result;
  }

  // === Apple Fitness 风格「趋势」箭头指标 ===
  List<TrendMetric> getAppleTrends() {
    final now = DateTime.now();
    final d14 = now.subtract(const Duration(days: 14));
    final d28 = now.subtract(const Duration(days: 28));

    double recentVol = 0, prevVol = 0;
    int recentMin = 0, prevMin = 0;
    int recentKcal = 0, prevKcal = 0;
    int recentCnt = 0, prevCnt = 0;

    for (final w in workouts) {
      if (w.date.isAfter(d14)) {
        recentVol += calcSessionVolumeKg(w);
        recentMin += (w.durationSec / 60).round();
        recentKcal += w.activeKcal;
        recentCnt++;
      } else if (w.date.isAfter(d28)) {
        prevVol += calcSessionVolumeKg(w);
        prevMin += (w.durationSec / 60).round();
        prevKcal += w.activeKcal;
        prevCnt++;
      }
    }

    final prs = getAllPRs();
    final big3 = (prs['bench_press']?.max1RM ?? 0) + (prs['squat']?.max1RM ?? 0) + (prs['deadlift']?.max1RM ?? 0);
    final sortedW = [...bodyWeights]..sort((a, b) => a.date.compareTo(b.date));
    final wDelta = sortedW.length >= 2 ? sortedW.last.weightKg - sortedW.first.weightKg : 0.0;

    return [
      TrendMetric(
        title: '双周训练容量',
        valueText: fmtVolume(recentVol.round()),
        compareText: '前期 ${fmtVolume(prevVol.round())}',
        isUp: recentVol >= prevVol,
        isPositive: recentVol >= prevVol,
      ),
      TrendMetric(
        title: '锻炼总时长',
        valueText: '$recentMin 分钟',
        compareText: '前期 $prevMin 分钟',
        isUp: recentMin >= prevMin,
        isPositive: recentMin >= prevMin,
      ),
      TrendMetric(
        title: '体能活动消耗',
        valueText: '$recentKcal 千卡',
        compareText: '前期 $prevKcal 千卡',
        isUp: recentKcal >= prevKcal,
        isPositive: recentKcal >= prevKcal,
      ),
      TrendMetric(
        title: '三大项 1RM 总和',
        valueText: fmtWeight(big3),
        compareText: '${(big3 / latestBodyWeightKg).toStringAsFixed(2)}× 体重比',
        isUp: true,
        isPositive: true,
      ),
      TrendMetric(
        title: '体重趋势',
        valueText: fmtWeight(latestBodyWeightKg),
        compareText: '累计 ${wDelta >= 0 ? '+' : ''}${displayWeight(wDelta)} $weightUnit',
        isUp: wDelta > 0,
        isPositive: (latestBodyWeightKg - settings.goalWeightKg).abs() <= (sortedW.isNotEmpty ? (sortedW.first.weightKg - settings.goalWeightKg).abs() : 99),
      ),
      TrendMetric(
        title: '双周训练频次',
        valueText: '$recentCnt 次',
        compareText: '前期 $prevCnt 次',
        isUp: recentCnt >= prevCnt,
        isPositive: recentCnt >= prevCnt,
      ),
    ];
  }

  // === Apple Fitness 风格 3D 金属光泽奖章 ===
  List<AwardItem> getAwards() {
    final totalVol = workouts.fold<int>(0, (s, w) => s + calcSessionVolumeKg(w));
    final prs = getAllPRs();
    final bench = prs['bench_press']?.max1RM ?? 0;
    final squat = prs['squat']?.max1RM ?? 0;
    final deadlift = prs['deadlift']?.max1RM ?? 0;
    final big3 = bench + squat + deadlift;
    final totalW = workouts.length;

    return [
      AwardItem(id: 'first', title: '首次开练', subtitle: '完成第 1 次体能训练', symbol: '⚡', gradientHex: [0xFFA6FF00, 0xFF30D158], unlocked: totalW >= 1, progress: math.min(1, totalW / 1)),
      AwardItem(id: 'w10', title: '铁馆常客', subtitle: '累计完成 10 次训练', symbol: '🔥', gradientHex: [0xFFFA114F, 0xFFFF9F0A], unlocked: totalW >= 10, progress: math.min(1, totalW / 10)),
      AwardItem(id: 'w50', title: '五十练大师', subtitle: '累计完成 50 次训练', symbol: '👑', gradientHex: [0xFFFFD60A, 0xFFFF9F0A], unlocked: totalW >= 50, progress: math.min(1, totalW / 50)),
      AwardItem(id: 'vol50k', title: '五十吨之力', subtitle: '累计举起 50,000 kg', symbol: '🏋️', gradientHex: [0xFF00D4FF, 0xFF0A84FF], unlocked: totalVol >= 50000, progress: math.min(1, totalVol / 50000)),
      AwardItem(id: 'vol200k', title: '二十万吨巨兽', subtitle: '累计举起 200,000 kg', symbol: '💎', gradientHex: [0xFFBF5AF2, 0xFF0A84FF], unlocked: totalVol >= 200000, progress: math.min(1, totalVol / 200000)),
      AwardItem(id: 'bench100', title: '卧推百公斤', subtitle: '卧推 1RM ≥ 100 kg', symbol: '💪', gradientHex: [0xFFFF375F, 0xFFBF5AF2], unlocked: bench >= 100, progress: math.min(1, bench / 100)),
      AwardItem(id: 'squat140', title: '深蹲 140 殿堂', subtitle: '深蹲 1RM ≥ 140 kg', symbol: '🦵', gradientHex: [0xFF30D158, 0xFF00D4FF], unlocked: squat >= 140, progress: math.min(1, squat / 140)),
      AwardItem(id: 'big3_400', title: '三大项 400+', subtitle: '三大项 1RM ≥ 400 kg', symbol: '🏆', gradientHex: [0xFFFFD60A, 0xFFFA114F], unlocked: big3 >= 400, progress: math.min(1, big3 / 400)),
    ];
  }

  RoutineTemplate get todayRoutine {
    if (routines.isEmpty) return FitnessCatalog.defaultRoutines().first;
    if (settings.scheduleMode == 'rotation') {
      return routines[settings.rotationIndex % routines.length];
    }
    final dow = DateTime.now().weekday; // 1=Mon .. 7=Sun
    return routines.firstWhere((r) => r.weekday == dow, orElse: () => routines.first);
  }

  // === 实时训练生命周期 ===
  int get activeElapsedSec {
    if (activeWorkout == null) return 0;
    if (activePaused || activeStartedAt == null) return activeAccumulatedSec;
    return activeAccumulatedSec + math.max(0, DateTime.now().difference(activeStartedAt!).inSeconds);
  }

  void startWorkoutFromRoutine(RoutineTemplate r) {
    final exList = r.exercises.map((item) {
      final def = getExercise(item.exerciseId);
      final prev = getLastWorkingSets(item.exerciseId);
      final sug = getOverloadSuggestion(
        item.exerciseId,
        mode: item.progressionMode,
        incrementKg: item.lpIncrement,
        repRange: item.repRange,
      );
      final sets = List.generate(item.targetSets, (idx) {
        final p = idx < prev.length ? prev[idx] : (prev.isNotEmpty ? prev.last : null);
        if (def?.type == ExerciseRecordType.cardio) {
          return WorkoutSet(id: 's_${DateTime.now().microsecondsSinceEpoch}_$idx', distanceKm: p?.distanceKm ?? 5.0, durationSec: p?.durationSec ?? 1800, rpe: 7.0);
        }
        if (def?.type == ExerciseRecordType.duration) {
          return WorkoutSet(id: 's_${DateTime.now().microsecondsSinceEpoch}_$idx', durationSec: p?.durationSec ?? 60, rpe: 8.0);
        }
        return WorkoutSet(
          id: 's_${DateTime.now().microsecondsSinceEpoch}_$idx',
          weightKg: sug?.targetWeightKg ?? p?.weightKg ?? (def?.type == ExerciseRecordType.bodyweightReps ? 0 : 40),
          reps: sug?.targetReps ?? p?.reps ?? 10,
          rpe: 8.0,
        );
      });
      return WorkoutExercise(
        exerciseId: item.exerciseId,
        restSec: item.restSec,
        supersetGroup: item.supersetGroup,
        notes: exerciseNotes[item.exerciseId] ?? '',
        progressionMode: item.progressionMode,
        lpIncrement: item.lpIncrement,
        repRange: item.repRange,
        sets: sets,
      );
    }).toList();

    activeWorkout = WorkoutSession(
      id: 'w_${DateTime.now().millisecondsSinceEpoch}',
      name: r.name,
      routineId: r.id,
      date: DateTime.now(),
      durationSec: 0,
      category: r.category,
      exercises: exList,
    );
    activeStartedAt = DateTime.now();
    activeAccumulatedSec = 0;
    activePaused = false;
    _commit();
  }

  void startFreestyleWorkout({String name = '自由力量训练', List<String> exerciseIds = const ['bench_press', 'squat']}) {
    final exList = exerciseIds.map((exId) {
      final def = getExercise(exId);
      final prev = getLastWorkingSets(exId);
      final p = prev.isNotEmpty ? prev.first : null;
      return WorkoutExercise(
        exerciseId: exId,
        restSec: def?.defaultRestSec ?? settings.defaultRestSec,
        notes: exerciseNotes[exId] ?? '',
        sets: List.generate(3, (i) => WorkoutSet(
          id: 'sf_${DateTime.now().microsecondsSinceEpoch}_$i',
          weightKg: p?.weightKg ?? (def?.type == ExerciseRecordType.bodyweightReps ? 0 : 40),
          reps: p?.reps ?? 10,
          durationSec: def?.type == ExerciseRecordType.duration ? 60 : (def?.type == ExerciseRecordType.cardio ? 1800 : 0),
          distanceKm: def?.type == ExerciseRecordType.cardio ? 5.0 : 0,
        )),
      );
    }).toList();

    activeWorkout = WorkoutSession(
      id: 'w_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      date: DateTime.now(),
      durationSec: 0,
      exercises: exList,
    );
    activeStartedAt = DateTime.now();
    activeAccumulatedSec = 0;
    activePaused = false;
    _commit();
  }

  void toggleActivePause() {
    if (activeWorkout == null) return;
    if (activePaused) {
      activePaused = false;
      activeStartedAt = DateTime.now();
    } else {
      activeAccumulatedSec = activeElapsedSec;
      activePaused = true;
    }
    notifyListeners();
  }

  void discardActiveWorkout() {
    activeWorkout = null;
    activeStartedAt = null;
    activeAccumulatedSec = 0;
    activePaused = false;
    _commit();
  }

  void notifyWorkoutMutated() => _commit();

  WorkoutSession? completeActiveWorkout({required int effortRating, String notes = ''}) {
    final aw = activeWorkout;
    if (aw == null) return null;
    final durSec = math.max(60, activeElapsedSec);
    final workSets = calcSessionWorkingSets(aw);
    final estKcal = ((durSec / 60.0) * (5.5 + effortRating * 0.35) + workSets * 4).round();

    final saved = WorkoutSession(
      id: aw.id,
      name: aw.name,
      routineId: aw.routineId,
      date: DateTime.now(),
      durationSec: durSec,
      activeKcal: estKcal,
      effortRating: effortRating.clamp(1, 10),
      notes: notes.isNotEmpty ? notes : aw.notes,
      category: aw.category,
      exercises: aw.exercises
          .map((ex) => WorkoutExercise(
                exerciseId: ex.exerciseId,
                restSec: ex.restSec,
                supersetGroup: ex.supersetGroup,
                notes: ex.notes,
                sets: ex.sets.where((s) => s.done).toList(),
              ))
          .where((ex) => ex.sets.isNotEmpty)
          .toList(),
    );

    if (saved.exercises.isEmpty) {
      // 若用户未单独勾选组，仍保留全部预设组作为完成记录避免空白
      saved.exercises = aw.exercises;
    }

    workouts.insert(0, saved);
    if (settings.scheduleMode == 'rotation' && aw.routineId != null && routines.isNotEmpty) {
      settings.rotationIndex = (settings.rotationIndex + 1) % routines.length;
    }
    activeWorkout = null;
    activeStartedAt = null;
    activeAccumulatedSec = 0;
    activePaused = false;
    _commit();
    return saved;
  }

  // === 日常饮水、体测、营养、计划与设置操作 ===
  void addWater(int deltaMl, {DateTime? date}) {
    final k = FitnessCatalog.dateKey(date ?? DateTime.now());
    final log = dailyLogs.putIfAbsent(k, () => DailyActivityLog(date: k));
    log.waterMl = math.max(0, log.waterMl + deltaMl);
    _commit();
  }

  void updateDailyHabit({int? steps, double? sleepHours, int? energyRating, DateTime? date}) {
    final k = FitnessCatalog.dateKey(date ?? DateTime.now());
    final log = dailyLogs.putIfAbsent(k, () => DailyActivityLog(date: k));
    if (steps != null) log.steps = steps;
    if (sleepHours != null) log.sleepHours = sleepHours;
    if (energyRating != null) log.energyRating = energyRating;
    _commit();
  }

  void logBodyWeight(double weightKg, {double? bodyFatPct, double? goalWeightKg, DateTime? date}) {
    final k = FitnessCatalog.dateKey(date ?? DateTime.now());
    if (goalWeightKg != null) settings.goalWeightKg = goalWeightKg;
    final idx = bodyWeights.indexWhere((e) => e.date == k);
    if (idx >= 0) {
      bodyWeights[idx].weightKg = weightKg;
      if (bodyFatPct != null) bodyWeights[idx].bodyFatPct = bodyFatPct;
    } else {
      bodyWeights.add(BodyWeightEntry(date: k, weightKg: weightKg, bodyFatPct: bodyFatPct));
    }
    bodyWeights.sort((a, b) => a.date.compareTo(b.date));
    _commit();
  }

  void logBodyMeasurements(Map<String, double> cmMap, {DateTime? date}) {
    final k = FitnessCatalog.dateKey(date ?? DateTime.now());
    final idx = bodyMeasurements.indexWhere((e) => e.date == k);
    if (idx >= 0) {
      bodyMeasurements[idx] = BodyMeasurementEntry(date: k, valuesCm: cmMap);
    } else {
      bodyMeasurements.add(BodyMeasurementEntry(date: k, valuesCm: cmMap));
    }
    bodyMeasurements.sort((a, b) => a.date.compareTo(b.date));
    _commit();
  }

  void addFoodLog(FoodCatalogItem item, {String meal = '午餐', DateTime? date}) {
    final k = FitnessCatalog.dateKey(date ?? DateTime.now());
    nutritionLogs.putIfAbsent(k, () => []);
    nutritionLogs[k]!.add(FoodLogEntry(
      id: 'fl_${DateTime.now().microsecondsSinceEpoch}',
      meal: meal,
      name: item.name,
      serving: item.serving,
      kcal: item.kcal,
      protein: item.protein,
      carbs: item.carbs,
      fat: item.fat,
    ));
    _commit();
  }

  void removeFoodLog(String dateKey, String id) {
    nutritionLogs[dateKey]?.removeWhere((e) => e.id == id);
    _commit();
  }

  ({int kcal, double protein, double carbs, double fat}) getNutritionSummary(DateTime date) {
    final list = nutritionLogs[FitnessCatalog.dateKey(date)] ?? const [];
    int kcal = 0;
    double p = 0, c = 0, f = 0;
    for (final x in list) {
      kcal += x.kcal;
      p += x.protein;
      c += x.carbs;
      f += x.fat;
    }
    return (kcal: kcal, protein: p, carbs: c, fat: f);
  }

  void deleteWorkout(String id) {
    workouts.removeWhere((w) => w.id == id);
    _commit();
  }

  void saveRoutine(RoutineTemplate routine) {
    final idx = routines.indexWhere((r) => r.id == routine.id);
    if (idx >= 0) {
      routines[idx] = routine;
    } else {
      routines.add(routine);
    }
    _commit();
  }

  void deleteRoutine(String id) {
    routines.removeWhere((r) => r.id == id);
    _commit();
  }

  void addCustomExercise(ExerciseDef ex) {
    customExercises.add(ex);
    _commit();
  }

  void updateSettings(void Function(AppSettings s) mutator) {
    mutator(settings);
    _commit();
  }

  // === 全量 JSON 备份与 Strong/Hevy CSV 导出 ===
  String exportJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'version': 1,
      'settings': settings.toJson(),
      'customExercises': customExercises.map((e) => e.toJson()).toList(),
      'exerciseNotes': exerciseNotes,
      'routines': routines.map((r) => r.toJson()).toList(),
      'workouts': workouts.map((w) => w.toJson()).toList(),
      'bodyWeights': bodyWeights.map((b) => b.toJson()).toList(),
      'bodyMeasurements': bodyMeasurements.map((m) => m.toJson()).toList(),
      'nutritionLogs': nutritionLogs.map((k, v) => MapEntry(k, v.map((x) => x.toJson()).toList())),
      'dailyLogs': dailyLogs.map((k, v) => MapEntry(k, v.toJson())),
    });
  }

  void importJson(String raw) {
    final parsed = jsonDecode(raw) as Map<String, dynamic>;
    _loadFromJsonMap(parsed);
    _commit();
  }

  void _loadFromJsonMap(Map<String, dynamic> j) {
    if (j['settings'] is Map<String, dynamic>) {
      settings = AppSettings.fromJson(j['settings'] as Map<String, dynamic>);
    }
    customExercises = ((j['customExercises'] as List?) ?? [])
        .map((e) => ExerciseDef.fromJson(e as Map<String, dynamic>))
        .toList();
    exerciseNotes = ((j['exerciseNotes'] as Map?) ?? {})
        .map((k, v) => MapEntry(k.toString(), v.toString()));
    final rList = ((j['routines'] as List?) ?? [])
        .map((e) => RoutineTemplate.fromJson(e as Map<String, dynamic>))
        .toList();
    routines = rList.isNotEmpty ? rList : FitnessCatalog.defaultRoutines();
    workouts = ((j['workouts'] as List?) ?? [])
        .map((e) => WorkoutSession.fromJson(e as Map<String, dynamic>))
        .toList();
    bodyWeights = ((j['bodyWeights'] as List?) ?? [])
        .map((e) => BodyWeightEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    bodyMeasurements = ((j['bodyMeasurements'] as List?) ?? [])
        .map((e) => BodyMeasurementEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    nutritionLogs = ((j['nutritionLogs'] as Map?) ?? {}).map(
      (k, v) => MapEntry(
        k.toString(),
        ((v as List?) ?? []).map((x) => FoodLogEntry.fromJson(x as Map<String, dynamic>)).toList(),
      ),
    );
    dailyLogs = ((j['dailyLogs'] as Map?) ?? {}).map(
      (k, v) => MapEntry(k.toString(), DailyActivityLog.fromJson(v as Map<String, dynamic>)),
    );
  }

  String exportCsv() {
    final buf = StringBuffer();
    buf.writeln('Date,Workout Name,Duration(min),Active Kcal,Effort(1-10),Exercise,Set Order,Type,Weight(kg),Reps,RPE');
    for (final w in workouts) {
      final d = w.date.toIso8601String().substring(0, 16).replaceFirst('T', ' ');
      final min = (w.durationSec / 60).round();
      for (final ex in w.exercises) {
        final name = getExercise(ex.exerciseId)?.name ?? ex.exerciseId;
        for (int i = 0; i < ex.sets.length; i++) {
          final s = ex.sets[i];
          if (!s.done) continue;
          buf.writeln('"$d","${w.name}",$min,${w.activeKcal},${w.effortRating},"$name",${i + 1},${s.setType},${s.weightKg},${s.reps},${s.rpe}');
        }
      }
    }
    return buf.toString();
  }
}
