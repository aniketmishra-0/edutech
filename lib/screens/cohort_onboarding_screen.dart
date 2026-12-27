import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';

/// First-time cohort selection screen shown on initial app install.
/// Users pick JEE, NEET, SSC, or UPSC and can switch anytime inside the app.
class CohortOnboardingScreen extends StatefulWidget {
  const CohortOnboardingScreen({super.key});

  @override
  State<CohortOnboardingScreen> createState() => _CohortOnboardingScreenState();
}

class _CohortOnboardingScreenState extends State<CohortOnboardingScreen> {
  String _selectedId = 'jee';

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'SoftPrep',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      SoftThemeToggle(
                        isDark: app.isDark,
                        onChanged: (d) => app.toggleTheme(d),
                        width: 54,
                        height: 28,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SoftSurface(
                    borderRadius: 30,
                    elevation: 1.0,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    child: Column(
                      children: [
                        SoftChip(
                          label: 'STEP 1 OF 2 · WELCOME',
                          accent: true,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Choose Your Cohort',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Change anytime in App Settings.',
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ...MockData.exams.map((exam) {
                          final active = _selectedId == exam.id;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: SoftTap(
                              selected: active,
                              borderRadius: 20,
                              elevation: active ? 0.25 : 0.55,
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                              onTap: () {
                                app.triggerHaptic('select');
                                setState(() => _selectedId = exam.id);
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: active ? p.accent : p.recessed,
                                    ),
                                    child: Center(
                                      child: Text(
                                        exam.shortName,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: active ? Colors.white : p.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          exam.name,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          exam.subtitle,
                                          style: TextStyle(fontSize: 11.5, color: p.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    active ? Icons.check_circle_rounded : Icons.circle_outlined,
                                    size: 19,
                                    color: active ? p.accent : p.textMuted.withValues(alpha: 0.45),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => app.confirmCohort(_selectedId),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            decoration: BoxDecoration(
                              color: p.accent,
                              borderRadius: BorderRadius.circular(99),
                              boxShadow: [
                                BoxShadow(
                                  color: p.accent.withValues(alpha: 0.32),
                                  blurRadius: 18,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                'Continue →',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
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
