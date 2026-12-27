import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';
import 'batches_screen.dart';
import 'home_screen.dart';
import 'practice_screen.dart';
import 'profile_screen.dart';
import 'tests_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _screens = <Widget>[
    HomeScreen(),
    BatchesScreen(),
    TestsScreen(),
    PracticeScreen(),
    ProfileScreen(),
  ];

  static const _navItems = <({IconData icon, String label})>[
    (icon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.menu_book_rounded, label: 'Batches'),
    (icon: Icons.assignment_rounded, label: 'Tests'),
    (icon: Icons.bolt_rounded, label: 'Practice'),
    (icon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: p.background,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: IndexedStack(
                  index: app.tabIndex,
                  children: _screens,
                ),
              ),
            ),
          ),

          // Floating soft neumorphic bottom navigation dock
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SoftSurface(
                    height: 68,
                    borderRadius: 34,
                    elevation: 1.15,
                    color: p.surfaceElevated,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    child: Row(
                      children: List.generate(_navItems.length, (i) {
                        final active = i == app.tabIndex;
                        final item = _navItems[i];
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => app.setTab(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: active
                                  ? BoxDecoration(
                                      color: p.recessed,
                                      borderRadius: BorderRadius.circular(26),
                                    )
                                  : null,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    item.icon,
                                    size: 20,
                                    color: active ? p.accent : p.textMuted,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                      color: active ? p.accent : p.textMuted,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
