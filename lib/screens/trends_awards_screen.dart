import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/fitness_catalog.dart';
import '../state/fitness_store.dart';
import '../theme/apple_theme.dart';
import '../widgets/apple_charts.dart';
import 'active_workout_screen.dart';

/// Tab 3 — 苹果健身「趋势与奖章」页（Trends 箭头 · 1RM/容量曲线 · 肌群恢复地图 · 金属奖章与 PR）
class TrendsAwardsScreen extends StatefulWidget {
  final FitnessStore store;

  const TrendsAwardsScreen({super.key, required this.store});

  @override
  State<TrendsAwardsScreen> createState() => _TrendsAwardsScreenState();
}

class _TrendsAwardsScreenState extends State<TrendsAwardsScreen> {
  int _segment = 0; // 0: 趋势与图表 | 1: 肌群恢复图 | 2: 奖章与PR
  String _selectedExId = 'bench_press';
  String _muscleMode = 'recovery'; // volume | recovery | untrained
  String _selectedMuscle = 'chest';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(18, MediaQuery.of(context).padding.top + 10, 18, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const Text(
                '趋势与奖章',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -0.8),
              ),
              const SizedBox(height: 14),

              // 苹果分段控件
              SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<int>(
                  groupValue: _segment,
                  backgroundColor: AppleFitnessTheme.cardDark,
                  thumbColor: AppleFitnessTheme.cardElevated,
                  children: const {
                    0: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('趋势与曲线', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                    1: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('肌群状态', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                    2: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('奖章与 PR', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                  },
                  onValueChanged: (v) {
                    HapticFeedback.selectionClick();
                    setState(() => _segment = v ?? 0);
                  },
                ),
              ),
              const SizedBox(height: 18),

              if (_segment == 0) ..._buildTrendsView(store),
              if (_segment == 1) ..._buildMuscleView(store),
              if (_segment == 2) ..._buildAwardsView(store),
            ]),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTrendsView(FitnessStore store) {
    final trends = store.getAppleTrends();
    final prs = store.getAllPRs();
    final exOptions = store.allExercises.where((e) => prs.containsKey(e.id)).toList();
    if (exOptions.isNotEmpty && !exOptions.any((e) => e.id == _selectedExId)) {
      _selectedExId = exOptions.first.id;
    }
    final hist = store.getExerciseHistory(_selectedExId);
    final curveVals = hist.map((h) => store.displayWeight(h.best1RM)).toList();
    final curveLabels = hist.map((h) => h.date.substring(5)).toList();

    // 计算近 8 周容量柱状图
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final barVals = <double>[];
    final barLabels = <String>[];
    for (int i = 7; i >= 0; i--) {
      final ws = weekStart.subtract(Duration(days: i * 7));
      final we = ws.add(const Duration(days: 7));
      int vol = 0;
      for (final w in store.workouts) {
        if (!w.date.isBefore(ws) && w.date.isBefore(we)) vol += store.calcSessionVolumeKg(w);
      }
      barVals.add(store.displayWeight(vol.toDouble()));
      barLabels.add('${ws.month}/${ws.day}');
    }

    return [
      // Apple Fitness 标志性趋势箭头卡片网格
      const AppleSectionHeader(title: '14 天变化趋势'),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.52,
        ),
        itemCount: trends.length,
        itemBuilder: (_, idx) {
          final t = trends[idx];
          final badgeColor = t.isPositive ? AppleFitnessTheme.exerciseGreen : AppleFitnessTheme.appleAmber;
          return AppleCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.18), shape: BoxShape.circle),
                      child: Icon(
                        t.isUp ? CupertinoIcons.arrow_up : CupertinoIcons.arrow_down,
                        size: 16,
                        color: badgeColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppleFitnessTheme.labelSecondary),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.valueText, style: AppleFitnessTheme.tabularNumber(size: 19)),
                    const SizedBox(height: 2),
                    Text(t.compareText, style: const TextStyle(fontSize: 11, color: AppleFitnessTheme.labelTertiary)),
                  ],
                ),
              ],
            ),
          );
        },
      ),

      const SizedBox(height: 20),

      // 单动作 1RM 进步曲线
      AppleCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('单动作 1RM 进步曲线', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                if (exOptions.isNotEmpty)
                  GestureDetector(
                    onTap: () => _pickAnalyticsExercise(exOptions),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            store.getExercise(_selectedExId)?.name ?? _selectedExId,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppleFitnessTheme.acidLime),
                          ),
                          const SizedBox(width: 4),
                          const Icon(CupertinoIcons.chevron_down, size: 12, color: AppleFitnessTheme.acidLime),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            AppleTrendLineChart(
              values: curveVals,
              labels: curveLabels,
              lineColor: AppleFitnessTheme.acidLime,
              unit: store.weightUnit,
            ),
          ],
        ),
      ),

      const SizedBox(height: 14),

      // 近 8 周容量胶囊柱状图
      AppleCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('近 8 周有效总容量', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('自动剔除热身组，绿色代表本周进度', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary)),
            const SizedBox(height: 14),
            AppleCapsuleBarChart(values: barVals, labels: barLabels),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildMuscleView(FitnessStore store) {
    final statuses = store.getMuscleStatuses(daysWindow: 7);
    final sel = statuses[_selectedMuscle] ?? statuses['chest']!;
    final statusBadge = switch (sel.status) {
      'fatigued' => ('疲劳恢复期', AppleFitnessTheme.moveRedBright),
      'recovering' => ('部分恢复', AppleFitnessTheme.appleAmber),
      'detrained' => ('久未刺激', AppleFitnessTheme.labelTertiary),
      _ => ('满血可练', AppleFitnessTheme.exerciseGreen),
    };

    final sortedMuscles = statuses.values.where((m) => m.info.id != 'cardio').toList()
      ..sort((a, b) => b.sets.compareTo(a.sets));

    return [
      AppleCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('肌群解剖地图', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                CupertinoSlidingSegmentedControl<String>(
                  groupValue: _muscleMode,
                  children: const {
                    'recovery': Text('恢复度', style: TextStyle(fontSize: 12)),
                    'volume': Text('容量', style: TextStyle(fontSize: 12)),
                    'untrained': Text('薄弱', style: TextStyle(fontSize: 12)),
                  },
                  onValueChanged: (v) {
                    HapticFeedback.selectionClick();
                    setState(() => _muscleMode = v ?? 'recovery');
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppleMuscleMap(
              statuses: statuses,
              mode: _muscleMode,
              selectedMuscle: _selectedMuscle,
              onSelect: (id) {
                HapticFeedback.selectionClick();
                setState(() => _selectedMuscle = id);
              },
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(sel.info.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: statusBadge.$2.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                              child: Text('${statusBadge.$1} · ${sel.recoveryPct}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusBadge.$2)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '近7天 ${sel.sets} 有效组（建议 ${sel.info.targetMin}–${sel.info.targetMax} 组）',
                          style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary),
                        ),
                      ],
                    ),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    color: AppleFitnessTheme.acidLime,
                    borderRadius: BorderRadius.circular(18),
                    minimumSize: Size.zero,
                    onPressed: () {
                      final eq = FitnessCatalog.gymProfileEquipment[store.settings.gymProfile]!;
                      final picks = store.allExercises.where((e) => e.muscle == sel.info.id && eq.contains(e.equipment)).take(4).map((e) => e.id).toList();
                      store.startFreestyleWorkout(name: '${sel.info.name}专项强化', exerciseIds: picks.isEmpty ? ['push_up'] : picks);
                      Navigator.of(context).push(CupertinoPageRoute(builder: (_) => ActiveWorkoutScreen(store: store)));
                    },
                    child: const Text('去练', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.black)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 16),

      // 周有效组数 MEV-MRV 平衡列表
      AppleCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('每周肌群有效组数 (MEV – MRV)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...sortedMuscles.take(8).map((m) {
              final pct = (m.sets / m.info.targetMax).clamp(0.0, 1.0);
              final col = m.sets == 0
                  ? AppleFitnessTheme.moveRedBright
                  : (m.sets < m.info.targetMin ? AppleFitnessTheme.appleAmber : AppleFitnessTheme.exerciseGreen);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(m.info.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        Text('${m.sets} / ${m.info.targetMin}-${m.info.targetMax} 组', style: AppleFitnessTheme.tabularNumber(size: 12, color: col)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 6,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation(col),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildAwardsView(FitnessStore store) {
    final awards = store.getAwards();
    final unlocked = awards.where((a) => a.unlocked).length;
    final prs = store.getAllPRs().values.where((p) => p.max1RM > 0).toList()
      ..sort((a, b) => b.max1RM.compareTo(a.max1RM));

    return [
      // 3D 金属光泽奖章墙
      AppleSectionHeader(title: '成就奖章 ($unlocked/${awards.length})'),
      AppleCard(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 10,
            childAspectRatio: 0.78,
          ),
          itemCount: awards.length,
          itemBuilder: (_, i) => AppleAwardMedal(award: awards[i]),
        ),
      ),

      const SizedBox(height: 20),

      // 个人纪录 PR 荣誉榜
      AppleSectionHeader(title: '个人纪录 (PR 榜)'),
      AppleCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          children: List.generate(prs.take(10).length, (i) {
            final p = prs[i];
            final name = store.getExercise(p.exerciseId)?.name ?? p.exerciseId;
            return Column(
              children: [
                if (i > 0) Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            Text('最高单组 ${store.fmtWeight(p.maxWeightKg)} × ${p.maxWeightReps}', style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('1RM ${store.fmtWeight(p.max1RM)}', style: AppleFitnessTheme.tabularNumber(size: 15, color: AppleFitnessTheme.appleAmber)),
                          if (p.max1RMDate != null)
                            Text(p.max1RMDate!, style: const TextStyle(fontSize: 11, color: AppleFitnessTheme.labelTertiary)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    ];
  }

  void _pickAnalyticsExercise(List<dynamic> exOptions) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('选择要分析的动作'),
        actions: exOptions
            .take(12)
            .map((e) => CupertinoActionSheetAction(
                  onPressed: () {
                    setState(() => _selectedExId = e.id as String);
                    Navigator.pop(ctx);
                  },
                  child: Text(e.name as String),
                ))
            .toList(),
        cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
      ),
    );
  }
}
