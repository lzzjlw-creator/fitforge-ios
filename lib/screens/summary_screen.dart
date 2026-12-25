import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/fitness_models.dart';
import '../state/fitness_store.dart';
import '../theme/apple_theme.dart';
import '../widgets/activity_rings.dart';
import 'active_workout_screen.dart';
import 'body_nutrition_screen.dart';
import 'tools_sheets.dart';

/// Tab 1 — 苹果健身「摘要」首页
class SummaryScreen extends StatefulWidget {
  final FitnessStore store;
  final VoidCallback onJumpWorkouts;
  final VoidCallback onJumpTrends;

  const SummaryScreen({
    super.key,
    required this.store,
    required this.onJumpWorkouts,
    required this.onJumpTrends,
  });

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  int _selectedDayIdx = 6; // 默认今天（7日数组最后一项）

  String _formatChineseDate(DateTime dt) {
    const weeks = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return '${dt.month}月${dt.day}日 ${weeks[dt.weekday - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final weekRings = store.getRecent7DaysRings();
    final safeIdx = _selectedDayIdx.clamp(0, weekRings.length - 1);
    final ring = weekRings[safeIdx];
    final today = DateTime.now();
    final todayRoutine = store.todayRoutine;
    final recentWorkouts = store.workouts.take(3).toList();
    final nutr = store.getNutritionSummary(today);
    final sortedW = [...store.bodyWeights]..sort((a, b) => a.date.compareTo(b.date));
    final weightDelta = sortedW.length >= 2 ? sortedW.last.weightKg - sortedW.first.weightKg : 0.0;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(18, MediaQuery.of(context).padding.top + 10, 18, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // 顶部苹果大标题栏
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatChineseDate(today),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppleFitnessTheme.labelTertiary,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          '摘要',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: AppleFitnessTheme.labelPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 个人设置与数据备份圆形按钮
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      showSettingsSheet(context, store);
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppleFitnessTheme.cardElevated,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                      child: const Icon(CupertinoIcons.person_fill, size: 20, color: AppleFitnessTheme.acidLime),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 若有正在进行的训练，置顶柔和酸橙绿唤醒条
              if (store.activeWorkout != null) ...[
                AppleCard(
                  color: AppleFitnessTheme.acidLime.withValues(alpha: 0.16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute(builder: (_) => ActiveWorkoutScreen(store: store)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(color: AppleFitnessTheme.acidLime, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '训练进行中 · ${store.activeWorkout!.name}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppleFitnessTheme.acidLime),
                        ),
                      ),
                      const Text('继续 ›', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppleFitnessTheme.acidLime)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // 7 日小圆环周条（苹果 Fitness 经典顶部周进度）
              AppleCard(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(7, (i) {
                    final r = weekRings[i];
                    final dt = today.subtract(Duration(days: 6 - i));
                    const wLabels = ['一', '二', '三', '四', '五', '六', '日'];
                    final isSel = i == safeIdx;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedDayIdx = i);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                        decoration: BoxDecoration(
                          color: isSel ? AppleFitnessTheme.cardElevated : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Text(
                              i == 6 ? '今' : wLabels[dt.weekday - 1],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                color: isSel ? AppleFitnessTheme.labelPrimary : AppleFitnessTheme.labelTertiary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AppleActivityRings(
                              moveProgress: r.moveProgress,
                              exerciseProgress: r.exerciseProgress,
                              standProgress: r.standProgress,
                              size: 32,
                              strokeWidth: 3.4,
                              animate: false,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 14),

              // 核心健身记录三环大卡片
              AppleCard(
                padding: const EdgeInsets.all(20),
                onTap: () => _showGoalAdjustSheet(context, store),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          safeIdx == 6 ? '今日健身记录' : '${ring.dateKey.substring(5)} 健身记录',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                        const Text('调整目标 ›', style: TextStyle(fontSize: 13, color: AppleFitnessTheme.labelTertiary)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        AppleActivityRings(
                          moveProgress: ring.moveProgress,
                          exerciseProgress: ring.exerciseProgress,
                          standProgress: ring.standProgress,
                          size: 138,
                          strokeWidth: 14,
                        ),
                        const SizedBox(width: 22),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _RingMetricRow(
                                label: '活动',
                                current: '${ring.moveKcal}',
                                goal: '/${ring.moveGoal} 千卡',
                                color: AppleFitnessTheme.moveRedBright,
                              ),
                              const SizedBox(height: 12),
                              _RingMetricRow(
                                label: '锻炼',
                                current: '${ring.exerciseMin}',
                                goal: '/${ring.exerciseGoal} 分钟',
                                color: AppleFitnessTheme.exerciseGreen,
                              ),
                              const SizedBox(height: 12),
                              _RingMetricRow(
                                label: '活力补水',
                                current: '${ring.waterMl}',
                                goal: '/${ring.waterGoal} ml',
                                color: AppleFitnessTheme.standCyan,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 今日推荐体能训练大卡片
              AppleSectionHeader(
                title: '今日体能训练',
                actionLabel: '全部计划',
                onAction: widget.onJumpWorkouts,
              ),
              AppleCard(
                padding: const EdgeInsets.all(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppleFitnessTheme.cardDark,
                    AppleFitnessTheme.acidLime.withValues(alpha: 0.09),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppleFitnessTheme.acidLime.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(CupertinoIcons.flame_fill, color: AppleFitnessTheme.acidLime, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                todayRoutine.name,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${todayRoutine.exercises.length} 个动作 · 约 ${todayRoutine.estimatedMin} 分钟',
                                style: const TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: todayRoutine.exercises.take(4).map((e) {
                        final name = store.getExercise(e.exerciseId)?.name ?? e.exerciseId;
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$name · ${e.targetSets}组',
                            style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: CupertinoButton(
                        padding: EdgeInsets.zero,
                        color: AppleFitnessTheme.acidLime,
                        borderRadius: BorderRadius.circular(24),
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          store.startWorkoutFromRoutine(todayRoutine);
                          Navigator.of(context).push(
                            CupertinoPageRoute(builder: (_) => ActiveWorkoutScreen(store: store)),
                          );
                        },
                        child: const Text(
                          '▶  开始今日训练',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 体测与饮食呼吸感双卡片（苹果健康卡片风格）
              AppleSectionHeader(
                title: '身体与饮食',
                actionLabel: '管理详情',
                onAction: () => Navigator.of(context).push(
                  CupertinoPageRoute(builder: (_) => BodyNutritionScreen(store: store, initialTab: 0)),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: AppleCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute(builder: (_) => BodyNutritionScreen(store: store, initialTab: 0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('体重', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppleFitnessTheme.labelSecondary)),
                              Icon(
                                weightDelta <= 0 ? CupertinoIcons.arrow_down_right_circle_fill : CupertinoIcons.arrow_up_right_circle_fill,
                                size: 18,
                                color: AppleFitnessTheme.standCyan,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            store.fmtWeight(store.latestBodyWeightKg, unit: false),
                            style: AppleFitnessTheme.tabularNumber(size: 28, color: AppleFitnessTheme.labelPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${store.weightUnit} · 目标 ${store.fmtWeight(store.settings.goalWeightKg, unit: false)}',
                            style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '累计 ${weightDelta >= 0 ? '+' : ''}${store.displayWeight(weightDelta)} ${store.weightUnit}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppleFitnessTheme.standCyan),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppleCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute(builder: (_) => BodyNutritionScreen(store: store, initialTab: 1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('今日饮食', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppleFitnessTheme.labelSecondary)),
                              Icon(CupertinoIcons.flame, size: 17, color: AppleFitnessTheme.appleAmber),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${nutr.kcal}',
                            style: AppleFitnessTheme.tabularNumber(size: 28, color: AppleFitnessTheme.labelPrimary),
                          ),
                          Text(
                            '/ ${store.settings.kcalTarget} 千卡 · 蛋 ${nutr.protein.round()}g',
                            style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              store.addWater(250);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppleFitnessTheme.standCyan.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '+250ml 补水',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppleFitnessTheme.standCyan),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // 最近体能训练（苹果 Fitness 经典列表样式）
              AppleSectionHeader(
                title: '最近训练',
                actionLabel: '历史与趋势',
                onAction: widget.onJumpTrends,
              ),
              AppleCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: recentWorkouts.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: Text('暂无训练记录，点击上方开始首练', style: TextStyle(color: AppleFitnessTheme.labelTertiary))),
                      )
                    : Column(
                        children: List.generate(recentWorkouts.length, (idx) {
                          final w = recentWorkouts[idx];
                          final vol = store.calcSessionVolumeKg(w);
                          return Column(
                            children: [
                              if (idx > 0) Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
                              GestureDetector(
                                onTap: () => _showSessionDetailSheet(context, store, w),
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: AppleFitnessTheme.acidLime.withValues(alpha: 0.14),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          w.category == 'cardio' ? CupertinoIcons.hare_fill : CupertinoIcons.bolt_fill,
                                          color: AppleFitnessTheme.acidLime,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(w.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${w.activeKcal} 千卡 · ${vol > 0 ? store.fmtVolume(vol) : '${(w.durationSec / 60).round()} 分钟'}',
                                              style: AppleFitnessTheme.tabularNumber(size: 13, weight: FontWeight.w600, color: AppleFitnessTheme.acidLime),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '${w.date.month}/${w.date.day}',
                                            style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppleFitnessTheme.effortColor(w.effortRating).withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '费力 ${w.effortRating}',
                                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppleFitnessTheme.effortColor(w.effortRating)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  void _showGoalAdjustSheet(BuildContext context, FitnessStore store) {
    int moveG = store.settings.moveGoalKcal;
    int exG = store.settings.exerciseGoalMin;
    int waterG = store.settings.waterGoalMl;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppleFitnessTheme.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 34),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              const Text('调整每日三环目标', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              _GoalStepperRow(label: '活动消耗目标', value: '$moveG 千卡', color: AppleFitnessTheme.moveRedBright, onMinus: () => setS(() => moveG = (moveG - 50).clamp(200, 2000)), onPlus: () => setS(() => moveG = (moveG + 50).clamp(200, 2000))),
              const SizedBox(height: 12),
              _GoalStepperRow(label: '锻炼时长目标', value: '$exG 分钟', color: AppleFitnessTheme.exerciseGreen, onMinus: () => setS(() => exG = (exG - 5).clamp(15, 180)), onPlus: () => setS(() => exG = (exG + 5).clamp(15, 180))),
              const SizedBox(height: 12),
              _GoalStepperRow(label: '每日饮水目标', value: '$waterG ml', color: AppleFitnessTheme.standCyan, onMinus: () => setS(() => waterG = (waterG - 250).clamp(1000, 5000)), onPlus: () => setS(() => waterG = (waterG + 250).clamp(1000, 5000))),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  color: AppleFitnessTheme.acidLime,
                  borderRadius: BorderRadius.circular(24),
                  onPressed: () {
                    store.updateSettings((s) {
                      s.moveGoalKcal = moveG;
                      s.exerciseGoalMin = exG;
                      s.waterGoalMl = waterG;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('保存每日目标', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSessionDetailSheet(BuildContext context, FitnessStore store, WorkoutSession w) {
    final vol = store.calcSessionVolumeKg(w);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppleFitnessTheme.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
          children: [
            Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text(w.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${w.date.year}年${w.date.month}月${w.date.day}日 · 耗时 ${(w.durationSec / 60).round()} 分钟 · 费力程度 ${w.effortRating}/10', style: const TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _MiniStatPill('活动消耗', '${w.activeKcal} 千卡', AppleFitnessTheme.moveRedBright)),
                const SizedBox(width: 10),
                Expanded(child: _MiniStatPill('有效容量', store.fmtVolume(vol), AppleFitnessTheme.acidLime)),
              ],
            ),
            if (w.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(14)),
                child: Text(w.notes, style: const TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary)),
              ),
            ],
            const SizedBox(height: 16),
            ...w.exercises.map((ex) {
              final def = store.getExercise(ex.exerciseId);
              final doneSets = ex.sets.where((s) => s.done).toList();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(def?.name ?? ex.exerciseId, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: doneSets.map((s) {
                          final tag = s.setType == 'W' ? '热身 ' : (s.setType != 'N' ? '[${s.setType}] ' : '');
                          final label = def?.type == ExerciseRecordType.cardio
                              ? '${s.distanceKm}km'
                              : def?.type == ExerciseRecordType.duration
                                  ? '${s.durationSec}s'
                                  : '$tag${store.fmtWeight(s.weightKg, unit: false)}×${s.reps}';
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(8)),
                            child: Text(label, style: AppleFitnessTheme.tabularNumber(size: 12, weight: FontWeight.w600, color: s.setType == 'W' ? AppleFitnessTheme.appleAmber : Colors.white)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _RingMetricRow extends StatelessWidget {
  final String label;
  final String current;
  final String goal;
  final Color color;

  const _RingMetricRow({required this.label, required this.current, required this.goal, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppleFitnessTheme.labelSecondary)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(current, style: AppleFitnessTheme.tabularNumber(size: 22, color: color)),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                goal,
                overflow: TextOverflow.ellipsis,
                style: AppleFitnessTheme.tabularNumber(size: 12, weight: FontWeight.w600, color: color.withValues(alpha: 0.72)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GoalStepperRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _GoalStepperRow({required this.label, required this.value, required this.color, required this.onMinus, required this.onPlus});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
                Text(value, style: AppleFitnessTheme.tabularNumber(size: 19, color: color)),
              ],
            ),
          ),
          _CircleStepBtn(icon: CupertinoIcons.minus, onTap: onMinus),
          const SizedBox(width: 10),
          _CircleStepBtn(icon: CupertinoIcons.plus, onTap: onPlus),
        ],
      ),
    );
  }
}

class _CircleStepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleStepBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(color: Color(0xFF3A3A3C), shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}

class _MiniStatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStatPill(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary)),
          const SizedBox(height: 4),
          Text(value, style: AppleFitnessTheme.tabularNumber(size: 18, color: color)),
        ],
      ),
    );
  }
}
