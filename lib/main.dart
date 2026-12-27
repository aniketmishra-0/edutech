import 'package:material_ui/material_ui.dart';
import 'screens/auth_screen.dart';
import 'screens/cohort_onboarding_screen.dart';
import 'screens/main_shell.dart';
import 'state/app_state.dart';
import 'theme/soft_theme.dart';

void main() {
  runApp(const SoftPrepApp());
}

class SoftPrepApp extends StatefulWidget {
  const SoftPrepApp({super.key});

  @override
  State<SoftPrepApp> createState() => _SoftPrepAppState();
}

class _SoftPrepAppState extends State<SoftPrepApp> with WidgetsBindingObserver {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangePlatformBrightness() {
    if (_state.themeMode == ThemeMode.system && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          final palette = _state.isDark ? SoftPalette.dark : SoftPalette.light;
          return SoftPaletteScope(
            palette: palette,
            child: MaterialApp(
              title: 'SoftPrep — Soft EdTech',
              debugShowCheckedModeBanner: false,
              theme: buildSoftTheme(SoftPalette.light),
              darkTheme: buildSoftTheme(SoftPalette.dark),
              themeMode: _state.themeMode,
              home: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: !_state.hasChosenCohort
                    ? const CohortOnboardingScreen(key: ValueKey('cohort'))
                    : (_state.isAuthenticated
                        ? const MainShell(key: ValueKey('main'))
                        : const AuthScreen(key: ValueKey('auth'))),
              ),
            ),
          );
        },
      ),
    );
  }
}
