import 'package:material_ui/material_ui.dart';
import 'screens/admin_screen.dart';
import 'state/app_state.dart';
import 'theme/soft_theme.dart';
import 'widgets/neumorphic.dart';

/// Separate Admin CMS entrypoint — analogous to Physics Wallah's PenPencil app.
/// Run independently from the Student app (`lib/main.dart`) using:
///   flutter run -t lib/main_admin.dart
void main() {
  runApp(const SoftPrepAdminApp());
}

class SoftPrepAdminApp extends StatefulWidget {
  const SoftPrepAdminApp({super.key});

  @override
  State<SoftPrepAdminApp> createState() => _SoftPrepAdminAppState();
}

class _SoftPrepAdminAppState extends State<SoftPrepAdminApp> with WidgetsBindingObserver {
  final AppState _state = AppState();
  bool _unlocked = false;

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
              title: 'SoftPrep Studio — Admin CMS',
              debugShowCheckedModeBanner: false,
              theme: buildSoftTheme(SoftPalette.light),
              darkTheme: buildSoftTheme(SoftPalette.dark),
              themeMode: _state.themeMode,
              home: AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                child: _unlocked
                    ? const AdminStudioScreen(key: ValueKey('studio'))
                    : _AdminGateScreen(
                        key: const ValueKey('gate'),
                        onUnlocked: () => setState(() => _unlocked = true),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AdminGateScreen extends StatefulWidget {
  const _AdminGateScreen({super.key, required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<_AdminGateScreen> createState() => _AdminGateScreenState();
}

class _AdminGateScreenState extends State<_AdminGateScreen> {
  final _emailCtrl = TextEditingController(text: 'admin@softprep.in');
  final _pinCtrl = TextEditingController(text: '2027');
  String? _err;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  void _unlock() {
    if (_pinCtrl.text.trim() != '2027') {
      setState(() => _err = 'Invalid PIN (demo PIN: 2027)');
      return;
    }
    widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: p.accent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'PP',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SoftPrep Studio',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              'PenPencil Edition · Admin CMS',
                              style: TextStyle(fontSize: 11, color: p.textMuted),
                            ),
                          ],
                        ),
                      ),
                      SoftThemeToggle(
                        isDark: app.isDark,
                        onChanged: (d) => app.toggleTheme(d),
                        width: 52,
                        height: 28,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SoftSurface(
                    borderRadius: 34,
                    elevation: 1.2,
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
                    child: Column(
                      children: [
                        SoftRecessed(
                          width: 78,
                          height: 78,
                          isCircle: true,
                          depth: 0.8,
                          child: Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 34,
                            color: p.accent,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Admin Sign In',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Separate faculty portal · Demo PIN: 2027',
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        SoftPillInput(
                          label: 'Admin Email',
                          icon: Icons.mail_outline_rounded,
                          controller: _emailCtrl,
                        ),
                        const SizedBox(height: 12),
                        SoftPillInput(
                          label: 'Security PIN',
                          icon: Icons.lock_outline_rounded,
                          controller: _pinCtrl,
                          obscureText: true,
                          keyboardType: TextInputType.number,
                          onSubmitted: (_) => _unlock(),
                        ),
                        if (_err != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _err!,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.accent,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        SoftTap(
                          borderRadius: 99,
                          elevation: 0.7,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          onTap: _unlock,
                          child: Center(
                            child: Text(
                              'Unlock Studio CMS →',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: p.accent,
                              ),
                            ),
                          ),
                        ),
                      ],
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
}
