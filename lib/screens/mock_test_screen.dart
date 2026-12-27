import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/edtech_models.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';

/// Full interactive CBT Mock Test Engine styled in the exact Soft Neumorphic UI.
/// Matches Testbook / PW live test UX: immersive auto-fullscreen, lifecycle
/// anti-cheat guard (3 warnings -> auto-submit), watermark overlay, countdown timer,
/// pause button, submit pill, palette grid, per-question timer, +4 / -1 pills,
/// and 3-tab Result screen (`Result` | `Solutions` | `Leaderboard` with Top-3 Podium).
class MockTestScreen extends StatefulWidget {
  const MockTestScreen({super.key, required this.test});

  final MockTest test;

  @override
  State<MockTestScreen> createState() => _MockTestScreenState();
}

class _MockTestScreenState extends State<MockTestScreen>
    with WidgetsBindingObserver {
  int _index = 0;
  final Map<int, int> _answers = {};
  final Set<int> _marked = {};
  final Map<int, int> _qSeconds = {};
  late int _remainingSeconds;
  bool _paused = false;
  bool _shieldVisible = false;
  int _violations = 0;
  static const int _maxViolations = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _remainingSeconds = widget.test.durationMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _paused || _shieldVisible) return;
      if (_remainingSeconds <= 1) {
        _submitTest();
      } else {
        setState(() {
          _remainingSeconds--;
          _qSeconds[_index] = (_qSeconds[_index] ?? 0) + 1;
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_paused) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _registerViolation();
    }
  }

  void _registerViolation() {
    if (!mounted) return;
    _violations++;
    if (_violations >= _maxViolations) {
      _submitTest();
      return;
    }
    setState(() => _shieldVisible = true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _timer?.cancel();
    super.dispose();
  }

  String _fmt(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _togglePause() {
    setState(() => _paused = true);
    final p = SoftPalette.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SoftRecessed(
                width: 62,
                height: 62,
                isCircle: true,
                depth: 0.7,
                child: Icon(Icons.pause_rounded, size: 28, color: p.accent),
              ),
              const SizedBox(height: 14),
              Text('Test Paused', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                '${_answers.length} of ${widget.test.questions.length} answered · ${_fmt(_remainingSeconds)} left',
                style: Theme.of(ctx).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SoftTap(
                borderRadius: 99,
                elevation: 0.65,
                padding: const EdgeInsets.symmetric(vertical: 13),
                onTap: () {
                  Navigator.pop(ctx);
                  if (mounted) setState(() => _paused = false);
                },
                child: Center(
                  child: Text(
                    'Resume Test',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: p.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  Navigator.pop(ctx);
                  _submitTest();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    'Submit Test Now',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: p.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitTest() {
    _timer?.cancel();
    double score = 0;
    int correct = 0;
    int incorrect = 0;
    int unanswered = 0;

    for (var i = 0; i < widget.test.questions.length; i++) {
      final q = widget.test.questions[i];
      final pick = _answers[i];
      if (pick == null) {
        unanswered++;
      } else if (pick == q.correctIndex) {
        correct++;
        score += q.marks;
      } else {
        incorrect++;
        score -= q.negativeMarks;
      }
    }

    final app = AppStateScope.of(context);
    app.recordMistakes(widget.test, _answers, _qSeconds);
    final attempt = TestAttempt(
      testId: widget.test.id,
      testTitle: widget.test.title,
      completedAt: DateTime.now(),
      score: score.clamp(0, widget.test.totalMarks.toDouble()),
      totalMarks: widget.test.totalMarks.toDouble(),
      correct: correct,
      incorrect: incorrect,
      unanswered: unanswered,
      timeTakenSeconds: widget.test.durationMinutes * 60 - _remainingSeconds,
      answers: Map<int, int>.from(_answers),
      violations: _violations,
    );

    app.addAttempt(attempt);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TestResultScreen(test: widget.test, attempt: attempt),
      ),
    );
  }

  void _openPalette() {
    final p = SoftPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 30),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: p.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text('Question Palette', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(widget.test.questions.length, (i) {
                final answered = _answers.containsKey(i);
                final marked = _marked.contains(i);
                final color = marked
                    ? p.warning
                    : (answered ? p.success : p.textMuted);
                return SoftTap(
                  width: 50,
                  height: 50,
                  isCircle: true,
                  selected: i == _index,
                  elevation: 0.55,
                  onTap: () {
                    setState(() => _index = i);
                    Navigator.pop(ctx);
                  },
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: answered || marked ? color : p.textPrimary,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: p.success, label: 'Answered'),
                const SizedBox(width: 16),
                _LegendDot(color: p.warning, label: 'Review'),
                const SizedBox(width: 16),
                _LegendDot(color: p.textMuted, label: 'Skipped'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final q = widget.test.questions[_index];
    final selectedOption = _answers[_index];
    final isMarked = _marked.contains(_index);
    final isLast = _index == widget.test.questions.length - 1;
    final qElapsed = _qSeconds[_index] ?? 0;

    final app = AppStateScope.of(context);
    return Scaffold(
      backgroundColor: p.background,
      body: Stack(
        children: [
          // Subtle diagonal student watermark to deter photo leaks
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: p.isDark ? 0.045 : 0.05,
                child: Transform.rotate(
                  angle: -0.42,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      5,
                      (_) => Text(
                        '${app.userEmail}  •  SOFTPREP PROCTORED  •  ${app.userEmail}',
                        maxLines: 1,
                        overflow: TextOverflow.visible,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
              child: Column(
                children: [
                  // Reference-style CBT header: exit | timer | Submit test | pause | palette
                  Row(
                    children: [
                      SoftTap(
                        width: 38,
                        height: 38,
                        isCircle: true,
                        elevation: 0.5,
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.close_rounded, size: 18, color: p.textPrimary),
                      ),
                      const SizedBox(width: 8),
                      SoftRecessed(
                        borderRadius: 99,
                        depth: 0.6,
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.timer_outlined, size: 14, color: p.accent),
                            const SizedBox(width: 5),
                            Text(
                              _fmt(_remainingSeconds),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _submitTest,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.textPrimary,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'Submit test',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: p.surface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SoftTap(
                        width: 36,
                        height: 36,
                        isCircle: true,
                        elevation: 0.5,
                        onTap: _togglePause,
                        child: Icon(Icons.pause_rounded, size: 17, color: p.textPrimary),
                      ),
                      const SizedBox(width: 6),
                      SoftTap(
                        width: 36,
                        height: 36,
                        isCircle: true,
                        elevation: 0.5,
                        onTap: _openPalette,
                        child: Icon(Icons.grid_view_rounded, size: 16, color: p.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Question meta row: QUESTION X OF Y + per-question timer + +4 / -1 pills
                  Row(
                    children: [
                      Text(
                        'QUESTION ${_index + 1} OF ${widget.test.questions.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                          color: p.textMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _fmt(qElapsed),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: p.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: p.success.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '+${q.marks.toInt()}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: p.success,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: p.accentSoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '−${q.negativeMarks.toInt()}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SoftProgressBar(
                    value: (_index + 1) / widget.test.questions.length,
                  ),
                  const SizedBox(height: 18),

                  // Main question + options scrollable body
                  Expanded(
                    child: ListView(
                      children: [
                        SoftSurface(
                          borderRadius: 28,
                          elevation: 0.95,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (q.imageBytes != null) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.memory(
                                    q.imageBytes!,
                                    fit: BoxFit.contain,
                                    width: double.infinity,
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
                              Text(
                                q.text,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.45,
                                  color: p.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        ...List.generate(q.options.length, (i) {
                          final active = selectedOption == i;
                          final letter = String.fromCharCode(65 + i);
                          final optImg = (q.optionImages != null &&
                                  i < q.optionImages!.length)
                              ? q.optionImages![i]
                              : null;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: SoftTap(
                              selected: active,
                              borderRadius: 22,
                              elevation: 0.65,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              onTap: () => setState(() => _answers[_index] = i),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: active ? p.accent : p.recessed,
                                    ),
                                    child: Center(
                                      child: Text(
                                        letter,
                                        style: TextStyle(
                                          fontSize: 12.5,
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
                                        if (optImg != null) ...[
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.memory(optImg, fit: BoxFit.contain),
                                          ),
                                          const SizedBox(height: 6),
                                        ],
                                        Text(
                                          q.options[i],
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            SoftChip(
                              label: 'Topic · ${q.subject}',
                              icon: Icons.layers_outlined,
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                            ),
                            const Spacer(),
                            SoftChip(
                              label: isMarked ? 'Marked' : 'Review',
                              icon: isMarked ? Icons.flag_rounded : Icons.flag_outlined,
                              isActive: isMarked,
                              onTap: () => setState(() {
                                if (isMarked) {
                                  _marked.remove(_index);
                                } else {
                                  _marked.add(_index);
                                }
                              }),
                            ),
                            if (selectedOption != null) ...[
                              const SizedBox(width: 6),
                              SoftChip(
                                label: 'Clear',
                                onTap: () => setState(() => _answers.remove(_index)),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bottom navigation bar echoing the reel's circular arrow button
                  Row(
                    children: [
                      SoftTap(
                        borderRadius: 99,
                        elevation: 0.55,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                        onTap: _index > 0 ? () => setState(() => _index--) : null,
                        child: Text(
                          '← Prev',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _index > 0 ? p.textPrimary : p.textMuted,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (isLast)
                        SoftTap(
                          borderRadius: 99,
                          elevation: 0.75,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                          onTap: _submitTest,
                          child: Text(
                            'Submit Test ✓',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: p.accent,
                            ),
                          ),
                        )
                      else
                        SoftCircleButton(
                          size: 56,
                          icon: Icons.arrow_forward_rounded,
                          iconColor: p.accent,
                          onTap: () => setState(() => _index++),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
          if (_shieldVisible)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.90),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: SoftSurface(
                      borderRadius: 32,
                      color: const Color(0xFF1D1F24),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.shield_outlined, size: 40, color: p.accent),
                          const SizedBox(height: 12),
                          const Text(
                            'Proctoring Alert',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'App switch or screenshot attempt detected. Stay inside the exam — repeated violations auto-submit your test.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Warning $_violations of $_maxViolations',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: p.accent,
                            ),
                          ),
                          const SizedBox(height: 18),
                          GestureDetector(
                            onTap: () {
                              SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
                              setState(() => _shieldVisible = false);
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
                                  'Return to Exam →',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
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
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: p.textSecondary)),
      ],
    );
  }
}

/// Testbook-style 3-tab Result & Analytics screen (`Result` | `Solutions` | `Leaderboard`)
/// featuring the video's signature coral circular score ring and Top-3 Podium.
class TestResultScreen extends StatefulWidget {
  const TestResultScreen({
    super.key,
    required this.test,
    required this.attempt,
  });

  final MockTest test;
  final TestAttempt attempt;

  @override
  State<TestResultScreen> createState() => _TestResultScreenState();
}

class _TestResultScreenState extends State<TestResultScreen> {
  int _tab = 0; // 0 Result, 1 Solutions, 2 Leaderboard

  String _fmt(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final test = widget.test;
    final attempt = widget.attempt;
    final projectedPercentile =
        (60 + attempt.percent * 38.4).clamp(45.0, 99.6).toStringAsFixed(2);
    final projectedRank = (1200 - attempt.percent * 1193).round().clamp(1, 1200);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Row(
                  children: [
                    SoftTap(
                      width: 44,
                      height: 44,
                      isCircle: true,
                      elevation: 0.6,
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.arrow_back_rounded, size: 20, color: p.textPrimary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Test Analysis',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            test.attemptsLabel,
                            style: TextStyle(fontSize: 11.5, color: p.textMuted),
                          ),
                        ],
                      ),
                    ),
                    SoftTap(
                      borderRadius: 99,
                      elevation: 0.45,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      onTap: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => MockTestScreen(test: test),
                        ),
                      ),
                      child: Text(
                        'Retry',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: p.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 3-tab switcher: Result | Solutions | Leaderboard
                SoftSegmentedControl(
                  labels: [
                    'Result',
                    'Solutions (${test.questions.length})',
                    'Leaderboard',
                  ],
                  selectedIndex: _tab,
                  fontSize: 12,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: 20),

                if (_tab == 0) ...[
                  // Score hero card with signature coral ring
                  SoftSurface(
                    borderRadius: 34,
                    elevation: 1.1,
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                    child: Column(
                      children: [
                        SoftStatRing(
                          progress: attempt.percent,
                          label: attempt.score.toStringAsFixed(0),
                          sublabel: 'OF ${attempt.totalMarks.toStringAsFixed(0)}',
                          size: 132,
                          strokeWidth: 6.0,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'TEST SUBMITTED',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            color: p.textMuted,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          test.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18.5),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'You scored better than $projectedPercentile% of students.',
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        // 4-column summary strip (matches reference screenshot #1!)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _CompactStat(value: '${attempt.correct}', label: 'CORRECT', color: p.success),
                            _CompactStat(value: '${attempt.incorrect}', label: 'WRONG', color: p.accent),
                            _CompactStat(value: '${attempt.unanswered}', label: 'SKIPPED', color: p.textMuted),
                            _CompactStat(value: '${(attempt.accuracy * 100).toStringAsFixed(1)}%', label: 'ACCURACY', color: p.textPrimary),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SoftRecessed(
                          borderRadius: 16,
                          depth: 0.45,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'TIME TAKEN',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: p.textMuted,
                                ),
                              ),
                              Text(
                                _fmt(attempt.timeTakenSeconds),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: p.textPrimary,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: (attempt.violations == 0 ? p.success : p.accent)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            attempt.violations == 0
                                ? 'Proctored Clean ✓'
                                : 'Flagged · ${attempt.violations} warning${attempt.violations == 1 ? '' : 's'}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: attempt.violations == 0 ? p.success : p.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SubjectBreakdownCard(test: test, attempt: attempt),
                ] else if (_tab == 1) ...[
                  ...List.generate(test.questions.length, (i) {
                    final q = test.questions[i];
                    final userPick = attempt.answers[i];
                    final isCorrect = userPick == q.correctIndex;
                    final skipped = userPick == null;
                    final statusColor = skipped ? p.textMuted : (isCorrect ? p.success : p.accent);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: SoftSurface(
                        borderRadius: 24,
                        elevation: 0.75,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Q${i + 1} · ${q.subject}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: p.textMuted,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: p.recessed,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    'Topper ~${q.topperSeconds}s',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: p.textMuted,
                                    ),
                                  ),
                                ),
                                Text(
                                  skipped ? 'Skipped' : (isCorrect ? 'Correct +4' : 'Wrong −1'),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(q.text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 10),
                            SoftRecessed(
                              borderRadius: 16,
                              depth: 0.5,
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Correct: ${q.options[q.correctIndex]}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.success,
                                    ),
                                  ),
                                  if (!skipped && !isCorrect) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Your answer: ${q.options[userPick]}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: p.accent,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Text(
                                    q.explanation,
                                    style: TextStyle(fontSize: 12, color: p.textSecondary, height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ] else ...[
                  // YOUR STANDING + Top-3 Podium Leaderboard (matches reference screenshot #1!)
                  SoftSurface(
                    borderRadius: 28,
                    elevation: 0.9,
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        SoftRecessed(
                          width: 48,
                          height: 48,
                          isCircle: true,
                          depth: 0.65,
                          child: Center(
                            child: Text(
                              '#$projectedRank',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: p.accent,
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
                                'YOUR STANDING',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: p.accent,
                                ),
                              ),
                              Text(
                                'Rank #$projectedRank · $projectedPercentile percentile',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
                              ),
                              Text(
                                '4 more marks would push you higher!',
                                style: TextStyle(fontSize: 11.5, color: p.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${attempt.score.toStringAsFixed(0)}/${attempt.totalMarks.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  SoftSurface(
                    borderRadius: 30,
                    elevation: 0.95,
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _PodiumColumn(
                              rank: 2,
                              name: 'Riya S.',
                              score: '${(attempt.totalMarks - 1).toInt()}/${attempt.totalMarks.toInt()}',
                              height: 62,
                              color: const Color(0xFF9AA3AE),
                            ),
                            _PodiumColumn(
                              rank: 1,
                              name: 'Kabir M.',
                              score: '${attempt.totalMarks.toInt()}/${attempt.totalMarks.toInt()}',
                              height: 86,
                              color: const Color(0xFFD99A2B),
                              isCrown: true,
                            ),
                            _PodiumColumn(
                              rank: 3,
                              name: 'Mohit K.',
                              score: '${(attempt.totalMarks - 2).clamp(1, 999).toInt()}/${attempt.totalMarks.toInt()}',
                              height: 48,
                              color: const Color(0xFFB57249),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Divider(color: p.divider.withValues(alpha: 0.6), height: 1),
                        const SizedBox(height: 8),
                        _LeaderRow(rank: 1, name: 'Kabir Malhotra', score: '${attempt.totalMarks.toInt()}/${attempt.totalMarks.toInt()}'),
                        _LeaderRow(rank: 2, name: 'Riya Singh', score: '${(attempt.totalMarks - 1).toInt()}/${attempt.totalMarks.toInt()}'),
                        _LeaderRow(rank: 3, name: 'Mohit Kumar', score: '${(attempt.totalMarks - 2).clamp(1, 999).toInt()}/${attempt.totalMarks.toInt()}'),
                        _LeaderRow(rank: 4, name: 'Ananya Verma', score: '${(attempt.totalMarks - 3).clamp(1, 999).toInt()}/${attempt.totalMarks.toInt()}'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactStat extends StatelessWidget {
  const _CompactStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: p.textMuted,
          ),
        ),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.rank,
    required this.name,
    required this.score,
    required this.height,
    required this.color,
    this.isCrown = false,
  });

  final int rank;
  final String name;
  final String score;
  final double height;
  final Color color;
  final bool isCrown;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Column(
      children: [
        if (isCrown)
          Icon(Icons.workspace_premium_rounded, size: 22, color: color)
        else
          const SizedBox(height: 16),
        SoftSurface(
          width: isCrown ? 52 : 44,
          height: isCrown ? 52 : 44,
          isCircle: true,
          elevation: 0.55,
          color: color.withValues(alpha: 0.16),
          border: Border.all(color: color, width: 1.8),
          child: Center(
            child: Text(
              name.substring(0, 1),
              style: TextStyle(
                fontSize: isCrown ? 18 : 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.textPrimary),
        ),
        Text(
          score,
          style: TextStyle(fontSize: 10.5, color: p.textMuted),
        ),
        const SizedBox(height: 6),
        Container(
          width: 72,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.85),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          alignment: Alignment.center,
          child: Text(
            '$rank',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({
    required this.rank,
    required this.name,
    required this.score,
  });

  final int rank;
  final String name;
  final String score;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$rank',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: p.textMuted,
              ),
            ),
          ),
          SoftRecessed(
            width: 30,
            height: 30,
            isCircle: true,
            depth: 0.5,
            child: Center(
              child: Text(
                name.substring(0, 1),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: p.accent),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.textPrimary),
            ),
          ),
          Text(
            score,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: p.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _SubjectBreakdownCard extends StatelessWidget {
  const _SubjectBreakdownCard({
    required this.test,
    required this.attempt,
  });

  final MockTest test;
  final TestAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final stats = <String, ({int correct, int total})>{};
    for (var i = 0; i < test.questions.length; i++) {
      final q = test.questions[i];
      final cur = stats[q.subject] ?? (correct: 0, total: 0);
      final isRight = attempt.answers[i] == q.correctIndex;
      stats[q.subject] = (
        correct: cur.correct + (isRight ? 1 : 0),
        total: cur.total + 1,
      );
    }

    return SoftSurface(
      borderRadius: 28,
      elevation: 0.85,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subject Breakdown',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...stats.entries.map((entry) {
            final ratio =
                entry.value.total == 0 ? 0.0 : entry.value.correct / entry.value.total;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${entry.value.correct}/${entry.value.total} correct',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SoftProgressBar(
                    value: ratio.clamp(0.05, 1.0),
                    color: ratio >= 0.6 ? p.success : p.accent,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
