import 'package:material_ui/material_ui.dart';
import '../models/edtech_models.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';
import 'mock_test_screen.dart';

/// Pre-Test Description, Marking Scheme & Proctored Anti-Cheat Instructions screen.
/// Requires student agreement before launching the exam in immersive fullscreen mode.
class TestBriefingScreen extends StatefulWidget {
  const TestBriefingScreen({super.key, required this.test});

  final MockTest test;

  @override
  State<TestBriefingScreen> createState() => _TestBriefingScreenState();
}

class _TestBriefingScreenState extends State<TestBriefingScreen> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final t = widget.test;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              children: [
                Row(
                  children: [
                    SoftTap(
                      width: 42,
                      height: 42,
                      isCircle: true,
                      elevation: 0.55,
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.arrow_back_rounded, size: 19, color: p.textPrimary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${t.examId.toUpperCase()} · ${t.difficulty}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: p.accent,
                            ),
                          ),
                          Text(
                            'Exam Instructions',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                SoftSurface(
                  borderRadius: 30,
                  elevation: 1.0,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Comprehensive ${t.syllabusTag} mock test following the latest ${t.examId.toUpperCase()} pattern. Manage your time carefully — results include percentile, Top-3 leaderboard, subject breakdown, and full solutions.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(child: _BriefStat(value: '${t.questions.length}', label: 'Questions')),
                          const SizedBox(width: 10),
                          Expanded(child: _BriefStat(value: '${t.durationMinutes}m', label: 'Duration')),
                          const SizedBox(width: 10),
                          Expanded(child: _BriefStat(value: '${t.totalMarks}', label: 'Marks', accent: true)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          SoftChip(
                            label: '+4 Correct',
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          ),
                          SoftChip(
                            label: '−1 Negative',
                            accent: true,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                SoftSurface(
                  borderRadius: 28,
                  elevation: 0.85,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shield_outlined, size: 19, color: p.accent),
                          const SizedBox(width: 8),
                          Text(
                            'Proctored Anti-Cheat Mode',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const _RuleRow(
                        title: 'Auto Fullscreen',
                        detail: 'Test enters distraction-free immersive fullscreen automatically.',
                      ),
                      const _RuleRow(
                        title: 'App / Tab Switch Guard',
                        detail: 'Leaving the exam logs a warning. Reaching 3 warnings auto-submits the test.',
                      ),
                      const _RuleRow(
                        title: 'Screenshot & Recording Lock',
                        detail: 'OS screenshots are blocked via FLAG_SECURE on Android; privacy shield activates on blur.',
                      ),
                      const _RuleRow(
                        title: 'Student Watermark',
                        detail: 'Your account email subtly overlays every question screen.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                SoftTap(
                  selected: _agreed,
                  borderRadius: 22,
                  padding: const EdgeInsets.all(16),
                  onTap: () => setState(() => _agreed = !_agreed),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: _agreed ? p.accent : p.recessed,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: _agreed
                            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'I have read all instructions and agree to fullscreen proctored exam rules.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                GestureDetector(
                  onTap: () {
                    if (!_agreed) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please agree to the exam instructions first.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => MockTestScreen(test: t),
                      ),
                    );
                  },
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: _agreed ? 1.0 : 0.5,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: p.accent,
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: [
                          BoxShadow(
                            color: p.accent.withValues(alpha: 0.34),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Start Exam in Fullscreen →',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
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
    );
  }
}

class _BriefStat extends StatelessWidget {
  const _BriefStat({
    required this.value,
    required this.label,
    this.accent = false,
  });

  final String value;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return SoftRecessed(
      borderRadius: 18,
      depth: 0.55,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: accent ? p.accent : p.textPrimary,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 10.5, color: p.textMuted)),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 12.5, height: 1.4, color: p.textSecondary),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: TextStyle(fontWeight: FontWeight.w700, color: p.textPrimary),
                  ),
                  TextSpan(text: detail),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
