import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../models/edtech_models.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';
import 'mock_test_screen.dart';

/// Soft Neumorphic Admin Studio for bulk-importing mock tests from ZIP (question/option
/// photos + answer key) or Excel/CSV, reviewing & selecting A/B/C/D answers,
/// and publishing directly into the live Test Series catalog.
class AdminStudioScreen extends StatefulWidget {
  const AdminStudioScreen({super.key});

  @override
  State<AdminStudioScreen> createState() => _AdminStudioScreenState();
}

class _DraftQuestion {
  _DraftQuestion({
    required this.subject,
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.imageHint,
  });

  String subject;
  String text;
  List<String> options;
  int correctIndex;
  String explanation;
  String? imageHint;
}

class _AdminStudioScreenState extends State<AdminStudioScreen> {
  int _tab = 0; // 0 Import, 1 Review & Publish, 2 Manage Tests
  final _titleCtrl = TextEditingController(text: 'Custom Mock Test #01');
  final _csvCtrl = TextEditingController();
  final _durCtrl = TextEditingController(text: '15');
  String _examId = 'jee';
  TestCategory _category = TestCategory.fullMock;
  final List<_DraftQuestion> _drafts = [];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _csvCtrl.dispose();
    _durCtrl.dispose();
    super.dispose();
  }

  /// Parses CSV rows: question,option_a,option_b,option_c,option_d,answer(A-D/1-4),subject,explanation
  void _parseCsv() {
    final raw = _csvCtrl.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paste CSV rows or load the sample template first.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final lines = raw
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    var imported = 0;
    for (var i = 0; i < lines.length; i++) {
      final cols = _splitCsvLine(lines[i]);
      if (cols.length < 6) continue;
      if (i == 0 && cols[0].toLowerCase().contains('question')) continue;

      final ansToken = cols[5].trim().toUpperCase();
      var ansIdx = 0;
      if (ansToken == 'B' || ansToken == '2') {
        ansIdx = 1;
      } else if (ansToken == 'C' || ansToken == '3') {
        ansIdx = 2;
      } else if (ansToken == 'D' || ansToken == '4') {
        ansIdx = 3;
      }

      _drafts.add(
        _DraftQuestion(
          text: cols[0].trim(),
          options: [cols[1].trim(), cols[2].trim(), cols[3].trim(), cols[4].trim()],
          correctIndex: ansIdx,
          subject: cols.length > 6 && cols[6].trim().isNotEmpty
              ? cols[6].trim()
              : 'General',
          explanation: cols.length > 7 && cols[7].trim().isNotEmpty
              ? cols[7].trim()
              : 'Verified solution added via Admin Studio.',
          imageHint: cols.length > 8 && cols[8].trim().isNotEmpty
              ? cols[8].trim()
              : null,
        ),
      );
      imported++;
    }

    setState(() {
      if (imported > 0) _tab = 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          imported > 0
              ? 'Imported $imported question${imported == 1 ? '' : 's'} into Review Studio!'
              : 'No valid CSV rows found. Expect 6+ comma-separated columns.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<String> _splitCsvLine(String line) {
    final result = <String>[];
    final buf = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
      } else if (ch == ',' && !inQuotes) {
        result.add(buf.toString());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    result.add(buf.toString());
    return result;
  }

  void _loadSampleZipDemo() {
    setState(() {
      _titleCtrl.text = 'Photo ZIP · Physics Optics Set';
      _examId = 'jee';
      _category = TestCategory.sectional;
      _drafts
        ..clear()
        ..addAll([
          _DraftQuestion(
            subject: 'Physics',
            text: 'Find the equivalent focal length of two thin lenses in contact (diagram q1.png).',
            options: ['10 cm', '15 cm', '20 cm', '30 cm'],
            correctIndex: 2,
            explanation: '1/f = 1/f1 + 1/f2 = 1/30 + 1/60 = 3/60 → f = 20 cm.',
            imageHint: 'q1.png (ZIP photo)',
          ),
          _DraftQuestion(
            subject: 'Chemistry',
            text: 'Identify the major product of the reaction shown in q2.png.',
            options: ['Option A (q2_a.png)', 'Option B (q2_b.png)', 'Option C (q2_c.png)', 'Option D (q2_d.png)'],
            correctIndex: 1,
            explanation: 'Anti-Markovnikov addition occurs in the presence of peroxide.',
            imageHint: 'q2.png + q2_a..d.png',
          ),
          _DraftQuestion(
            subject: 'Maths',
            text: 'Evaluate the shaded area shown in curve diagram q3.png.',
            options: ['4/3 sq. units', '8/3 sq. units', '16/3 sq. units', '2 sq. units'],
            correctIndex: 1,
            explanation: 'Integrating parabola y = x² from 0 to 2 gives 8/3 sq. units.',
            imageHint: 'q3.png (ZIP photo)',
          ),
        ]);
      _tab = 1;
    });
  }

  void _loadSampleCsv() {
    setState(() {
      _csvCtrl.text =
          'question,option_a,option_b,option_c,option_d,answer,subject,explanation\n'
          '"What is the SI unit of electric charge?",Volt,Coulomb,Ohm,Watt,B,Physics,"Charge is measured in Coulombs (C)."\n'
          '"Which gas is evolved when zinc reacts with HCl?",Oxygen,Nitrogen,Hydrogen,Chlorine,C,Chemistry,"Zn + 2HCl -> ZnCl2 + H2."\n'
          '"Derivative of sin(x) with respect to x is:",-cos(x),cos(x),tan(x),-sin(x),B,Maths,"d/dx(sin x) = cos x."';
    });
  }

  void _publishTest() {
    if (_drafts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add or import at least 1 question before publishing.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final app = AppStateScope.of(context);
    final duration = int.tryParse(_durCtrl.text.trim()) ?? 15;
    final questions = List.generate(_drafts.length, (i) {
      final d = _drafts[i];
      return Question(
        id: 'adm-${DateTime.now().millisecondsSinceEpoch}-$i',
        subject: d.subject,
        text: d.imageHint != null ? '[${d.imageHint}] ${d.text}' : d.text,
        options: d.options,
        correctIndex: d.correctIndex,
        explanation: d.explanation,
        marks: 4,
        negativeMarks: 1,
      );
    });

    final test = MockTest(
      id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim().isEmpty
          ? 'Admin Uploaded Mock'
          : _titleCtrl.text.trim(),
      examId: _examId,
      category: _category,
      durationMinutes: duration.clamp(1, 240),
      totalMarks: questions.length * 4,
      difficulty: 'Admin Set',
      attemptsLabel: 'New test',
      syllabusTag: 'Admin Upload · ${questions.length} Qs',
      questions: questions,
      isCustom: true,
    );

    app.addCustomTest(test);
    setState(() {
      _drafts.clear();
      _tab = 2;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Published "${test.title}" to Test Series!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);

    Widget buildNavItem(int idx, IconData icon, String label, {String? badge}) {
      final active = _tab == idx;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SoftTap(
          selected: active,
          borderRadius: 16,
          elevation: active ? 0.2 : 0.0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onTap: () {
            app.triggerHaptic('select');
            setState(() => _tab = idx);
          },
          child: Row(
            children: [
              Icon(icon, size: 18, color: active ? p.accent : p.textMuted),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: active ? p.accent : p.textSecondary,
                  ),
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;
            final workspace = Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isDesktop ? 1140 : 520),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(isDesktop ? 32 : 20, isDesktop ? 24 : 14, isDesktop ? 32 : 20, 32),
                  children: [
                    if (!isDesktop) ...[
                      Row(
                        children: [
                          if (Navigator.canPop(context)) ...[
                            SoftTap(
                              width: 42,
                              height: 42,
                              isCircle: true,
                              elevation: 0.55,
                              onTap: () => Navigator.maybePop(context),
                              child: Icon(Icons.arrow_back_rounded, size: 19, color: p.textPrimary),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('PenPencil CMS', style: Theme.of(context).textTheme.titleLarge),
                                Text(
                                  'Bulk import ZIP photos or Excel/CSV tests',
                                  style: TextStyle(fontSize: 11.5, color: p.textMuted),
                                ),
                              ],
                            ),
                          ),
                          SoftThemeToggle(
                            isDark: app.isDark,
                            onChanged: (d) => app.toggleTheme(d),
                            width: 50,
                            height: 26,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ] else ...[
                      Text(
                        _tab == 0
                            ? 'Bulk Import Studio'
                            : (_tab == 1 ? 'Review & Answer Key' : 'Published Test Catalog'),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Desktop Educator Workstation · PenPencil Edition',
                        style: TextStyle(fontSize: 13, color: p.textMuted),
                      ),
                      const SizedBox(height: 20),
                    ],

                // Stats strip
                Row(
                  children: [
                    Expanded(
                      child: SoftSurface(
                        borderRadius: 22,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            Text(
                              '${app.allTests.length}',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            Text('Total Tests', style: TextStyle(fontSize: 10.5, color: p.textMuted)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SoftSurface(
                        borderRadius: 22,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            Text(
                              '${app.customTests.length}',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: p.accent,
                              ),
                            ),
                            Text('Admin Published', style: TextStyle(fontSize: 10.5, color: p.textMuted)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SoftSurface(
                        borderRadius: 22,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            Text(
                              '${_drafts.length}',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: p.success,
                              ),
                            ),
                            Text('In Draft', style: TextStyle(fontSize: 10.5, color: p.textMuted)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                if (!isDesktop) ...[
                  SoftSegmentedControl(
                    labels: ['Import', 'Review (${_drafts.length})', 'Manage'],
                    selectedIndex: _tab,
                    fontSize: 12.5,
                    onChanged: (i) {
                      app.triggerHaptic('select');
                      setState(() => _tab = i);
                    },
                  ),
                  const SizedBox(height: 18),
                ],

                if (_tab == 0) ...[
                  SoftSurface(
                    borderRadius: 28,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SoftRecessed(
                              width: 44,
                              height: 44,
                              isCircle: true,
                              depth: 0.6,
                              child: Icon(Icons.folder_zip_outlined, color: p.accent, size: 21),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('ZIP Photo Package', style: Theme.of(context).textTheme.titleMedium),
                                  Text(
                                    'q1.png, q1_a.png..q1_d.png + optional answers.csv',
                                    style: TextStyle(fontSize: 11.5, color: p.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SoftRecessed(
                          borderRadius: 20,
                          depth: 0.55,
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            'Supported filenames:\n• q1.png / q2.jpg (question images)\n• q1_a.png .. q1_d.png (option images)\n• answers.csv / key.txt (auto-select answers)\n\nTip: Use the web preview artifact to pick real .ZIP / .XLSX / .CSV files directly from your device right now!',
                            style: TextStyle(fontSize: 12, height: 1.45, color: p.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SoftTap(
                          borderRadius: 99,
                          elevation: 0.6,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          onTap: _loadSampleZipDemo,
                          child: Center(
                            child: Text(
                              'Load Sample Photo ZIP (Demo) →',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: p.accent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  SoftSurface(
                    borderRadius: 28,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Paste Excel / CSV Rows', style: Theme.of(context).textTheme.titleMedium),
                            ),
                            GestureDetector(
                              onTap: _loadSampleCsv,
                              child: Text(
                                'Load sample',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: p.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SoftRecessed(
                          borderRadius: 20,
                          depth: 0.65,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: TextField(
                            controller: _csvCtrl,
                            maxLines: 5,
                            style: TextStyle(fontSize: 12, color: p.textPrimary),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'question,opt_a,opt_b,opt_c,opt_d,answer,subject,explanation',
                              hintStyle: TextStyle(fontSize: 11.5, color: p.textMuted),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SoftTap(
                          borderRadius: 99,
                          elevation: 0.6,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          onTap: _parseCsv,
                          child: Center(
                            child: Text(
                              'Parse & Review Questions →',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (_tab == 1) ...[
                  SoftSurface(
                    borderRadius: 28,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SoftPillInput(
                          label: 'Test Title',
                          icon: Icons.edit_outlined,
                          controller: _titleCtrl,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: SoftPillInput(
                                label: 'Minutes',
                                icon: Icons.timer_outlined,
                                controller: _durCtrl,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SoftChip(
                                label: 'Exam: ${_examId.toUpperCase()}',
                                isActive: true,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                onTap: () {
                                  final ids = MockData.exams.map((e) => e.id).toList();
                                  final next = (ids.indexOf(_examId) + 1) % ids.length;
                                  setState(() => _examId = ids[next]);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SoftTap(
                          borderRadius: 99,
                          elevation: 0.65,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          onTap: _publishTest,
                          child: Center(
                            child: Text(
                              'Publish ${_drafts.length} Qs to Test Series →',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: p.accent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_drafts.isEmpty)
                    SoftSurface(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No drafted questions yet.\nImport a CSV or load the sample ZIP.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: p.textMuted),
                        ),
                      ),
                    )
                  else
                    ...List.generate(_drafts.length, (i) {
                      final d = _drafts[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: SoftSurface(
                          borderRadius: 26,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Q${i + 1} · ${d.subject}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: p.accent,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (d.imageHint != null)
                                    SoftChip(
                                      label: d.imageHint!,
                                      icon: Icons.image_outlined,
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => setState(() => _drafts.removeAt(i)),
                                    child: Icon(Icons.delete_outline_rounded, size: 18, color: p.textMuted),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                d.text,
                                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: p.textPrimary),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Tap to select correct answer:',
                                style: TextStyle(fontSize: 11, color: p.textMuted),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: List.generate(4, (optIdx) {
                                  final sel = d.correctIndex == optIdx;
                                  final letter = String.fromCharCode(65 + optIdx);
                                  return SoftChip(
                                    label: '$letter: ${d.options[optIdx]}',
                                    isActive: sel,
                                    accent: sel,
                                    onTap: () => setState(() => d.correctIndex = optIdx),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ] else ...[
                  ...app.allTests.map((t) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SoftSurface(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (t.isCustom) ...[
                                        SoftChip(
                                          label: 'ADMIN',
                                          accent: true,
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Text(
                                        '${t.examId.toUpperCase()} · ${t.questions.length} Qs',
                                        style: TextStyle(fontSize: 11, color: p.textMuted),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(t.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                                ],
                              ),
                            ),
                            SoftTap(
                              width: 36,
                              height: 36,
                              isCircle: true,
                              elevation: 0.4,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => MockTestScreen(test: t),
                                ),
                              ),
                              child: Icon(Icons.play_arrow_rounded, size: 18, color: p.accent),
                            ),
                            if (t.isCustom) ...[
                              const SizedBox(width: 8),
                              SoftTap(
                                width: 36,
                                height: 36,
                                isCircle: true,
                                elevation: 0.4,
                                onTap: () => app.deleteCustomTest(t.id),
                                child: Icon(Icons.delete_outline_rounded, size: 17, color: p.textMuted),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ],
                  ],
                ),
              ),
            );
            if (!isDesktop) return workspace;
            return Row(
              children: [
                Container(
                  width: 252,
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(right: BorderSide(color: p.divider.withValues(alpha: 0.6))),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: p.accent,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Center(
                              child: Text(
                                'PP',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PenPencil CMS',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Admin Studio',
                                  style: TextStyle(fontSize: 11, color: p.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      buildNavItem(0, Icons.upload_file_rounded, 'Import Bulk'),
                      buildNavItem(
                        1,
                        Icons.rate_review_outlined,
                        'Review Drafts',
                        badge: _drafts.isNotEmpty ? '${_drafts.length}' : null,
                      ),
                      buildNavItem(2, Icons.library_books_outlined, 'Published Tests'),
                      const Spacer(),
                      SoftSegmentedControl(
                        labels: const ['Auto', 'Light', 'Dark'],
                        selectedIndex: app.themeMode == ThemeMode.system
                            ? 0
                            : (app.themeMode == ThemeMode.light ? 1 : 2),
                        fontSize: 11,
                        height: 36,
                        onChanged: (i) => app.setThemeMode(
                          i == 0
                              ? ThemeMode.system
                              : (i == 1 ? ThemeMode.light : ThemeMode.dark),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: workspace),
              ],
            );
          },
        ),
      ),
    );
  }
}
