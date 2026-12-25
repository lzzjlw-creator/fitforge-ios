import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/fitness_models.dart';
import '../services/calculators.dart';
import '../state/fitness_store.dart';
import '../theme/apple_theme.dart';
import '../widgets/activity_rings.dart';
import 'tools_sheets.dart';

/// 极简顺手的苹果风实时训练 HUD：
/// 彻底告别小格表格！聚焦当前组大号 +/- 步进器 + 一键酸橙绿完成 + 自动磨砂休息倒计时 + 苹果 1-10 费力程度评级
class ActiveWorkoutScreen extends StatefulWidget {
  final FitnessStore store;

  const ActiveWorkoutScreen({super.key, required this.store});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  Timer? _clockTimer;
  Timer? _restTimer;

  int _exIndex = 0;
  int _setIndex = 0;

  // 沉浸式组间休息倒计时
  bool _restActive = false;
  int _restTotal = 90;
  int _restRemaining = 90;
  String? _prToast;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _jumpToFirstOpenSet();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _restTimer?.cancel();
    super.dispose();
  }

  void _jumpToFirstOpenSet() {
    final aw = widget.store.activeWorkout;
    if (aw == null || aw.exercises.isEmpty) return;
    _exIndex = _exIndex.clamp(0, aw.exercises.length - 1);
    final sets = aw.exercises[_exIndex].sets;
    final openIdx = sets.indexWhere((s) => !s.done);
    _setIndex = openIdx >= 0 ? openIdx : math.max(0, sets.length - 1);
  }

  void _startRest(int seconds) {
    _restTimer?.cancel();
    setState(() {
      _restActive = true;
      _restTotal = seconds;
      _restRemaining = seconds;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_restRemaining <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        setState(() => _restActive = false);
      } else {
        setState(() => _restRemaining--);
      }
    });
  }

  void _stopRest() {
    _restTimer?.cancel();
    setState(() => _restActive = false);
  }

  String _fmtClock(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _completeFocusedSet() {
    final store = widget.store;
    final aw = store.activeWorkout;
    if (aw == null || aw.exercises.isEmpty) return;
    final ex = aw.exercises[_exIndex];
    final s = ex.sets[_setIndex];
    HapticFeedback.mediumImpact();

    s.done = !s.done;
    if (s.done) {
      final prs = store.detectSetPRs(ex.exerciseId, s);
      if (prs.isNotEmpty) {
        HapticFeedback.heavyImpact();
        setState(() => _prToast = '新纪录 · ${prs.join(' / ')}');
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _prToast = null);
        });
      }
      // 正式组启动组间休息（若与下一动作构成超级组且下一动作同组未完成则直接提示切换）
      final hasSupersetPartner = ex.supersetGroup != null &&
          _exIndex + 1 < aw.exercises.length &&
          aw.exercises[_exIndex + 1].supersetGroup == ex.supersetGroup;
      if (s.setType != 'W' && !hasSupersetPartner) {
        _startRest(ex.restSec);
      }
      // 自动顺滑推进到下一组或下一个未完成动作
      final nextOpen = ex.sets.indexWhere((x) => !x.done);
      if (nextOpen >= 0) {
        _setIndex = nextOpen;
      } else if (_exIndex + 1 < aw.exercises.length) {
        _exIndex++;
        _jumpToFirstOpenSet();
      }
    }
    store.notifyWorkoutMutated();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final aw = store.activeWorkout;
    if (aw == null) {
      return Scaffold(
        backgroundColor: AppleFitnessTheme.bgBlack,
        body: Center(
          child: CupertinoButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('返回', style: TextStyle(color: AppleFitnessTheme.acidLime)),
          ),
        ),
      );
    }

    if (aw.exercises.isEmpty) {
      aw.exercises.add(WorkoutExercise(
        exerciseId: 'bench_press',
        sets: [WorkoutSet(id: 'init_1', weightKg: 60, reps: 8)],
      ));
    }
    _exIndex = _exIndex.clamp(0, aw.exercises.length - 1);
    final curEx = aw.exercises[_exIndex];
    if (curEx.sets.isEmpty) {
      curEx.sets.add(WorkoutSet(id: 'init_s_${DateTime.now().microsecondsSinceEpoch}', weightKg: 40, reps: 10));
    }
    _setIndex = _setIndex.clamp(0, curEx.sets.length - 1);

    final curSet = curEx.sets[_setIndex];
    final def = store.getExercise(curEx.exerciseId);
    final prevSets = store.getLastWorkingSets(curEx.exerciseId);

    // 计算当前正式组序号（热身组 W 不偏移上次参照）
    int workingOrder = 0;
    for (int i = 0; i <= _setIndex; i++) {
      if (curEx.sets[i].setType != 'W') workingOrder++;
    }
    final prevRef = (curSet.setType != 'W' && workingOrder > 0 && workingOrder <= prevSets.length)
        ? prevSets[workingOrder - 1]
        : null;

    final overload = store.getOverloadSuggestion(
      curEx.exerciseId,
      mode: curEx.progressionMode,
      incrementKg: curEx.lpIncrement,
      repRange: curEx.repRange,
    );

    final liveVol = store.calcSessionVolumeKg(aw);
    final totalSets = aw.exercises.fold<int>(0, (s, e) => s + e.sets.length);
    final doneSets = aw.exercises.fold<int>(0, (s, e) => s + e.sets.where((x) => x.done).length);
    final stepKg = store.weightUnit == 'lb' ? 2.26796 : 2.5;

    return Scaffold(
      backgroundColor: AppleFitnessTheme.bgBlack,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // 1. 极简苹果顶栏：收起 · 大计时 · 容量 · 完成
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(color: AppleFitnessTheme.cardElevated, shape: BoxShape.circle),
                          child: const Icon(CupertinoIcons.chevron_down, size: 18, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _fmtClock(store.activeElapsedSec),
                              style: AppleFitnessTheme.tabularNumber(size: 22, color: AppleFitnessTheme.acidLime),
                            ),
                            Text(
                              '容量 ${store.fmtVolume(liveVol)} · 已完成 $doneSets/$totalSets 组',
                              style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary),
                            ),
                          ],
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        color: AppleFitnessTheme.acidLime,
                        borderRadius: BorderRadius.circular(20),
                        minimumSize: Size.zero,
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (_) => EffortRatingScreen(store: store),
                            ),
                          );
                        },
                        child: const Text('结束训练', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black)),
                      ),
                    ],
                  ),
                ),

                // 2. 顶部动作切换胶囊条
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: aw.exercises.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      if (idx == aw.exercises.length) {
                        return GestureDetector(
                          onTap: () => _pickExercise(swap: false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppleFitnessTheme.cardDark,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppleFitnessTheme.hairline),
                            ),
                            child: const Center(child: Text('+ 加动作', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppleFitnessTheme.acidLime))),
                          ),
                        );
                      }
                      final ex = aw.exercises[idx];
                      final exDef = store.getExercise(ex.exerciseId);
                      final allDone = ex.sets.isNotEmpty && ex.sets.every((s) => s.done);
                      final isSel = idx == _exIndex;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _exIndex = idx;
                            _jumpToFirstOpenSet();
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: isSel ? Colors.white : AppleFitnessTheme.cardDark,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              if (allDone) ...[
                                Icon(CupertinoIcons.checkmark_circle_fill, size: 15, color: isSel ? Colors.black : AppleFitnessTheme.exerciseGreen),
                                const SizedBox(width: 5),
                              ],
                              if (ex.supersetGroup != null) ...[
                                Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppleFitnessTheme.standCyan, shape: BoxShape.circle)),
                                const SizedBox(width: 5),
                              ],
                              Text(
                                exDef?.name ?? ex.exerciseId,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? Colors.black : AppleFitnessTheme.labelSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // PR 破纪录庆祝提示条
                if (_prToast != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppleFitnessTheme.appleAmber.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.rosette, size: 17, color: AppleFitnessTheme.appleAmber),
                          const SizedBox(width: 6),
                          Text(_prToast!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppleFitnessTheme.appleAmber)),
                        ],
                      ),
                    ),
                  ),

                // 3. 主滚动区：聚焦当前组大步进卡片 + 本动作全部组清单
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16, 0, 16, _restActive ? 116 : 28),
                    children: [
                      AppleCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 动作名 + 更多菜单（热身/配片/替换/要领/超级组）
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        def?.name ?? curEx.exerciseId,
                                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        curSet.setType == 'W'
                                            ? '热身组（不计入 1RM 与疲劳）'
                                            : prevRef != null
                                                ? '上次参照：${store.fmtWeight(prevRef.weightKg)} × ${prevRef.reps} 次'
                                                : '第 $workingOrder 正式组 · 休 ${curEx.restSec}秒',
                                        style: const TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _showExerciseMoreMenu(context, curEx, def),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(color: AppleFitnessTheme.cardElevated, shape: BoxShape.circle),
                                    child: const Icon(CupertinoIcons.ellipsis, size: 18, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),

                            // 渐进超负荷提示胶囊
                            if (overload != null && curSet.setType != 'W') ...[
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  for (final s in curEx.sets) {
                                    if (!s.done && s.setType != 'W') {
                                      s.weightKg = overload.targetWeightKg;
                                      s.reps = overload.targetReps;
                                    }
                                  }
                                  store.notifyWorkoutMutated();
                                  setState(() {});
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: (overload.kind == 'deload' ? AppleFitnessTheme.appleAmber : AppleFitnessTheme.acidLime).withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        CupertinoIcons.arrow_up_right_circle_fill,
                                        size: 16,
                                        color: overload.kind == 'deload' ? AppleFitnessTheme.appleAmber : AppleFitnessTheme.acidLime,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          overload.message,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: overload.kind == 'deload' ? AppleFitnessTheme.appleAmber : AppleFitnessTheme.acidLime,
                                          ),
                                        ),
                                      ),
                                      const Text('一键应用', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white70)),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 20),

                            // 大号触感步进控制区（力量 / 计时 / 有氧 自动适配）
                            if (def?.type == ExerciseRecordType.duration) ...[
                              _BigStepperControl(
                                label: '持续时长 (秒)',
                                valueText: '${curSet.durationSec}',
                                unit: '秒',
                                onMinus: () => setState(() {
                                  curSet.durationSec = math.max(5, curSet.durationSec - 10);
                                  store.notifyWorkoutMutated();
                                }),
                                onPlus: () => setState(() {
                                  curSet.durationSec += 10;
                                  store.notifyWorkoutMutated();
                                }),
                              ),
                            ] else if (def?.type == ExerciseRecordType.cardio) ...[
                              _BigStepperControl(
                                label: '距离 (公里)',
                                valueText: curSet.distanceKm.toStringAsFixed(1),
                                unit: 'km',
                                onMinus: () => setState(() {
                                  curSet.distanceKm = math.max(0.5, ((curSet.distanceKm - 0.5) * 10).round() / 10.0);
                                  store.notifyWorkoutMutated();
                                }),
                                onPlus: () => setState(() {
                                  curSet.distanceKm = ((curSet.distanceKm + 0.5) * 10).round() / 10.0;
                                  store.notifyWorkoutMutated();
                                }),
                              ),
                              const SizedBox(height: 12),
                              _BigStepperControl(
                                label: '时长 (分钟)',
                                valueText: '${(curSet.durationSec / 60).round()}',
                                unit: '分',
                                onMinus: () => setState(() {
                                  curSet.durationSec = math.max(60, curSet.durationSec - 300);
                                  store.notifyWorkoutMutated();
                                }),
                                onPlus: () => setState(() {
                                  curSet.durationSec += 300;
                                  store.notifyWorkoutMutated();
                                }),
                              ),
                            ] else ...[
                              _BigStepperControl(
                                label: def?.type == ExerciseRecordType.bodyweightReps ? '附加负重 (${store.weightUnit})' : '负重 (${store.weightUnit})',
                                valueText: store.fmtWeight(curSet.weightKg, unit: false),
                                unit: store.weightUnit,
                                onMinus: () => setState(() {
                                  curSet.weightKg = math.max(0, ((curSet.weightKg - stepKg) * 10).round() / 10.0);
                                  store.notifyWorkoutMutated();
                                }),
                                onPlus: () => setState(() {
                                  curSet.weightKg = ((curSet.weightKg + stepKg) * 10).round() / 10.0;
                                  store.notifyWorkoutMutated();
                                }),
                              ),
                              const SizedBox(height: 12),
                              _BigStepperControl(
                                label: '目标次数',
                                valueText: '${curSet.reps}',
                                unit: '次',
                                onMinus: () => setState(() {
                                  curSet.reps = math.max(1, curSet.reps - 1);
                                  store.notifyWorkoutMutated();
                                }),
                                onPlus: () => setState(() {
                                  curSet.reps++;
                                  store.notifyWorkoutMutated();
                                }),
                              ),
                            ],

                            const SizedBox(height: 16),

                            // 组别类型 + RPE 极简胶囊单行
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  children: [('N', '正式'), ('W', '热身'), ('D', '递减'), ('F', '力竭')].map((item) {
                                    final active = curSet.setType == item.$1;
                                    return GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(() {
                                          curSet.setType = item.$1;
                                          store.notifyWorkoutMutated();
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: active ? Colors.white : AppleFitnessTheme.cardElevated,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          item.$2,
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: active ? Colors.black : AppleFitnessTheme.labelSecondary),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    const rpes = [7.0, 8.0, 8.5, 9.0, 9.5, 10.0];
                                    final next = rpes[(rpes.indexOf(curSet.rpe) + 1) % rpes.length];
                                    setState(() {
                                      curSet.rpe = next;
                                      store.notifyWorkoutMutated();
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppleFitnessTheme.standCyan.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'RPE ${curSet.rpe.toStringAsFixed(curSet.rpe == curSet.rpe.roundToDouble() ? 0 : 1)}',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppleFitnessTheme.standCyan),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // 标志性大号酸橙绿「完成本组」胶囊按钮
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: CupertinoButton(
                                padding: EdgeInsets.zero,
                                color: curSet.done ? AppleFitnessTheme.cardElevated : AppleFitnessTheme.acidLime,
                                borderRadius: BorderRadius.circular(27),
                                onPressed: _completeFocusedSet,
                                child: Text(
                                  curSet.done
                                      ? '✓ 已完成（点击取消）'
                                      : (curSet.setType == 'W' ? '✓  完成热身组' : '✓  完成第 $workingOrder 组'),
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: curSet.done ? AppleFitnessTheme.exerciseGreen : Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 本动作全部组别概览条（点选即可切换任意组）
                      AppleCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('本动作全部组 (${curEx.sets.where((s) => s.done).length}/${curEx.sets.length})', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                                GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    final last = curEx.sets.last;
                                    curEx.sets.add(last.copyWith(
                                      id: 's_${DateTime.now().microsecondsSinceEpoch}',
                                      setType: 'N',
                                      done: false,
                                    ));
                                    _setIndex = curEx.sets.length - 1;
                                    store.notifyWorkoutMutated();
                                    setState(() {});
                                  },
                                  child: const Text('+ 加一组', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppleFitnessTheme.acidLime)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...(() {
                              int wOrder = 0;
                              return List.generate(curEx.sets.length, (i) {
                                final s = curEx.sets[i];
                                final isFocus = i == _setIndex;
                                final badge = s.setType == 'W' ? 'W' : (s.setType == 'N' ? '${++wOrder}' : '${++wOrder}${s.setType}');
                                final desc = def?.type == ExerciseRecordType.duration
                                    ? '${s.durationSec} 秒'
                                    : def?.type == ExerciseRecordType.cardio
                                        ? '${s.distanceKm} km · ${(s.durationSec / 60).round()} 分'
                                        : '${store.fmtWeight(s.weightKg)} × ${s.reps} 次';
                                return GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _setIndex = i);
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isFocus ? Colors.white.withValues(alpha: 0.11) : AppleFitnessTheme.cardElevated.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(13),
                                      border: isFocus ? Border.all(color: AppleFitnessTheme.acidLime, width: 1.2) : null,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 24,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: s.setType == 'W' ? AppleFitnessTheme.appleAmber.withValues(alpha: 0.2) : Colors.black38,
                                            borderRadius: BorderRadius.circular(7),
                                          ),
                                          child: Text(
                                            badge,
                                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: s.setType == 'W' ? AppleFitnessTheme.appleAmber : Colors.white),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(child: Text(desc, style: AppleFitnessTheme.tabularNumber(size: 15, weight: FontWeight.w600))),
                                        Icon(
                                          s.done ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
                                          size: 20,
                                          color: s.done ? AppleFitnessTheme.exerciseGreen : AppleFitnessTheme.labelTertiary,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              });
                            })(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // 4. 底部自动弹出磨砂休息倒计时条
            if (_restActive)
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xEE1C1C1E),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppleFitnessTheme.acidLime.withValues(alpha: 0.4)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 20)],
                  ),
                  child: Row(
                    children: [
                      SingleGlowRing(
                        progress: _restRemaining / math.max(1, _restTotal),
                        color: AppleFitnessTheme.acidLime,
                        size: 48,
                        strokeWidth: 4.5,
                        child: Text(_fmtClock(_restRemaining), style: AppleFitnessTheme.tabularNumber(size: 12, color: Colors.white)),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('组间休息恢复中', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            Text('保持深呼吸，准备下一组', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
                          ],
                        ),
                      ),
                      _SmallPillBtn('-15s', () => setState(() => _restRemaining = math.max(5, _restRemaining - 15))),
                      const SizedBox(width: 6),
                      _SmallPillBtn('+15s', () => setState(() {
                        _restRemaining += 15;
                        _restTotal = math.max(_restTotal, _restRemaining);
                      })),
                      const SizedBox(width: 6),
                      _SmallPillBtn('跳过', _stopRest, accent: true),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showExerciseMoreMenu(BuildContext context, WorkoutExercise ex, ExerciseDef? def) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(def?.name ?? ex.exerciseId),
        message: def != null && def.tips.isNotEmpty ? Text(def.tips) : null,
        actions: [
          if (def?.equipment == 'barbell')
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                final w = ex.sets.firstWhere((s) => s.setType != 'W', orElse: () => ex.sets.first).weightKg;
                showPlateCalculatorSheet(context, widget.store, initialKg: w > 0 ? w : 100);
              },
              child: const Text('🏋️ 查看杠铃配片方案'),
            ),
          if (def?.type == ExerciseRecordType.weightReps)
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                final workW = ex.sets.firstWhere((s) => s.setType != 'W', orElse: () => ex.sets.first).weightKg;
                final warmups = FitnessCalculators.generateWarmupSets(workW > 20 ? workW : 60);
                final newW = warmups
                    .map((w) => WorkoutSet(
                          id: 'w_${DateTime.now().microsecondsSinceEpoch}_${w['reps']}',
                          weightKg: (w['weightKg'] as num).toDouble(),
                          reps: w['reps'] as int,
                          setType: 'W',
                          rpe: 5.0,
                        ))
                    .toList();
                ex.sets = [...newW, ...ex.sets.where((s) => s.setType != 'W')];
                _setIndex = 0;
                widget.store.notifyWorkoutMutated();
                setState(() {});
              },
              child: const Text('🔥 一键插入科学阶梯热身组'),
            ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _pickExercise(swap: true);
            },
            child: const Text('⇄ 替换动作（自动匹配历史重量）'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              final aw = widget.store.activeWorkout!;
              if (ex.supersetGroup != null) {
                ex.supersetGroup = null;
              } else {
                ex.supersetGroup = 'S${_exIndex + 1}';
                if (_exIndex + 1 < aw.exercises.length) {
                  aw.exercises[_exIndex + 1].supersetGroup = ex.supersetGroup;
                }
              }
              widget.store.notifyWorkoutMutated();
              setState(() {});
            },
            child: Text(ex.supersetGroup != null ? '解绑超级组' : '🔗 与下一动作绑定为超级组'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(ctx);
              widget.store.discardActiveWorkout();
              Navigator.pop(context);
            },
            child: const Text('放弃本次训练'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('取消'),
        ),
      ),
    );
  }

  void _pickExercise({required bool swap}) {
    showExercisePickerSheet(context, widget.store, onSelect: (def) {
      final store = widget.store;
      final aw = store.activeWorkout;
      if (aw == null) return;
      final prev = store.getLastWorkingSets(def.id);
      if (swap) {
        final cur = aw.exercises[_exIndex];
        cur.exerciseId = def.id;
        cur.restSec = def.defaultRestSec;
        for (int i = 0; i < cur.sets.length; i++) {
          if (!cur.sets[i].done) {
            final p = i < prev.length ? prev[i] : (prev.isNotEmpty ? prev.first : null);
            cur.sets[i].weightKg = p?.weightKg ?? (def.type == ExerciseRecordType.bodyweightReps ? 0 : 40);
            cur.sets[i].reps = p?.reps ?? 10;
          }
        }
      } else {
        final p = prev.isNotEmpty ? prev.first : null;
        aw.exercises.add(WorkoutExercise(
          exerciseId: def.id,
          restSec: def.defaultRestSec,
          sets: List.generate(3, (i) => WorkoutSet(
            id: 'add_${DateTime.now().microsecondsSinceEpoch}_$i',
            weightKg: p?.weightKg ?? (def.type == ExerciseRecordType.bodyweightReps ? 0 : 40),
            reps: p?.reps ?? 10,
            durationSec: def.type == ExerciseRecordType.duration ? 60 : 0,
            distanceKm: def.type == ExerciseRecordType.cardio ? 5.0 : 0,
          )),
        ));
        _exIndex = aw.exercises.length - 1;
        _setIndex = 0;
      }
      store.notifyWorkoutMutated();
      setState(() {});
    });
  }
}

class _BigStepperControl extends StatelessWidget {
  final String label;
  final String valueText;
  final String unit;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _BigStepperControl({
    required this.label,
    required this.valueText,
    required this.unit,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppleFitnessTheme.cardElevated,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onMinus();
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: Color(0xFF3A3A3C), shape: BoxShape.circle),
              child: const Icon(CupertinoIcons.minus, size: 22, color: Colors.white),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(valueText, style: AppleFitnessTheme.tabularNumber(size: 34, weight: FontWeight.w800)),
                    const SizedBox(width: 4),
                    Text(unit, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppleFitnessTheme.labelSecondary)),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onPlus();
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: Color(0xFF3A3A3C), shape: BoxShape.circle),
              child: const Icon(CupertinoIcons.plus, size: 22, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallPillBtn extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool accent;

  const _SmallPillBtn(this.text, this.onTap, {this.accent = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: accent ? AppleFitnessTheme.acidLime : const Color(0xFF3A3A3C),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: accent ? Colors.black : Colors.white)),
      ),
    );
  }
}

/// 复刻 iOS 18 / watchOS 11 Apple Fitness「费力程度 1–10 滑动评级页」+ 总结页
class EffortRatingScreen extends StatefulWidget {
  final FitnessStore store;

  const EffortRatingScreen({super.key, required this.store});

  @override
  State<EffortRatingScreen> createState() => _EffortRatingScreenState();
}

class _EffortRatingScreenState extends State<EffortRatingScreen> {
  int _effort = 7;
  WorkoutSession? _saved;

  @override
  Widget build(BuildContext context) {
    final bgAccent = AppleFitnessTheme.effortColor(_effort);

    if (_saved != null) {
      final w = _saved!;
      final ring = widget.store.getRingSnapshot(DateTime.now());
      final vol = widget.store.calcSessionVolumeKg(w);
      return Scaffold(
        backgroundColor: AppleFitnessTheme.bgBlack,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                AppleActivityRings(
                  moveProgress: ring.moveProgress,
                  exerciseProgress: ring.exerciseProgress,
                  standProgress: ring.standProgress,
                  size: 168,
                  strokeWidth: 17,
                ),
                const SizedBox(height: 24),
                const Text('体能训练已完成', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
                const SizedBox(height: 6),
                Text(w.name, style: const TextStyle(fontSize: 16, color: AppleFitnessTheme.labelSecondary)),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(child: _SummaryBox('总时长', '${(w.durationSec / 60).round()} 分', AppleFitnessTheme.exerciseGreen)),
                    const SizedBox(width: 10),
                    Expanded(child: _SummaryBox('活动消耗', '${w.activeKcal} 千卡', AppleFitnessTheme.moveRedBright)),
                    const SizedBox(width: 10),
                    Expanded(child: _SummaryBox('总容量', widget.store.fmtVolume(vol), AppleFitnessTheme.acidLime)),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: bgAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '费力程度：$_effort / 10 · ${AppleFitnessTheme.effortTitle(_effort)}',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: bgAccent),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    color: AppleFitnessTheme.acidLime,
                    borderRadius: BorderRadius.circular(27),
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Text('完成并返回摘要', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.black)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      color: AppleFitnessTheme.bgBlack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.55, 1.0],
            colors: [
              Color.alphaBlend(bgAccent.withValues(alpha: 0.42), AppleFitnessTheme.bgBlack),
              Color.alphaBlend(bgAccent.withValues(alpha: 0.16), AppleFitnessTheme.bgBlack),
              AppleFitnessTheme.bgBlack,
            ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(CupertinoIcons.chevron_back, size: 18, color: Colors.white70),
                          SizedBox(width: 2),
                          Text('返回训练', style: TextStyle(fontSize: 15, color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Text('评定本次费力程度', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('用于评估训练负荷与肌群恢复节奏', style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.68))),
                  const SizedBox(height: 36),
                  Text(
                    '$_effort',
                    style: AppleFitnessTheme.tabularNumber(size: 80, weight: FontWeight.w900, color: bgAccent),
                  ),
                  Text(
                    AppleFitnessTheme.effortTitle(_effort),
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: bgAccent),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppleFitnessTheme.effortDesc(_effort),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: AppleFitnessTheme.labelSecondary),
                  ),
                  const SizedBox(height: 32),

                  // 10 格苹果能量条可视化
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(10, (i) {
                      final lvl = i + 1;
                      final active = lvl <= _effort;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _effort = lvl);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 24,
                          height: 22.0 + lvl * 5.2,
                          decoration: BoxDecoration(
                            color: active ? AppleFitnessTheme.effortColor(lvl) : Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: bgAccent,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: Colors.white,
                      overlayColor: bgAccent.withValues(alpha: 0.2),
                    ),
                    child: Slider(
                      min: 1,
                      max: 10,
                      divisions: 9,
                      value: _effort.toDouble(),
                      onChanged: (v) {
                        final next = v.round();
                        if (next != _effort) {
                          HapticFeedback.selectionClick();
                          setState(() => _effort = next);
                        }
                      },
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(27),
                      onPressed: () {
                        HapticFeedback.heavyImpact();
                        final session = widget.store.completeActiveWorkout(effortRating: _effort);
                        setState(() => _saved = session);
                      },
                      child: const Text('确认并保存训练', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.black)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _SummaryBox(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(color: AppleFitnessTheme.cardDark, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary)),
          const SizedBox(height: 6),
          Text(val, style: AppleFitnessTheme.tabularNumber(size: 16, color: color)),
        ],
      ),
    );
  }
}
