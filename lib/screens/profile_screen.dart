import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);

    final avgScore = app.attempts.isEmpty
        ? 0.0
        : app.attempts.map((a) => a.percent).reduce((a, b) => a + b) /
            app.attempts.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 118),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
            ),
            SoftThemeToggle(
              isDark: app.isDark,
              onChanged: (d) => app.toggleTheme(d),
              width: 54,
              height: 28,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Profile hero card echoing the exact video card & recessed circular groove
        SoftSurface(
          borderRadius: 34,
          elevation: 1.05,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Column(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SoftRecessed(
                      width: 96,
                      height: 96,
                      isCircle: true,
                      depth: 0.9,
                      child: const SizedBox.expand(),
                    ),
                    SoftSurface(
                      width: 68,
                      height: 68,
                      isCircle: true,
                      elevation: 0.65,
                      color: p.surfaceElevated,
                      child: Center(
                        child: Text(
                          app.userInitials,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                app.userName,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21),
              ),
              const SizedBox(height: 2),
              Text(app.userEmail, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 10),
              SoftChip(
                label: 'Target: ${app.selectedExam.name}',
                accent: true,
                icon: Icons.flag_outlined,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SoftStatRing(
                    progress: (app.streakDays / 30).clamp(0.1, 1.0),
                    label: '${app.streakDays}',
                    sublabel: 'STREAK',
                    size: 74,
                    strokeWidth: 3.8,
                  ),
                  SoftStatRing(
                    progress: avgScore.clamp(0.05, 1.0),
                    label: '${(avgScore * 100).round()}%',
                    sublabel: 'AVG',
                    size: 74,
                    strokeWidth: 3.8,
                  ),
                  SoftStatRing(
                    progress: (app.attempts.length / MockData.mockTests.length).clamp(0.1, 1.0),
                    label: '${app.attempts.length}',
                    sublabel: 'TESTS',
                    size: 74,
                    strokeWidth: 3.8,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  SoftChip(
                    label: '❄ ${app.streakFreezes} Streak Freezes',
                    onTap: () {
                      app.useStreakFreeze();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Streak protected for 1 day!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  ),
                  if (app.hasPassPro)
                    SoftChip(
                      label: '★ Pass Pro',
                      accent: true,
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Parent View Weekly Report Summary
        SoftSurface(
          borderRadius: 28,
          elevation: 0.85,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.family_restroom_rounded, size: 19, color: p.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Parent Report View', style: Theme.of(context).textTheme.titleMedium),
                  ),
                  SoftChip(
                    label: 'Clean ✓',
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Shareable read-only weekly snapshot for parents: 79% attendance, ${app.attempts.length} tests done, 0 exam violations.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // PW-style Lectures Attended card (from user screenshot #2)
        SoftSurface(
          borderRadius: 28,
          elevation: 0.9,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Lectures Attended',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.warning.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '🔥 ${app.streakDays} day streak',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: p.warning,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Lectures Completed',
                    style: TextStyle(fontSize: 12, color: p.textSecondary),
                  ),
                  const Spacer(),
                  Text(
                    '15/30',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const SoftProgressBar(value: 0.5, height: 8),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _WatchMetric(value: '2/5', label: 'Chapters Completed'),
                  ),
                  Container(width: 1, height: 30, color: p.divider.withValues(alpha: 0.6)),
                  Expanded(
                    child: _WatchMetric(value: '12h 28m', label: 'Total Watch Time'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // PW-style Weekly DPP Performance Bar Chart (from user screenshot #2)
        const _WeeklyDppChartCard(),
        const SizedBox(height: 18),

        // PW-style Attendance Ring & Weekly Calendar Strip (from user screenshot #3)
        const _AttendanceCard(),
        const SizedBox(height: 22),

        const SoftSectionHeader(title: 'Preferences'),
        const SizedBox(height: 12),

        SoftSurface(
          borderRadius: 26,
          elevation: 0.78,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SoftRecessed(
                          width: 38,
                          height: 38,
                          isCircle: true,
                          depth: 0.55,
                          child: Icon(Icons.contrast_rounded, size: 18, color: p.accent),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Appearance', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.textPrimary)),
                              Text(
                                app.themeMode == ThemeMode.system
                                    ? 'Adapting to device theme'
                                    : (app.isDark ? 'Deep charcoal Soft UI' : 'Warm stone Soft UI'),
                                style: TextStyle(fontSize: 11.5, color: p.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SoftSegmentedControl(
                      labels: const ['Auto', 'Light', 'Dark'],
                      selectedIndex: app.themeMode == ThemeMode.system
                          ? 0
                          : (app.themeMode == ThemeMode.light ? 1 : 2),
                      fontSize: 12,
                      height: 38,
                      onChanged: (i) => app.setThemeMode(
                        i == 0
                            ? ThemeMode.system
                            : (i == 1 ? ThemeMode.light : ThemeMode.dark),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: p.divider.withValues(alpha: 0.5), height: 1),
              _PrefRow(
                icon: Icons.translate_rounded,
                title: 'Language',
                subtitle: app.isHindi ? 'हिन्दी सक्रिय' : 'English active',
                trailing: SoftChip(
                  label: app.isHindi ? 'हिं → EN' : 'EN → हिं',
                  accent: true,
                  onTap: () {
                    app.triggerHaptic('select');
                    app.toggleLanguage();
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                ),
              ),
              Divider(color: p.divider.withValues(alpha: 0.5), height: 1),
              _PrefRow(
                icon: Icons.vibration_rounded,
                title: 'Haptic Feedback',
                subtitle: app.hapticsEnabled ? 'Tactile tap vibration ON' : 'Vibration OFF',
                trailing: Switch(
                  value: app.hapticsEnabled,
                  activeThumbColor: p.accent,
                  onChanged: (v) => app.toggleHaptics(v),
                ),
              ),
              Divider(color: p.divider.withValues(alpha: 0.5), height: 1),
              _PrefRow(
                icon: Icons.notifications_active_outlined,
                title: 'Study Reminders',
                subtitle: app.remindersEnabled ? 'Daily 7 PM live class alert' : 'Reminders paused',
                trailing: Switch(
                  value: app.remindersEnabled,
                  activeThumbColor: p.accent,
                  onChanged: (v) => app.toggleReminders(v),
                ),
              ),
              Divider(color: p.divider.withValues(alpha: 0.5), height: 1),
              _PrefRow(
                icon: Icons.bookmark_outline_rounded,
                title: 'Saved PDF Notes',
                subtitle: '${app.bookmarkedNoteIds.length} offline sheets ready',
                trailing: Icon(Icons.chevron_right_rounded, color: p.textMuted),
                onTap: () => app.setTab(3),
              ),
              Divider(color: p.divider.withValues(alpha: 0.5), height: 1),
              _PrefRow(
                icon: Icons.history_rounded,
                title: 'Tests Attempted',
                subtitle: '${app.attempts.length} mock reports logged',
                trailing: Icon(Icons.chevron_right_rounded, color: p.textMuted),
                onTap: () => app.setTab(2),
              ),
              Divider(color: p.divider.withValues(alpha: 0.5), height: 1),
              _PrefRow(
                icon: Icons.flag_outlined,
                title: 'Replay Cohort Setup',
                subtitle: 'Preview first-time install picker',
                trailing: Icon(Icons.chevron_right_rounded, color: p.textMuted),
                onTap: app.resetCohortOnboarding,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        const SoftSectionHeader(title: 'Switch Exam Goal'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: MockData.exams.map((exam) {
            final active = exam.id == app.selectedExamId;
            return SoftChip(
              label: exam.name,
              isActive: active,
              onTap: () => app.selectExam(exam.id),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        SoftTap(
          borderRadius: 99,
          elevation: 0.65,
          padding: const EdgeInsets.symmetric(vertical: 15),
          onTap: app.signOut,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded, size: 18, color: p.accent),
              const SizedBox(width: 8),
              Text(
                'Sign out to Login Screen',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: p.accent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WatchMetric extends StatelessWidget {
  const _WatchMetric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: p.textMuted)),
      ],
    );
  }
}

class _WeeklyDppChartCard extends StatelessWidget {
  const _WeeklyDppChartCard();

  static const _bars = <(String day, int val)>[
    ('Mon', 3),
    ('Tue', 4),
    ('Wed', 10),
    ('Thu', 1),
    ('Fri', 8),
    ('Sat', 4),
    ('Sun', 6),
  ];

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return SoftSurface(
      borderRadius: 28,
      elevation: 0.9,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Weekly DPP Performance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              SoftChip(
                label: 'This week',
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _bars.map((b) {
                final h = (b.$2 / 10.0) * 74.0;
                final isTop = b.$2 >= 8;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${b.$2}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isTop ? p.accent : p.textMuted,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 18,
                        height: h,
                        decoration: BoxDecoration(
                          color: isTop
                              ? p.accent
                              : p.textMuted.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        b.$1,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: p.textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard();

  static const _days = <(String d, String n, int status)>[
    // 0 = no class, 1 = present, -1 = absent
    ('M', '8', -1),
    ('T', '9', 0),
    ('W', '10', 1),
    ('T', '11', 1),
    ('F', '12', 1),
    ('S', '13', 0),
    ('S', '14', 1),
  ];

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return SoftSurface(
      borderRadius: 28,
      elevation: 0.9,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              Text('Attendance', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              SoftChip(
                label: 'Weekly report',
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SoftStatRing(
            progress: 0.79,
            label: '79%',
            sublabel: 'ATTENDANCE',
            size: 112,
            strokeWidth: 5.5,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _WatchMetric(value: '100', label: 'Total Study Days')),
              Container(width: 1, height: 28, color: p.divider.withValues(alpha: 0.6)),
              Expanded(child: _WatchMetric(value: '79', label: 'Total Present Days')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _days.map((item) {
              final color = item.$3 == 1
                  ? p.success
                  : (item.$3 == -1 ? p.accent : p.textMuted);
              final bg = item.$3 == 1
                  ? p.success.withValues(alpha: 0.14)
                  : (item.$3 == -1 ? p.accentSoft : p.recessed);
              return Column(
                children: [
                  Container(
                    width: 34,
                    height: 36,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      item.$2,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.$1,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: p.textMuted,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: p.textMuted, label: 'No Class'),
              const SizedBox(width: 14),
              _LegendDot(color: p.success, label: 'Present'),
              const SizedBox(width: 14),
              _LegendDot(color: p.accent, label: 'Absent'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 10.5, color: p.textMuted)),
      ],
    );
  }
}

class _PrefRow extends StatelessWidget {
  const _PrefRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SoftRecessed(
              width: 38,
              height: 38,
              isCircle: true,
              depth: 0.55,
              child: Icon(icon, size: 18, color: p.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.textPrimary)),
                  Text(subtitle, style: TextStyle(fontSize: 11.5, color: p.textMuted)),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
