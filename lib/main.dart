import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/summary_screen.dart';
import 'screens/trends_awards_screen.dart';
import 'screens/workouts_screen.dart';
import 'state/fitness_store.dart';
import 'theme/apple_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  final store = FitnessStore()..init();
  runApp(FitForgeApp(store: store));
}

class FitForgeApp extends StatelessWidget {
  final FitnessStore store;

  const FitForgeApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '健迹 FitForge',
      debugShowCheckedModeBanner: false,
      theme: AppleFitnessTheme.buildTheme(),
      home: MainTabShell(store: store),
    );
  }
}

/// 苹果健身风格 3 标签悬浮磨砂玻璃底栏（摘要 · 体能训练 · 趋势与奖章）
class MainTabShell extends StatefulWidget {
  final FitnessStore store;

  const MainTabShell({super.key, required this.store});

  @override
  State<MainTabShell> createState() => _MainTabShellState();
}

class _MainTabShellState extends State<MainTabShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        if (!widget.store.initialized) {
          return const Scaffold(
            backgroundColor: AppleFitnessTheme.bgBlack,
            body: Center(child: CupertinoActivityIndicator(radius: 14)),
          );
        }

        return Scaffold(
          backgroundColor: AppleFitnessTheme.bgBlack,
          extendBody: true,
          body: IndexedStack(
            index: _tabIndex,
            children: [
              SummaryScreen(
                store: widget.store,
                onJumpWorkouts: () => setState(() => _tabIndex = 1),
                onJumpTrends: () => setState(() => _tabIndex = 2),
              ),
              WorkoutsScreen(store: widget.store),
              TrendsAwardsScreen(store: widget.store),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xCC1C1C1E),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _GlassTabItem(
                          icon: CupertinoIcons.circle_grid_3x3_fill,
                          label: '摘要',
                          active: _tabIndex == 0,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _tabIndex = 0);
                          },
                        ),
                        _GlassTabItem(
                          icon: CupertinoIcons.flame_fill,
                          label: '体能训练',
                          active: _tabIndex == 1,
                          showDot: widget.store.activeWorkout != null,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _tabIndex = 1);
                          },
                        ),
                        _GlassTabItem(
                          icon: CupertinoIcons.chart_bar_alt_fill,
                          label: '趋势与奖章',
                          active: _tabIndex == 2,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _tabIndex = 2);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GlassTabItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool showDot;
  final VoidCallback onTap;

  const _GlassTabItem({
    required this.icon,
    required this.label,
    required this.active,
    this.showDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppleFitnessTheme.acidLime : AppleFitnessTheme.labelTertiary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 96,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 23, color: color),
                if (showDot)
                  Positioned(
                    right: -4,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: AppleFitnessTheme.moveRedBright, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
