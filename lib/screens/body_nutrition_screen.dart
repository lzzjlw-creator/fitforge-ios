import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/fitness_catalog.dart';
import '../services/calculators.dart';
import '../state/fitness_store.dart';
import '../theme/apple_theme.dart';
import '../widgets/apple_charts.dart';

/// 苹果健康风格：体重 7日趋势 + 10项围度 + 每日饮食宏量 + 饮水与睡眠打卡
class BodyNutritionScreen extends StatefulWidget {
  final FitnessStore store;
  final int initialTab;

  const BodyNutritionScreen({super.key, required this.store, this.initialTab = 0});

  @override
  State<BodyNutritionScreen> createState() => _BodyNutritionScreenState();
}

class _BodyNutritionScreenState extends State<BodyNutritionScreen> {
  late int _tab;
  String _selectedMeal = '午餐';

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppleFitnessTheme.bgBlack,
          appBar: CupertinoNavigationBar(
            backgroundColor: AppleFitnessTheme.bgBlack.withValues(alpha: 0.9),
            middle: const Text('身体与饮食', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
          body: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
            children: [
              CupertinoSlidingSegmentedControl<int>(
                groupValue: _tab,
                backgroundColor: AppleFitnessTheme.cardDark,
                thumbColor: AppleFitnessTheme.cardElevated,
                children: const {
                  0: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('体重与围度', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                  1: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('饮食与补水', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                },
                onValueChanged: (v) {
                  HapticFeedback.selectionClick();
                  setState(() => _tab = v ?? 0);
                },
              ),
              const SizedBox(height: 16),
              if (_tab == 0) ..._buildWeightTab(context, store) else ..._buildNutritionTab(context, store),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildWeightTab(BuildContext context, FitnessStore store) {
    final sorted = [...store.bodyWeights]..sort((a, b) => a.date.compareTo(b.date));
    final rawVals = sorted.map((w) => store.displayWeight(w.weightKg)).toList();
    final maVals = FitnessCalculators.movingAverage(rawVals, window: 7);
    final labels = sorted.map((w) => w.date.substring(5)).toList();
    final latestM = store.bodyMeasurements.isNotEmpty ? store.bodyMeasurements.last.valuesCm : <String, double>{};
    final firstM = store.bodyMeasurements.isNotEmpty ? store.bodyMeasurements.first.valuesCm : <String, double>{};

    return [
      AppleCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('最新体重', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
                    Text(store.fmtWeight(store.latestBodyWeightKg), style: AppleFitnessTheme.tabularNumber(size: 30, color: AppleFitnessTheme.standCyan)),
                  ],
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  color: AppleFitnessTheme.acidLime,
                  borderRadius: BorderRadius.circular(18),
                  minimumSize: Size.zero,
                  onPressed: () => _showWeightLogSheet(context, store),
                  child: const Text('+ 记体重', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.black)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('青线：原始体重 · 绿线：7日趋势均线 · 橙线：目标', style: TextStyle(fontSize: 11, color: AppleFitnessTheme.labelTertiary)),
            const SizedBox(height: 10),
            AppleTrendLineChart(
              values: rawVals,
              labels: labels,
              secondaryValues: maVals,
              goalLine: store.displayWeight(store.settings.goalWeightKg),
              lineColor: AppleFitnessTheme.standCyan,
              secondaryColor: AppleFitnessTheme.exerciseGreen,
              unit: store.weightUnit,
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      AppleSectionHeader(
        title: '10 项身体围度 (${store.lengthUnit})',
        actionLabel: '+ 更新围度',
        onAction: () => _showMeasureLogSheet(context, store),
      ),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.15,
        ),
        itemCount: FitnessCatalog.measureFields.length,
        itemBuilder: (_, i) {
          final f = FitnessCatalog.measureFields[i];
          final k = f['key']!;
          final cur = latestM[k];
          final ini = firstM[k];
          final delta = (cur != null && ini != null) ? ((store.displayLength(cur) - store.displayLength(ini)) * 10).round() / 10.0 : null;
          return AppleCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(f['name']!, style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      cur != null ? '${store.displayLength(cur)} ${store.lengthUnit}' : '—',
                      style: AppleFitnessTheme.tabularNumber(size: 17),
                    ),
                    if (delta != null)
                      Text(
                        '${delta >= 0 ? '+' : ''}$delta',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: (k == 'waist' ? delta <= 0 : delta >= 0) ? AppleFitnessTheme.exerciseGreen : AppleFitnessTheme.appleAmber,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ];
  }

  List<Widget> _buildNutritionTab(BuildContext context, FitnessStore store) {
    final today = DateTime.now();
    final todayK = FitnessCatalog.dateKey(today);
    final sum = store.getNutritionSummary(today);
    final ring = store.getRingSnapshot(today);
    final entries = store.nutritionLogs[todayK] ?? const [];

    return [
      // 热量与三大宏量进度卡
      AppleCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('今日摄入热量', style: TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary)),
                    Text('${sum.kcal} / ${store.settings.kcalTarget} 千卡', style: AppleFitnessTheme.tabularNumber(size: 24, color: AppleFitnessTheme.acidLime)),
                  ],
                ),
                Text('剩余 ${math.max(0, store.settings.kcalTarget - sum.kcal)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppleFitnessTheme.labelSecondary)),
              ],
            ),
            const SizedBox(height: 16),
            _MacroBar('蛋白质', sum.protein.round(), store.settings.proteinTargetG, AppleFitnessTheme.standCyan),
            const SizedBox(height: 10),
            _MacroBar('碳水化合物', sum.carbs.round(), store.settings.carbsTargetG, AppleFitnessTheme.appleAmber),
            const SizedBox(height: 10),
            _MacroBar('健康脂肪', sum.fat.round(), store.settings.fatTargetG, AppleFitnessTheme.moveRedBright),
          ],
        ),
      ),

      const SizedBox(height: 14),

      // 快捷补水卡片
      AppleCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('今日饮水', style: TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary)),
                  Text('${ring.waterMl} / ${ring.waterGoal} ml', style: AppleFitnessTheme.tabularNumber(size: 22, color: AppleFitnessTheme.standCyan)),
                ],
              ),
            ),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: AppleFitnessTheme.cardElevated,
              borderRadius: BorderRadius.circular(16),
              minimumSize: Size.zero,
              onPressed: () {
                HapticFeedback.lightImpact();
                store.addWater(250);
              },
              child: const Text('+250ml', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppleFitnessTheme.standCyan)),
            ),
            const SizedBox(width: 8),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: AppleFitnessTheme.standCyan,
              borderRadius: BorderRadius.circular(16),
              minimumSize: Size.zero,
              onPressed: () {
                HapticFeedback.lightImpact();
                store.addWater(500);
              },
              child: const Text('+500ml', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.black)),
            ),
          ],
        ),
      ),

      const SizedBox(height: 18),

      // 一键快捷添加健身食材
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('快捷添加食材', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          CupertinoSlidingSegmentedControl<String>(
            groupValue: _selectedMeal,
            children: const {'早餐': Text('早', style: TextStyle(fontSize: 12)), '午餐': Text('午', style: TextStyle(fontSize: 12)), '晚餐': Text('晚', style: TextStyle(fontSize: 12)), '加餐': Text('加', style: TextStyle(fontSize: 12))},
            onValueChanged: (v) => setState(() => _selectedMeal = v ?? '午餐'),
          ),
        ],
      ),
      const SizedBox(height: 10),
      AppleCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          children: FitnessCatalog.foodCatalog.take(10).map((f) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text('${f.name} (${f.serving})', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text('${f.kcal} 千卡 · 蛋${f.protein}g 碳${f.carbs}g 脂${f.fat}g', style: const TextStyle(fontSize: 11, color: AppleFitnessTheme.labelTertiary)),
              trailing: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                color: AppleFitnessTheme.acidLime,
                borderRadius: BorderRadius.circular(14),
                minimumSize: Size.zero,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  store.addFoodLog(f, meal: _selectedMeal);
                },
                child: const Text('+ 记', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.black)),
              ),
            );
          }).toList(),
        ),
      ),

      const SizedBox(height: 18),
      const AppleSectionHeader(title: '今日已吃清单'),
      AppleCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: entries.isEmpty
            ? const Padding(padding: EdgeInsets.all(16), child: Center(child: Text('点击上方快捷记录今日餐食', style: TextStyle(color: AppleFitnessTheme.labelTertiary))))
            : Column(
                children: entries.map((e) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text('[${e.meal}] ${e.name}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: Text('${e.kcal} 千卡 · 蛋${e.protein.round()}g 碳${e.carbs.round()}g', style: const TextStyle(fontSize: 11, color: AppleFitnessTheme.labelTertiary)),
                      trailing: GestureDetector(
                        onTap: () => store.removeFoodLog(todayK, e.id),
                        child: const Icon(CupertinoIcons.xmark_circle_fill, size: 18, color: AppleFitnessTheme.labelTertiary),
                      ),
                    )).toList(),
              ),
      ),
    ];
  }

  Widget _MacroBar(String label, int val, int target, Color color) {
    final pct = (val / math.max(1, target)).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary)),
            Text('$val / $target g', style: AppleFitnessTheme.tabularNumber(size: 13, color: color)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: pct, minHeight: 7, backgroundColor: Colors.white10, valueColor: AlwaysStoppedAnimation(color)),
        ),
      ],
    );
  }

  void _showWeightLogSheet(BuildContext context, FitnessStore store) {
    double wVal = store.displayWeight(store.latestBodyWeightKg);
    double gVal = store.displayWeight(store.settings.goalWeightKg);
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
              const Text('记录今日体重', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CupertinoButton(onPressed: () => setS(() => wVal = ((wVal - 0.1) * 10).round() / 10.0), child: const Icon(CupertinoIcons.minus_circle_fill, size: 36, color: Colors.white54)),
                  const SizedBox(width: 14),
                  Text('${wVal.toStringAsFixed(1)} ${store.weightUnit}', style: AppleFitnessTheme.tabularNumber(size: 36, color: AppleFitnessTheme.standCyan)),
                  const SizedBox(width: 14),
                  CupertinoButton(onPressed: () => setS(() => wVal = ((wVal + 0.1) * 10).round() / 10.0), child: const Icon(CupertinoIcons.plus_circle_fill, size: 36, color: Colors.white54)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('目标体重：${gVal.toStringAsFixed(1)} ${store.weightUnit}', style: const TextStyle(fontSize: 13, color: AppleFitnessTheme.labelSecondary)),
                  CupertinoButton(padding: const EdgeInsets.symmetric(horizontal: 8), onPressed: () => setS(() => gVal = ((gVal - 0.5) * 10).round() / 10.0), child: const Text('-0.5')),
                  CupertinoButton(padding: const EdgeInsets.symmetric(horizontal: 8), onPressed: () => setS(() => gVal = ((gVal + 0.5) * 10).round() / 10.0), child: const Text('+0.5')),
                ],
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
                    store.logBodyWeight(store.toKg(wVal), goalWeightKg: store.toKg(gVal));
                    Navigator.pop(ctx);
                  },
                  child: const Text('保存记录', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMeasureLogSheet(BuildContext context, FitnessStore store) {
    final prev = store.bodyMeasurements.isNotEmpty ? Map<String, double>.from(store.bodyMeasurements.last.valuesCm) : <String, double>{'chest': 100, 'waist': 80, 'bicepR': 36, 'thighR': 57};
    final ctrls = {
      for (final f in FitnessCatalog.measureFields)
        f['key']!: TextEditingController(text: prev[f['key']!] != null ? store.displayLength(prev[f['key']!]!).toString() : ''),
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppleFitnessTheme.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 14),
              Text('录入身体围度 (${store.lengthUnit})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.8,
                crossAxisSpacing: 10,
                mainAxisSpacing: 8,
                children: FitnessCatalog.measureFields.map((f) {
                  return CupertinoTextField(
                    controller: ctrls[f['key']!],
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefix: Padding(padding: const EdgeInsets.only(left: 10), child: Text('${f['name']} ', style: const TextStyle(fontSize: 12, color: AppleFitnessTheme.labelSecondary))),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: BoxDecoration(color: AppleFitnessTheme.cardElevated, borderRadius: BorderRadius.circular(12)),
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
                    final out = <String, double>{};
                    ctrls.forEach((k, c) {
                      final v = double.tryParse(c.text.trim());
                      if (v != null && v > 0) out[k] = store.toCm(v);
                    });
                    if (out.isNotEmpty) store.logBodyMeasurements(out);
                    Navigator.pop(ctx);
                  },
                  child: const Text('保存围度', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
