import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/fitness_catalog.dart';
import '../models/fitness_models.dart';
import '../services/calculators.dart';
import '../state/fitness_store.dart';
import '../theme/apple_theme.dart';
import '../widgets/activity_rings.dart';
import '../widgets/apple_charts.dart';

/// 快捷工具箱中心抽屉（收纳杠铃配片、1RM/热身、TDEE、HIIT 计时、动作百科，不干扰日常主界面）
void showToolsHubSheet(BuildContext context, FitnessStore store) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppleFitnessTheme.cardDark,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          const Text('健身工具箱', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('专业辅助工具随取随用，用完即收', style: TextStyle(fontSize: 13, color: AppleFitnessTheme.labelTertiary)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: [
              _ToolTile('IPF 杠铃配片', '彩色装片示意图', CupertinoIcons.slider_horizontal_3, AppleFitnessTheme.acidLime, () {
                Navigator.pop(ctx);
                showPlateCalculatorSheet(context, store);
              }),
              _ToolTile('1RM & 热身', '四公式 + 阶梯热身', CupertinoIcons.bolt_fill, AppleFitnessTheme.appleAmber, () {
                Navigator.pop(ctx);
                showOneRmSheet(context, store);
              }),
              _ToolTile('HIIT 间歇计时', 'Tabata / EMOM', CupertinoIcons.timer_fill, AppleFitnessTheme.moveRedBright, () {
                Navigator.pop(ctx);
                showHiitTimerSheet(context);
              }),
              _ToolTile('TDEE 营养规划', '一键同步饮食目标', CupertinoIcons.flame_fill, AppleFitnessTheme.standCyan, () {
                Navigator.pop(ctx);
                showTdeeSheet(context, store);
              }),
              _ToolTile('动作百科库', '${store.allExercises.length} 动作要领', CupertinoIcons.book_fill, AppleFitnessTheme.applePurple, () {
                Navigator.pop(ctx);
                showExerciseLibrarySheet(context, store);
              }),
              _ToolTile('设置与备份', '单位 / JSON / CSV', CupertinoIcons.gear_alt_fill, AppleFitnessTheme.labelSecondary, () {
                Navigator.pop(ctx);
                showSettingsSheet(context, store);
              }),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _ToolTile(String title, String sub, IconData icon, Color color, VoidCallback onTap) {
  return GestureDetector(
    onTap: () {
      HapticFeedback.lightImpact();
      onTap();
    },
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppleFitnessTheme.labelTertiary)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// 1. IPF 标准配色杠铃配片计算器抽屉
void showPlateCalculatorSheet(BuildContext context, FitnessStore store, {double initialKg = 100}) {
  final unit = store.weightUnit;
  double target = store.displayWeight(initialKg);
  double barW = unit == 'lb' ? 45.0 : 20.0;
  final step = unit == 'lb' ? 5.0 : 2.5;

  showModalBottomSheet(
    context: context,
    backgroundColor: AppleFitnessTheme.cardDark,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final res = FitnessCalculators.calculatePlates(target, barW, unit: unit);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 14),
              const Text('IPF 标准杠铃配片器', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CupertinoButton(onPressed: () => setS(() => target = (target - step).clamp(barW, 400)), child: const Icon(CupertinoIcons.minus_circle_fill, size: 36, color: Colors.white54)),
                  Text('${target.toStringAsFixed(target == target.roundToDouble() ? 0 : 1)} $unit', style: AppleFitnessTheme.tabularNumber(size: 34, color: AppleFitnessTheme.acidLime)),
                  CupertinoButton(onPressed: () => setS(() => target = (target + step).clamp(barW, 400)), child: const Icon(CupertinoIcons.plus_circle_fill, size: 36, color: Colors.white54)),
                ],
              ),
              Wrap(
                spacing: 8,
                children: (unit == 'lb' ? [135.0, 185.0, 225.0, 315.0] : [60.0, 80.0, 100.0, 140.0]).map((v) => GestureDetector(
                      onTap: () => setS(() => target = v),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(12)),
                        child: Text('${v.toInt()}$unit', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    )).toList(),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(18)),
                child: BarbellPlateVisualizer(result: res, unit: unit),
              ),
              const SizedBox(height: 12),
              Text('每边装片：${res.breakdownText(unit)}', style: AppleFitnessTheme.tabularNumber(size: 14, color: Colors.white)),
              const SizedBox(height: 4),
              Text('实装总重 ${res.loadedTotal} $unit（杆重 ${barW.toInt()}$unit）', style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary)),
            ],
          ),
        );
      },
    ),
  );
}

/// 2. 四公式 1RM & 阶梯热身抽屉
void showOneRmSheet(BuildContext context, FitnessStore store) {
  double weight = store.weightUnit == 'lb' ? 185 : 80;
  int reps = 6;
  double rpe = 9.0;
  final unit = store.weightUnit;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppleFitnessTheme.cardDark,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final epley = FitnessCalculators.estimate1RM(weight, reps, formula: 'epley', rpe: rpe);
        final brzycki = FitnessCalculators.estimate1RM(weight, reps, formula: 'brzycki', rpe: rpe);
        final table = FitnessCalculators.rmPercentageTable(epley);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          builder: (_, ctrl) => ListView(
            controller: ctrl,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
            children: [
              Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 14),
              const Text('1RM 与强度配重表', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniStepper('重量 ($unit)', weight.toStringAsFixed(1), () => setS(() => weight = (weight - 2.5).clamp(10, 400)), () => setS(() => weight += 2.5)),
                  _MiniStepper('次数', '$reps', () => setS(() => reps = (reps - 1).clamp(1, 20)), () => setS(() => reps = (reps + 1).clamp(1, 20))),
                  _MiniStepper('RPE', rpe.toStringAsFixed(1), () => setS(() => rpe = (rpe - 0.5).clamp(6.0, 10.0)), () => setS(() => rpe = (rpe + 0.5).clamp(6.0, 10.0))),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: AppleCard(color: AppleFitnessTheme.cardElevated, padding: const EdgeInsets.all(14), child: Column(children: [const Text('Epley 1RM', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)), Text('$epley $unit', style: AppleFitnessTheme.tabularNumber(size: 22, color: AppleFitnessTheme.acidLime))]))),
                  const SizedBox(width: 10),
                  Expanded(child: AppleCard(color: AppleFitnessTheme.cardElevated, padding: const EdgeInsets.all(14), child: Column(children: [const Text('Brzycki 1RM', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)), Text('$brzycki $unit', style: AppleFitnessTheme.tabularNumber(size: 22, color: AppleFitnessTheme.standCyan))]))),
                ],
              ),
              const SizedBox(height: 16),
              ...table.map((row) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          SizedBox(width: 52, child: Text('${row['reps']} RM', style: AppleFitnessTheme.tabularNumber(size: 14))),
                          SizedBox(width: 48, child: Text('${row['pct']}%', style: const TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary))),
                          Expanded(child: Text(row['goal'] as String, style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelTertiary))),
                          Text('${row['weight']} $unit', style: AppleFitnessTheme.tabularNumber(size: 15, color: AppleFitnessTheme.acidLime)),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        );
      },
    ),
  );
}

Widget _MiniStepper(String label, String val, VoidCallback minus, VoidCallback plus) {
  return Column(
    children: [
      Text(label, style: const TextStyle(fontSize: 11, color: AppleFitnessTheme.labelSecondary)),
      const SizedBox(height: 4),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(onTap: minus, child: const Icon(CupertinoIcons.minus_circle, size: 22, color: Colors.white60)),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(val, style: AppleFitnessTheme.tabularNumber(size: 17))),
          GestureDetector(onTap: plus, child: const Icon(CupertinoIcons.plus_circle, size: 22, color: Colors.white60)),
        ],
      ),
    ],
  );
}

/// 3. HIIT / Tabata / EMOM 间歇计时器抽屉
void showHiitTimerSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppleFitnessTheme.cardDark,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => const _HiitTimerBody(),
  );
}

class _HiitTimerBody extends StatefulWidget {
  const _HiitTimerBody();

  @override
  State<_HiitTimerBody> createState() => _HiitTimerBodyState();
}

class _HiitTimerBodyState extends State<_HiitTimerBody> {
  int _work = 20;
  int _rest = 10;
  int _rounds = 8;
  int _curRound = 1;
  int _remaining = 20;
  String _phase = 'ready'; // ready | work | rest
  bool _running = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_phase == 'ready') {
      _phase = 'work';
      _remaining = _work;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remaining > 1) {
        setState(() => _remaining--);
      } else {
        HapticFeedback.heavyImpact();
        if (_phase == 'work' && _rest > 0 && _curRound < _rounds) {
          setState(() {
            _phase = 'rest';
            _remaining = _rest;
          });
        } else if (_curRound < _rounds) {
          setState(() {
            _curRound++;
            _phase = 'work';
            _remaining = _work;
          });
        } else {
          t.cancel();
          setState(() {
            _running = false;
            _phase = 'ready';
            _curRound = 1;
            _remaining = _work;
          });
        }
      }
    });
  }

  void _applyPreset(int w, int r, int n) {
    _timer?.cancel();
    setState(() {
      _running = false;
      _work = w;
      _rest = r;
      _rounds = n;
      _curRound = 1;
      _phase = 'ready';
      _remaining = w;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = _phase == 'work' ? AppleFitnessTheme.moveRedBright : (_phase == 'rest' ? AppleFitnessTheme.exerciseGreen : AppleFitnessTheme.acidLime);
    final total = _phase == 'rest' ? _rest : _work;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 14),
          const Text('HIIT / Tabata 间歇计时', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          SingleGlowRing(
            progress: _remaining / (total > 0 ? total : 1),
            color: color,
            size: 148,
            strokeWidth: 11,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_phase == 'work' ? '全力冲刺' : (_phase == 'rest' ? '恢复休息' : '准备就绪'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
                Text('$_remaining', style: AppleFitnessTheme.tabularNumber(size: 46, color: Colors.white)),
                Text('第 $_curRound / $_rounds 轮', style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              _PresetChip('Tabata 20/10×8', () => _applyPreset(20, 10, 8)),
              _PresetChip('HIIT 40/20×10', () => _applyPreset(40, 20, 10)),
              _PresetChip('EMOM 60s×10', () => _applyPreset(60, 0, 10)),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              color: color,
              borderRadius: BorderRadius.circular(25),
              onPressed: _toggle,
              child: Text(_running ? '⏸ 暂停' : '▶ 开始计时', style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _PresetChip(String text, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(12)),
          child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      );
}

/// 4. TDEE 营养目标规划抽屉
void showTdeeSheet(BuildContext context, FitnessStore store) {
  bool isMale = true;
  int age = 26;
  double heightCm = 176;
  double weightKg = store.latestBodyWeightKg;
  String goal = 'cut';

  showModalBottomSheet(
    context: context,
    backgroundColor: AppleFitnessTheme.cardDark,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final res = FitnessCalculators.calculateTdee(
          isMale: isMale,
          age: age,
          heightCm: heightCm,
          weightKg: weightKg,
          activityFactor: 1.55,
          goal: goal,
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 14),
              const Text('TDEE 与宏量营养素规划', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              CupertinoSlidingSegmentedControl<String>(
                groupValue: goal,
                children: const {'cut': Text('减脂'), 'maintain': Text('维持'), 'bulk': Text('增肌')},
                onValueChanged: (v) => setS(() => goal = v ?? 'cut'),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniStepper('年龄', '$age', () => setS(() => age = (age - 1).clamp(14, 80)), () => setS(() => age++)),
                  _MiniStepper('身高 cm', '${heightCm.round()}', () => setS(() => heightCm--), () => setS(() => heightCm++)),
                  _MiniStepper('体重 kg', weightKg.toStringAsFixed(1), () => setS(() => weightKg = ((weightKg - 0.5) * 10).round() / 10.0), () => setS(() => weightKg = ((weightKg + 0.5) * 10).round() / 10.0)),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    Text('${res.targetKcal} 千卡 / 天', style: AppleFitnessTheme.tabularNumber(size: 26, color: AppleFitnessTheme.acidLime)),
                    const SizedBox(height: 4),
                    Text('基础代谢 ${res.bmr} · TDEE ${res.tdee} · BMI ${res.bmi}', style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
                    const SizedBox(height: 10),
                    Text('蛋白 ${res.proteinG}g · 碳水 ${res.carbsG}g · 脂肪 ${res.fatG}g', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppleFitnessTheme.standCyan)),
                  ],
                ),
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
                    store.updateSettings((s) {
                      s.kcalTarget = res.targetKcal;
                      s.proteinTargetG = res.proteinG;
                      s.carbsTargetG = res.carbsG;
                      s.fatTargetG = res.fatG;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('一键同步为今日饮食目标', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// 5. 动作百科浏览 / 动作选择器抽屉
void showExercisePickerSheet(BuildContext context, FitnessStore store, {required ValueChanged<ExerciseDef> onSelect}) {
  showExerciseLibrarySheet(context, store, onSelect: onSelect);
}

void showExerciseLibrarySheet(BuildContext context, FitnessStore store, {ValueChanged<ExerciseDef>? onSelect}) {
  String query = '';
  String muscle = 'all';

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppleFitnessTheme.cardDark,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final list = store.allExercises.where((e) {
          if (muscle != 'all' && e.muscle != muscle) return false;
          if (query.isEmpty) return true;
          final q = query.toLowerCase();
          return e.name.toLowerCase().contains(q) || e.en.toLowerCase().contains(q);
        }).toList();

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          maxChildSize: 0.94,
          builder: (_, ctrl) => Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(onSelect != null ? '选择动作' : '动作百科 (${list.length})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: const Text('完成', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppleFitnessTheme.acidLime)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: CupertinoSearchTextField(
                  placeholder: '搜索中英文动作名（如 卧推、深蹲、RDL）',
                  style: const TextStyle(color: Colors.white),
                  onChanged: (v) => setS(() => query = v),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  children: [
                    ('all', '全部'),
                    ('chest', '胸'),
                    ('back', '背'),
                    ('shoulders', '肩'),
                    ('quads', '股四'),
                    ('hamstrings', '腘绳'),
                    ('glutes', '臀'),
                    ('biceps', '二头'),
                    ('triceps', '三头'),
                    ('abs', '核心'),
                    ('cardio', '有氧'),
                  ].map((item) {
                    final active = muscle == item.$1;
                    return GestureDetector(
                      onTap: () => setS(() => muscle = item.$1),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? AppleFitnessTheme.acidLime : AppleFitnessTheme.cardElevated,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(item.$2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: active ? Colors.black : AppleFitnessTheme.labelSecondary)),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 30),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
                  itemBuilder: (_, i) {
                    final ex = list[i];
                    final mName = FitnessCatalog.muscleGroups[ex.muscle]?.name ?? ex.muscle;
                    final eqName = FitnessCatalog.equipmentNames[ex.equipment] ?? ex.equipment;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      title: Text(ex.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      subtitle: Text('$mName · $eqName · ${ex.tips}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
                      trailing: onSelect != null
                          ? const Icon(CupertinoIcons.plus_circle_fill, color: AppleFitnessTheme.acidLime)
                          : null,
                      onTap: () {
                        if (onSelect != null) {
                          Navigator.pop(ctx);
                          onSelect(ex);
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// 6. 个人偏好设置与离线 JSON / CSV 备份抽屉
void showSettingsSheet(BuildContext context, FitnessStore store) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppleFitnessTheme.cardDark,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => ListenableBuilder(
      listenable: store,
      builder: (ctx, _) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 14),
            const Text('偏好设置与数据备份', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _SettingRow(
              '重量单位',
              CupertinoSlidingSegmentedControl<String>(
                groupValue: store.settings.weightUnit,
                children: const {'kg': Text('kg'), 'lb': Text('lb')},
                onValueChanged: (v) => store.updateSettings((s) => s.weightUnit = v ?? 'kg'),
              ),
            ),
            const SizedBox(height: 10),
            _SettingRow(
              '1RM 算法',
              CupertinoSlidingSegmentedControl<String>(
                groupValue: store.settings.oneRMFormula,
                children: const {'epley': Text('Epley', style: TextStyle(fontSize: 12)), 'brzycki': Text('Brzycki', style: TextStyle(fontSize: 12)), 'lombardi': Text('Lomb.', style: TextStyle(fontSize: 12))},
                onValueChanged: (v) => store.updateSettings((s) => s.oneRMFormula = v ?? 'epley'),
              ),
            ),
            const SizedBox(height: 10),
            _SettingRow(
              '场地器械预设',
              CupertinoSlidingSegmentedControl<String>(
                groupValue: store.settings.gymProfile,
                children: const {'commercial': Text('健身房', style: TextStyle(fontSize: 12)), 'home_dumbbell': Text('居家', style: TextStyle(fontSize: 12)), 'bodyweight_only': Text('徒手', style: TextStyle(fontSize: 12))},
                onValueChanged: (v) => store.updateSettings((s) => s.gymProfile = v ?? 'commercial'),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    color: AppleFitnessTheme.cardElevated,
                    borderRadius: BorderRadius.circular(16),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: store.exportJson()));
                      Navigator.pop(ctx);
                    },
                    child: const Text('复制 JSON 备份', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppleFitnessTheme.acidLime)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    color: AppleFitnessTheme.cardElevated,
                    borderRadius: BorderRadius.circular(16),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: store.exportCsv()));
                      Navigator.pop(ctx);
                    },
                    child: const Text('复制 CSV 表格', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppleFitnessTheme.standCyan)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    color: AppleFitnessTheme.cardElevated,
                    borderRadius: BorderRadius.circular(16),
                    onPressed: () {
                      store.resetData(withDemo: true);
                      Navigator.pop(ctx);
                    },
                    child: const Text('重载 6 周演示', style: TextStyle(fontSize: 13, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    color: AppleFitnessTheme.appleCoral.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                    onPressed: () {
                      store.resetData(withDemo: false);
                      Navigator.pop(ctx);
                    },
                    child: const Text('清空全新开始', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppleFitnessTheme.appleCoral)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _SettingRow(String label, Widget trailing) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(16)),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        trailing,
      ],
    ),
  );
}
