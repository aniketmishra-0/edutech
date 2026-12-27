import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../models/edtech_models.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';
import 'batch_detail_screen.dart';
import 'mock_test_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showExamPicker(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: p.isDark ? 0.60 : 0.34),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: p.isDark
                    ? Colors.white.withValues(alpha: 0.09)
                    : Colors.white.withValues(alpha: 0.72),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.62 : 0.22),
                  blurRadius: 48,
                  offset: const Offset(0, 18),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select Target Exam',
                            style: Theme.of(ctx).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Batches & tests will highlight your goal',
                            style: TextStyle(fontSize: 12, color: p.textMuted),
                          ),
                        ],
                      ),
                    ),
                    SoftTap(
                      width: 36,
                      height: 36,
                      isCircle: true,
                      elevation: 0.45,
                      onTap: () => Navigator.pop(ctx),
                      child: Icon(Icons.close_rounded, size: 18, color: p.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...MockData.exams.map((exam) {
                  final active = exam.id == app.selectedExamId;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SoftTap(
                      selected: active,
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      onTap: () {
                        app.selectExam(exam.id);
                        Navigator.pop(ctx);
                      },
                      child: Row(
                        children: [
                          SoftSurface(
                            width: 40,
                            height: 40,
                            isCircle: true,
                            elevation: 0.35,
                            color: active ? p.accentSoft : p.surfaceElevated,
                            child: Center(
                              child: Text(
                                exam.shortName,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: active ? p.accent : p.textSecondary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exam.name,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  exam.subtitle,
                                  style: TextStyle(fontSize: 12, color: p.textMuted),
                                ),
                              ],
                            ),
                          ),
                          if (active)
                            Icon(Icons.check_circle_rounded, color: p.accent, size: 20),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    final firstName = app.userName.split(' ').first;
    final goalProgress =
        (app.studiedMinutesToday / app.dailyGoalMinutes).clamp(0.0, 1.0);
    final primaryBatch = MockData.batches.firstWhere(
      (b) => app.isEnrolled(b.id),
      orElse: () => MockData.batches.first,
    );
    final batchProg = app.batchProgress(primaryBatch);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      children: [
        // Top header row: greeting, exam pill, exact Light/Dark toggle pill
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $firstName',
                    style: Theme.of(context).textTheme.headlineMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Stay consistent · ${app.streakDays}-day streak',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SoftChip(
              label: app.selectedExam.shortName,
              icon: Icons.keyboard_arrow_down_rounded,
              onTap: () => _showExamPicker(context),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            ),
            const SizedBox(width: 10),
            SoftThemeToggle(
              isDark: app.isDark,
              onChanged: (d) => app.toggleTheme(d),
              width: 54,
              height: 28,
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (app.announcement.isNotEmpty) ...[
          SoftRecessed(
            borderRadius: 18,
            depth: 0.55,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.campaign_outlined, size: 17, color: p.accent),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    app.announcement,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Exam Countdown strip
        Row(
          children: [
            Text(
              '${app.selectedExam.name.toUpperCase()} COUNTDOWN',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: p.textMuted,
              ),
            ),
            const Spacer(),
            SoftChip(
              label: '${app.examDaysLeft} days left',
              accent: true,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Hero Continue Learning card echoing the reel's orbital coral ring
        SoftSurface(
          borderRadius: 30,
          elevation: 1.05,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              SoftStatRing(
                progress: goalProgress,
                label: '${(goalProgress * 100).round()}%',
                sublabel: 'TODAY',
                size: 92,
                strokeWidth: 4.5,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SoftChip(
                      label: 'CONTINUE LEARNING',
                      accent: true,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      primaryBatch.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${app.studiedMinutesToday}/${app.dailyGoalMinutes} min goal · ${(batchProg * 100).round()}% batch done',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    SoftTap(
                      borderRadius: 99,
                      elevation: 0.45,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => BatchDetailScreen(batch: primaryBatch),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_arrow_rounded, size: 16, color: p.accent),
                          const SizedBox(width: 4),
                          Text(
                            'Resume lecture',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Quick Actions row (PW / Testbook core modules)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _QuickAction(
              icon: Icons.live_tv_rounded,
              label: 'Live',
              accentDot: true,
              onTap: () => app.setTab(1),
            ),
            _QuickAction(
              icon: Icons.assignment_outlined,
              label: 'Mocks',
              onTap: () => app.setTab(2),
            ),
            _QuickAction(
              icon: Icons.auto_stories_outlined,
              label: 'PYQs',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => MockTestScreen(test: MockData.mockTests[2]),
                ),
              ),
            ),
            _QuickAction(
              icon: Icons.bolt_rounded,
              label: 'DPP',
              onTap: () => app.setTab(3),
            ),
            _QuickAction(
              icon: Icons.forum_outlined,
              label: 'Doubts',
              onTap: () => app.setTab(3),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Interactive Today's Missions card
        SoftSurface(
          borderRadius: 26,
          elevation: 0.85,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text("Today's Missions", style: Theme.of(context).textTheme.titleMedium),
                  ),
                  Text(
                    '${app.dailyMissions.where((m) => m.done).length}/${app.dailyMissions.length} done',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: p.accent),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...List.generate(app.dailyMissions.length, (i) {
                final m = app.dailyMissions[i];
                return Padding(
                  padding: EdgeInsets.only(bottom: i == app.dailyMissions.length - 1 ? 0 : 8),
                  child: SoftTap(
                    selected: m.done,
                    borderRadius: 16,
                    elevation: 0.35,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    onTap: () => app.toggleDailyMission(i),
                    child: Row(
                      children: [
                        Icon(
                          m.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: m.done ? p.success : p.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            m.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: m.done ? p.textMuted : p.textPrimary,
                              decoration: m.done ? TextDecoration.lineThrough : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Live Classes section
        SoftSectionHeader(
          title: 'Live & Upcoming',
          actionLabel: 'See all',
          onAction: () => app.setTab(1),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 186,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
            itemCount: MockData.liveClasses.length,
            separatorBuilder: (_, _) => const SizedBox(width: 20),
            itemBuilder: (context, index) {
              final item = MockData.liveClasses[index];
              final batch = MockData.batches.firstWhere(
                (b) => b.id == item.batchId,
                orElse: () => MockData.batches.first,
              );
              return _LiveClassCard(
                item: item,
                onTap: () {
                  app.triggerHaptic('select');
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => LecturePlayerScreen(
                        batch: batch,
                        lecture: batch.lectures.first,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 26),

        // All India Live Test spotlight (Testbook feel)
        SoftSectionHeader(
          title: 'All India Live Test',
          actionLabel: 'All tests',
          onAction: () => app.setTab(2),
        ),
        const SizedBox(height: 12),
        _TestSpotlightCard(test: MockData.mockTests.first),
        const SizedBox(height: 26),

        // Popular Batches (PW feel)
        SoftSectionHeader(
          title: 'Recommended Batches',
          actionLabel: 'Explore',
          onAction: () => app.setTab(1),
        ),
        const SizedBox(height: 12),
        ...MockData.batches.take(3).map(
              (batch) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _CompactBatchCard(
                  batch: batch,
                  enrolled: app.isEnrolled(batch.id),
                  progress: app.batchProgress(batch),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => BatchDetailScreen(batch: batch),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accentDot = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accentDot;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SoftTap(
              width: 54,
              height: 54,
              isCircle: true,
              elevation: 0.7,
              onTap: onTap,
              child: Center(
                child: Icon(
                  icon,
                  size: 22,
                  color: accentDot ? p.accent : p.textPrimary,
                ),
              ),
            ),
            if (accentDot)
              Positioned(
                right: 2,
                top: 2,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: p.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.background, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: p.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _LiveClassCard extends StatelessWidget {
  const _LiveClassCard({required this.item, required this.onTap});

  final LiveClassItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return SoftTap(
      width: 264,
      borderRadius: 26,
      elevation: 0.85,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SoftChip(
                label: item.timeLabel,
                accent: item.isLiveNow,
                icon: item.isLiveNow ? Icons.circle : Icons.schedule_rounded,
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    item.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: p.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              height: 1.25,
              color: p.textPrimary,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              SoftRecessed(
                width: 30,
                height: 30,
                isCircle: true,
                depth: 0.55,
                child: Center(
                  child: Text(
                    item.facultyInitials,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: p.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.faculty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      item.watchingCount,
                      style: TextStyle(fontSize: 10.5, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, size: 17, color: p.textMuted),
            ],
          ),
        ],
      ),
    );
  }
}

class _TestSpotlightCard extends StatelessWidget {
  const _TestSpotlightCard({required this.test});

  final MockTest test;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return SoftSurface(
      borderRadius: 28,
      elevation: 0.9,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SoftChip(
                      label: 'LIVE RANK',
                      accent: true,
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      test.attemptsLabel,
                      style: TextStyle(fontSize: 11, color: p.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  test.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '${test.questions.length} Qs · ${test.durationMinutes} min · ${test.totalMarks} marks',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SoftCircleButton(
            size: 52,
            icon: Icons.arrow_forward_rounded,
            iconColor: p.accent,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => MockTestScreen(test: test),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactBatchCard extends StatelessWidget {
  const _CompactBatchCard({
    required this.batch,
    required this.enrolled,
    required this.progress,
    required this.onTap,
  });

  final BatchCourse batch;
  final bool enrolled;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return SoftTap(
      borderRadius: 26,
      elevation: 0.8,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          SoftRecessed(
            width: 54,
            height: 54,
            borderRadius: 18,
            depth: 0.65,
            child: Center(
              child: Text(
                batch.facultyInitials,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: batch.isFree ? p.success : p.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        batch.title,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      enrolled
                          ? 'Enrolled'
                          : (batch.isFree ? 'FREE' : '₹${batch.price}'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: enrolled || batch.isFree ? p.success : p.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${batch.facultyName} · ${batch.testCount} tests · ${batch.dppCount} DPPs',
                  style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (enrolled) ...[
                  const SizedBox(height: 8),
                  SoftProgressBar(value: progress, height: 5.5),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
