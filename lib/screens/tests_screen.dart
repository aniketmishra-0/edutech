import 'package:material_ui/material_ui.dart';
import '../models/edtech_models.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';
import 'mock_test_screen.dart';
import 'test_briefing_screen.dart';

class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key});

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  int _filter = 0; // 0 All Tests, 1 Live, 2 Mocks, 3 Drill, 4 PYQ
  bool _onlySelectedExam = false;

  List<MockTest> _filteredTests(List<MockTest> source, String examId) {
    return source.where((t) {
      if (_onlySelectedExam && t.examId != examId) return false;
      if (_filter == 1) return t.category == TestCategory.live;
      if (_filter == 2) return t.category == TestCategory.fullMock;
      if (_filter == 3) return t.category == TestCategory.sectional;
      if (_filter == 4) return t.category == TestCategory.pyq;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    final allTests = app.allTests;
    final tests = _filteredTests(allTests, app.selectedExamId);
    final avgAccuracy = app.attempts.isEmpty
        ? 0.0
        : app.attempts.map((a) => a.accuracy).reduce((a, b) => a + b) /
            app.attempts.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 118),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Test Series', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${allTests.length} CBT mocks, live tests & PYQs',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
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

        // Readiness summary card with orbital coral ring
        SoftSurface(
          borderRadius: 30,
          elevation: 1.0,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              SoftStatRing(
                progress: avgAccuracy,
                label: '${(avgAccuracy * 100).round()}%',
                sublabel: 'ACCURACY',
                size: 88,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Exam Readiness', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17)),
                    const SizedBox(height: 4),
                    Text(
                      '${app.attempts.length} of ${allTests.length} tests done · Top 8% rank band',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    SoftProgressBar(value: (avgAccuracy * 0.92).clamp(0.15, 1.0)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Custom Test Generator + Test Pass Pro row
        Row(
          children: [
            Expanded(
              child: SoftTap(
                borderRadius: 22,
                elevation: 0.65,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onTap: () => _openCustomTestBuilder(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_fix_high_rounded, size: 16, color: p.accent),
                    const SizedBox(width: 6),
                    Text(
                      'Custom Test',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SoftTap(
                selected: app.hasPassPro,
                borderRadius: 22,
                elevation: 0.65,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onTap: () => _openPassProSheet(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      app.hasPassPro ? Icons.verified_rounded : Icons.workspace_premium_outlined,
                      size: 16,
                      color: app.hasPassPro ? p.success : p.warning,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      app.hasPassPro ? 'Pass Pro Active' : 'Pass Pro ₹299',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: app.hasPassPro ? p.success : p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        SoftSegmentedControl(
          labels: const ['All', 'Live', 'Mocks', 'Drill', 'PYQ'],
          selectedIndex: _filter,
          fontSize: 12,
          onChanged: (i) => setState(() => _filter = i),
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Text(
              'Showing ${tests.length} test${tests.length == 1 ? '' : 's'}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: p.textSecondary,
              ),
            ),
            const Spacer(),
            SoftChip(
              label: _onlySelectedExam
                  ? 'Only ${app.selectedExam.shortName}'
                  : 'Filter: ${app.selectedExam.shortName}',
              isActive: _onlySelectedExam,
              icon: _onlySelectedExam ? Icons.check_rounded : Icons.tune_rounded,
              onTap: () => setState(() => _onlySelectedExam = !_onlySelectedExam),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (tests.isEmpty)
          SoftSurface(
            borderRadius: 28,
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Icon(Icons.assignment_outlined, size: 36, color: p.textMuted),
                const SizedBox(height: 10),
                Text(
                  'No ${app.selectedExam.shortName} tests in this category',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => setState(() {
                    _filter = 0;
                    _onlySelectedExam = false;
                  }),
                  child: Text(
                    'Show All Tests →',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: p.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),

        ...tests.map((test) {
          final attempt = app.latestAttemptFor(test.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: SoftSurface(
              borderRadius: 28,
              elevation: 0.85,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            SoftChip(
                              label: test.category == TestCategory.live
                                  ? 'LIVE'
                                  : (test.category == TestCategory.pyq
                                      ? 'PYQ'
                                      : (test.category == TestCategory.sectional
                                          ? 'DRILL'
                                          : 'FULL MOCK')),
                              accent: test.category == TestCategory.live,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            ),
                            SoftChip(
                              label: test.examId.toUpperCase(),
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            ),
                            SoftChip(
                              label: test.difficulty,
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          test.attemptsLabel.replaceAll(' attempted', ''),
                          style: TextStyle(fontSize: 11, color: p.textMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    test.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${test.syllabusTag} · ${test.questions.length} Qs · ${test.durationMinutes} min · ${test.totalMarks} marks',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (attempt != null) ...[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Last score: ${attempt.score.toStringAsFixed(0)} / ${attempt.totalMarks.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.success,
                                ),
                              ),
                              Text(
                                '${(attempt.accuracy * 100).round()}% accuracy · View analysis',
                                style: TextStyle(fontSize: 11, color: p.textMuted),
                              ),
                            ],
                          ),
                        ),
                        SoftTap(
                          borderRadius: 99,
                          elevation: 0.45,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => TestResultScreen(test: test, attempt: attempt),
                            ),
                          ),
                          child: Text(
                            'Analysis',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else
                        Expanded(
                          child: Text(
                            '+4 correct · −1 wrong',
                            style: TextStyle(fontSize: 11.5, color: p.textMuted),
                          ),
                        ),
                      SoftTap(
                        borderRadius: 99,
                        elevation: 0.6,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => TestBriefingScreen(test: test),
                          ),
                        ),
                        child: Text(
                          attempt != null ? 'Reattempt' : 'Start Test →',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _openCustomTestBuilder(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    var subject = 'All';
    var count = 5;
    final subjects = ['All', 'Physics', 'Chemistry', 'Maths', 'Biology', 'Quant'];

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SoftSurface(
              borderRadius: 30,
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Build Custom Test', style: Theme.of(ctx).textTheme.titleLarge),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Icon(Icons.close_rounded, color: p.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Pick subject & question count to generate a live mock.', style: Theme.of(ctx).textTheme.bodySmall),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: subjects
                        .map((s) => SoftChip(
                              label: s,
                              isActive: subject == s,
                              accent: subject == s,
                              onTap: () => setDlg(() => subject = s),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  SoftSegmentedControl(
                    labels: const ['3 Qs', '5 Qs', '8 Qs'],
                    selectedIndex: count == 3 ? 0 : (count == 5 ? 1 : 2),
                    onChanged: (i) => setDlg(() => count = i == 0 ? 3 : (i == 1 ? 5 : 8)),
                  ),
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: () {
                      final pool = app.allTests
                          .expand((t) => t.questions)
                          .where((q) => subject == 'All' || q.subject == subject)
                          .toList()
                        ..shuffle();
                      final chosen = pool.take(count).toList();
                      if (chosen.isEmpty) return;
                      final custom = MockTest(
                        id: 'gen-${DateTime.now().millisecondsSinceEpoch}',
                        title: 'Custom $subject Practice (${chosen.length} Qs)',
                        examId: app.selectedExamId,
                        category: TestCategory.sectional,
                        durationMinutes: chosen.length * 2,
                        totalMarks: chosen.length * 4,
                        difficulty: 'Custom',
                        attemptsLabel: 'Just generated',
                        syllabusTag: subject,
                        questions: chosen,
                        isCustom: true,
                      );
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => TestBriefingScreen(test: custom),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: p.accent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Center(
                        child: Text(
                          'Generate & Start →',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                      ),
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

  void _openPassProSheet(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    final couponCtrl = TextEditingController();
    var discount = false;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SoftSurface(
              borderRadius: 30,
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.workspace_premium_rounded, size: 38, color: p.warning),
                  const SizedBox(height: 8),
                  Text('SoftPrep Pass Pro', style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Unlock 500+ All-India Mocks, PYQs, Mistake Notebook & AI Doubt Solver.',
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  SoftPillInput(
                    label: 'Coupon Code (Try: SOFT50)',
                    icon: Icons.confirmation_number_outlined,
                    controller: couponCtrl,
                    onChanged: (v) => setDlg(() => discount = v.trim().toUpperCase() == 'SOFT50'),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    discount ? '₹149 / year (50% OFF applied!)' : '₹299 / year',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: discount ? p.success : p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () {
                      app.activatePassPro();
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('SoftPrep Pass Pro activated (demo)!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: p.accent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Center(
                        child: Text(
                          app.hasPassPro ? 'Active ✓' : 'Activate Demo Pass →',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                      ),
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
