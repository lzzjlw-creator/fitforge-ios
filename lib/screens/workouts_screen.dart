import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/fitness_catalog.dart';
import '../models/fitness_models.dart';
import '../state/fitness_store.dart';
import '../theme/apple_theme.dart';
import 'active_workout_screen.dart';
import 'tools_sheets.dart';

/// Tab 2 — 苹果健身「体能训练」页（清爽大卡片启动 + 右上角工具抽屉 + 智能排期）
class WorkoutsScreen extends StatefulWidget {
  final FitnessStore store;

  const WorkoutsScreen({super.key, required this.store});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  String _filter = 'all'; // all | strength | bodyweight | cardio | by_muscle

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final routines = store.routines.where((r) {
      if (_filter == 'all' || _filter == 'by_muscle') return true;
      return r.category == _filter;
    }).toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(18, MediaQuery.of(context).padding.top + 10, 18, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // 顶部标题 + 右上角「工具箱」与「新建计划」极简入口
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Text(
                      '体能训练',
                      style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -0.8),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      showToolsHubSheet(context, store);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppleFitnessTheme.cardElevated,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        children: [
                          Icon(CupertinoIcons.wrench_fill, size: 15, color: AppleFitnessTheme.acidLime),
                          SizedBox(width: 5),
                          Text('工具箱', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppleFitnessTheme.labelPrimary)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _showCreateMenu(context, store);
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(color: AppleFitnessTheme.cardElevated, shape: BoxShape.circle),
                      child: const Icon(CupertinoIcons.plus, size: 20, color: AppleFitnessTheme.acidLime),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // 排期模式精简提示条（周历 / 智能轮换 一键切换）
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _FilterPill('全部', 'all'),
                          _FilterPill('力量增肌', 'strength'),
                          _FilterPill('居家塑形', 'bodyweight'),
                          _FilterPill('有氧恢复', 'cardio'),
                          _FilterPill('按部位练', 'by_muscle'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (store.activeWorkout != null) ...[
                AppleCard(
                  color: AppleFitnessTheme.acidLime.withValues(alpha: 0.16),
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute(builder: (_) => ActiveWorkoutScreen(store: store)),
                  ),
                  child: Row(
                    children: [
                      const Icon(CupertinoIcons.play_circle_fill, color: AppleFitnessTheme.acidLime, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('继续当前训练', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppleFitnessTheme.acidLime)),
                            Text(store.activeWorkout!.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      const Icon(CupertinoIcons.chevron_right, color: AppleFitnessTheme.acidLime, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // 「按部位即兴开练」视图
              if (_filter == 'by_muscle') ...[
                const AppleSectionHeader(title: '点选目标肌群 · 自动组课'),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.15,
                  children: ['chest', 'back', 'shoulders', 'quads', 'hamstrings', 'glutes', 'biceps', 'triceps', 'abs', 'cardio'].map((mId) {
                    final info = FitnessCatalog.muscleGroups[mId]!;
                    return AppleCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        final eq = FitnessCatalog.gymProfileEquipment[store.settings.gymProfile]!;
                        final picks = store.allExercises.where((e) => e.muscle == mId && eq.contains(e.equipment)).take(4).map((e) => e.id).toList();
                        store.startFreestyleWorkout(name: '${info.name}专项训练', exerciseIds: picks.isEmpty ? ['push_up', 'plank'] : picks);
                        Navigator.of(context).push(CupertinoPageRoute(builder: (_) => ActiveWorkoutScreen(store: store)));
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(info.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                Text(info.en, style: const TextStyle(fontSize: 11, color: AppleFitnessTheme.labelTertiary)),
                              ],
                            ),
                          ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(color: AppleFitnessTheme.acidLime, shape: BoxShape.circle),
                            child: const Icon(CupertinoIcons.play_fill, color: Colors.black, size: 15),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ] else ...[
                // 苹果 Fitness 风格大卡片计划列表
                ...routines.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _RoutineAppleCard(
                        routine: r,
                        store: store,
                        onStart: () {
                          HapticFeedback.mediumImpact();
                          store.startWorkoutFromRoutine(r);
                          Navigator.of(context).push(
                            CupertinoPageRoute(builder: (_) => ActiveWorkoutScreen(store: store)),
                          );
                        },
                        onDelete: () => store.deleteRoutine(r.id),
                      ),
                    )),
              ],

              const SizedBox(height: 6),

              // 快捷自由训练卡片
              AppleCard(
                padding: const EdgeInsets.all(16),
                onTap: () {
                  HapticFeedback.mediumImpact();
                  store.startFreestyleWorkout(name: '自由力量训练', exerciseIds: const ['bench_press', 'barbell_row', 'squat']);
                  Navigator.of(context).push(
                    CupertinoPageRoute(builder: (_) => ActiveWorkoutScreen(store: store)),
                  );
                },
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: AppleFitnessTheme.standCyan.withValues(alpha: 0.16), shape: BoxShape.circle),
                      child: const Icon(CupertinoIcons.bolt_fill, color: AppleFitnessTheme.standCyan, size: 20),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('开启空白自由训练', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          Text('不受课表限制，随时增删动作记录', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary)),
                        ],
                      ),
                    ),
                    const Icon(CupertinoIcons.chevron_right, color: AppleFitnessTheme.labelTertiary, size: 18),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _FilterPill(String label, String key) {
    final active = _filter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _filter = key);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppleFitnessTheme.acidLime : AppleFitnessTheme.cardDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: active ? Colors.black : AppleFitnessTheme.labelSecondary,
            ),
          ),
        ),
      ),
    );
  }

  void _showCreateMenu(BuildContext context, FitnessStore store) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('训练计划管理'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _showSmartPlanSheet(context, store);
            },
            child: const Text('✨ 智能生成个性化分化课表'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              store.updateSettings((s) {
                s.scheduleMode = s.scheduleMode == 'weekly' ? 'rotation' : 'weekly';
              });
            },
            child: Text('切换排期模式（当前：${store.settings.scheduleMode == 'weekly' ? '周历固定' : 'A→B→C 轮换'}）'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              showExerciseLibrarySheet(context, store);
            },
            child: const Text('📖 浏览动作百科 / 新建自定义动作'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('取消'),
        ),
      ),
    );
  }

  void _showSmartPlanSheet(BuildContext context, FitnessStore store) {
    String goal = 'hypertrophy';
    String gym = store.settings.gymProfile;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppleFitnessTheme.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 34),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              const Text('智能课表生成', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              const Text('训练目标', style: TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary)),
              const SizedBox(height: 8),
              CupertinoSlidingSegmentedControl<String>(
                groupValue: goal,
                children: const {'hypertrophy': Text('增肌塑形'), 'strength': Text('力量突破'), 'fatloss': Text('减脂代谢')},
                onValueChanged: (v) => setS(() => goal = v!),
              ),
              const SizedBox(height: 16),
              const Text('器械环境', style: TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary)),
              const SizedBox(height: 8),
              CupertinoSlidingSegmentedControl<String>(
                groupValue: gym,
                children: const {'commercial': Text('健身房'), 'home_dumbbell': Text('居家哑铃'), 'bodyweight_only': Text('纯自重')},
                onValueChanged: (v) => setS(() => gym = v!),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  color: AppleFitnessTheme.acidLime,
                  borderRadius: BorderRadius.circular(24),
                  onPressed: () {
                    final eq = FitnessCatalog.gymProfileEquipment[gym]!;
                    List<RoutineExerciseItem> pick(List<String> muscles) {
                      final out = <RoutineExerciseItem>[];
                      for (final m in muscles) {
                        final found = store.allExercises.where((e) => e.muscle == m && eq.contains(e.equipment) && !out.any((x) => x.exerciseId == e.id)).toList();
                        if (found.isNotEmpty) {
                          out.add(RoutineExerciseItem(
                            exerciseId: found.first.id,
                            targetSets: goal == 'strength' ? 4 : 3,
                            repRange: goal == 'strength' ? '4-6' : (goal == 'fatloss' ? '12-15' : '8-12'),
                            restSec: goal == 'strength' ? 150 : 90,
                            progressionMode: goal == 'strength' ? 'lp' : 'dp',
                          ));
                        }
                      }
                      return out;
                    }
                    store.saveRoutine(RoutineTemplate(
                      id: 'rt_gen_${DateTime.now().millisecondsSinceEpoch}',
                      name: '专属${goal == 'strength' ? '力量' : goal == 'fatloss' ? '燃脂' : '增肌'}分化日',
                      subtitle: '根据你的场地和目标自动定制',
                      program: '智能生成',
                      category: gym == 'commercial' ? 'strength' : 'bodyweight',
                      estimatedMin: 45,
                      exercises: pick(['chest', 'back', 'quads', 'shoulders', 'abs']),
                    ));
                    Navigator.pop(ctx);
                  },
                  child: const Text('生成并加入计划', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoutineAppleCard extends StatelessWidget {
  final RoutineTemplate routine;
  final FitnessStore store;
  final VoidCallback onStart;
  final VoidCallback onDelete;

  const _RoutineAppleCard({
    required this.routine,
    required this.store,
    required this.onStart,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final totalSets = routine.exercises.fold<int>(0, (s, e) => s + e.targetSets);
    final icon = routine.category == 'cardio'
        ? CupertinoIcons.hare_fill
        : routine.category == 'bodyweight'
            ? CupertinoIcons.person_fill
            : CupertinoIcons.flame_fill;

    return AppleCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppleFitnessTheme.acidLime.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: AppleFitnessTheme.acidLime, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(routine.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(
                  routine.subtitle.isNotEmpty ? routine.subtitle : '${routine.exercises.length} 个动作 · $totalSets 组',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '${routine.exercises.length} 动作 · $totalSets 组 · ${routine.estimatedMin} 分钟',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppleFitnessTheme.labelTertiary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onStart,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppleFitnessTheme.acidLime,
                shape: BoxShape.circle,
              ),
              child: const Icon(CupertinoIcons.play_fill, color: Colors.black, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
