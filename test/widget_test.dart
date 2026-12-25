import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitforge_ios/main.dart';
import 'package:fitforge_ios/screens/active_workout_screen.dart';
import 'package:fitforge_ios/screens/body_nutrition_screen.dart';
import 'package:fitforge_ios/screens/tools_sheets.dart';
import 'package:fitforge_ios/services/calculators.dart';
import 'package:fitforge_ios/state/fitness_store.dart';
import 'package:fitforge_ios/theme/apple_theme.dart';

Future<void> _loadTestFonts() async {
  final cjkPaths = [
    '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
    '/usr/share/fonts/opentype/ipafont-gothic/ipagp.ttf',
  ];
  Uint8List? fontBytes;
  for (final p in cjkPaths) {
    final f = File(p);
    if (f.existsSync()) {
      fontBytes = f.readAsBytesSync();
      break;
    }
  }
  if (fontBytes != null) {
    for (final family in [
      'Ahem',
      'Roboto',
      'CupertinoSystemText',
      'CupertinoSystemDisplay',
      '.SF UI Text',
      '.SF UI Display',
      'FlutterTest',
    ]) {
      final loader = FontLoader(family)..addFont(Future.value(ByteData.sublistView(fontBytes)));
      await loader.load();
    }
  }
  final pubCache = Directory('${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev');
  if (pubCache.existsSync()) {
    for (final entry in pubCache.listSync()) {
      if (entry is Directory && entry.path.contains('cupertino_icons')) {
        final iconFont = File('${entry.path}/assets/CupertinoIcons.ttf');
        if (iconFont.existsSync()) {
          final bytes = iconFont.readAsBytesSync();
          final loader = FontLoader('packages/cupertino_icons/CupertinoIcons')
            ..addFont(Future.value(ByteData.sublistView(bytes)));
          await loader.load();
          break;
        }
      }
    }
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadTestFonts();
  });

  test('Core calculators unit verification', () {
    expect(FitnessCalculators.estimate1RM(100, 5, formula: 'epley', rpe: 9), 120.0);
    final plates = FitnessCalculators.calculatePlates(117.5, 20, unit: 'kg');
    expect(plates.loadedTotal, 117.5);
    expect(plates.breakdownText('kg'), '25kg×1 + 20kg×1 + 2.5kg×1 + 1.25kg×1');
    final tdee = FitnessCalculators.calculateTdee(
      isMale: true,
      age: 26,
      heightCm: 176,
      weightKg: 74,
      activityFactor: 1.55,
      goal: 'cut',
    );
    expect(tdee.targetKcal, greaterThan(1500));
    expect(tdee.proteinG, greaterThan(140));
  });

  testWidgets('Render & verify all Apple Fitness iOS screens at 393x852', (tester) async {
    tester.view.physicalSize = const Size(393 * 2, 852 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final store = FitnessStore(loadSeedSync: true);
    final appKey = GlobalKey();

    await tester.pumpWidget(RepaintBoundary(key: appKey, child: FitForgeApp(store: store)));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('摘要'), findsWidgets);
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/01_summary.png'));

    await tester.tap(find.text('体能训练'));
    await tester.pumpAndSettle();
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/02_workouts.png'));

    await tester.tap(find.text('趋势与奖章'));
    await tester.pumpAndSettle();
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/03_trends.png'));

    await tester.tap(find.text('肌群状态'));
    await tester.pumpAndSettle();
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/04_muscles.png'));

    await tester.tap(find.text('奖章与 PR'));
    await tester.pumpAndSettle();
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/05_awards.png'));

    store.startWorkoutFromRoutine(store.routines.first);
    await tester.pumpWidget(
      RepaintBoundary(
        key: appKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppleFitnessTheme.buildTheme(),
          home: ActiveWorkoutScreen(store: store),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.textContaining('完成第 1 组'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('组间休息恢复中'), findsOneWidget);
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/06_live_workout_hud.png'));

    await tester.pumpWidget(
      RepaintBoundary(
        key: appKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppleFitnessTheme.buildTheme(),
          home: EffortRatingScreen(store: store),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/07_effort_rating.png'));

    await tester.pumpWidget(
      RepaintBoundary(
        key: appKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppleFitnessTheme.buildTheme(),
          home: BodyNutritionScreen(store: store, initialTab: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/08_body_nutrition.png'));

    await tester.pumpWidget(
      RepaintBoundary(
        key: appKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppleFitnessTheme.buildTheme(),
          home: Builder(
            builder: (ctx) => Scaffold(
              backgroundColor: AppleFitnessTheme.bgBlack,
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showPlateCalculatorSheet(ctx, store, initialKg: 117.5),
                  child: const Text('open_plates'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open_plates'));
    await tester.pumpAndSettle();
    await expectLater(find.byKey(appKey), matchesGoldenFile('goldens/09_plate_calculator.png'));

    await tester.pump(const Duration(seconds: 4));
  });
}
