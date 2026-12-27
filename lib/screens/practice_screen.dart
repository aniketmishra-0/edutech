import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int _tab = 0; // 0 Flashcards & DPP, 1 Doubts Q&A
  int _cardIndex = 0;
  bool _flipped = false;

  void _openAskDoubtSheet(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    final qCtrl = TextEditingController();
    var selectedSubject = 'Physics';
    final subjects = ['Physics', 'Chemistry', 'Maths', 'Biology', 'Quant'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Ask a Doubt', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Verified faculty answer in under 15 minutes',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: subjects
                      .map((s) => SoftChip(
                            label: s,
                            isActive: selectedSubject == s,
                            onTap: () => setSheetState(() => selectedSubject = s),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                SoftRecessed(
                  borderRadius: 22,
                  depth: 0.72,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: TextField(
                    controller: qCtrl,
                    maxLines: 3,
                    cursorColor: p.accent,
                    style: TextStyle(fontSize: 14, color: p.textPrimary),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Type your concept doubt or paste a question...',
                      hintStyle: TextStyle(color: p.textMuted, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SoftTap(
                  borderRadius: 99,
                  elevation: 0.65,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onTap: () {
                    if (qCtrl.text.trim().isEmpty) return;
                    app.postDoubt(subject: selectedSubject, question: qCtrl.text);
                    Navigator.pop(ctx);
                  },
                  child: Center(
                    child: Text(
                      'Post Doubt →',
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
        ),
      ),
    );
  }

  void _openAiDoubtSheet(BuildContext context) {
    final p = SoftPalette.of(context);
    final qCtrl = TextEditingController();
    String? aiSolution;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('AI Instant Doubt Solver', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Get an instant step-by-step formula breakdown',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                SoftRecessed(
                  borderRadius: 20,
                  depth: 0.72,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: TextField(
                    controller: qCtrl,
                    maxLines: 2,
                    cursorColor: p.accent,
                    style: TextStyle(fontSize: 13.5, color: p.textPrimary),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'e.g. Electric field inside hollow sphere?',
                      hintStyle: TextStyle(color: p.textMuted, fontSize: 13),
                    ),
                  ),
                ),
                if (aiSolution != null) ...[
                  const SizedBox(height: 12),
                  SoftRecessed(
                    borderRadius: 18,
                    depth: 0.5,
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      aiSolution!,
                      style: TextStyle(fontSize: 12.2, height: 1.45, color: p.textSecondary),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SoftTap(
                  borderRadius: 99,
                  elevation: 0.65,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onTap: () {
                    final prompt = qCtrl.text.trim().isEmpty
                        ? 'your question'
                        : qCtrl.text.trim();
                    setSheetState(() {
                      aiSolution = '1. Identify principle: Apply Gauss Law / conservation formula.\n'
                          '2. Set up equation: ∮ E·dA = q_in / ε₀ for "$prompt".\n'
                          '3. Simplify: Substitute boundary conditions & verify units.';
                    });
                  },
                  child: Center(
                    child: Text(
                      'Solve Step-by-Step →',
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    final card = MockData.flashcards[_cardIndex];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Practice', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Daily formula cards & instant mentor doubts',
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
        const SizedBox(height: 18),

        SoftSegmentedControl(
          labels: ['Flashcards', 'Mistakes (${app.mistakes.length})', 'Doubts'],
          selectedIndex: _tab,
          fontSize: 12,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 20),

        if (_tab == 1) ...[
          if (app.mistakes.isEmpty)
            SoftSurface(
              borderRadius: 28,
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Icon(Icons.verified_rounded, size: 38, color: p.success),
                  const SizedBox(height: 10),
                  Text('Mistake Notebook is Clean!', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Wrong or skipped questions from any mock test automatically collect here for smart revision.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            )
          else
            ...app.mistakes.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SoftSurface(
                    borderRadius: 26,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SoftChip(
                              label: m.tag,
                              accent: true,
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            ),
                            const SizedBox(width: 6),
                            SoftChip(
                              label: m.question.subject,
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => app.clearMistake(m.question.id),
                              child: Icon(Icons.check_circle_outline_rounded, size: 20, color: p.success),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(m.question.text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                        const SizedBox(height: 8),
                        SoftRecessed(
                          borderRadius: 16,
                          depth: 0.5,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Correct: ${m.question.options[m.question.correctIndex]}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.success)),
                              Text('You picked: ${m.userAnswerLabel}', style: TextStyle(fontSize: 11.5, color: p.accent)),
                              const SizedBox(height: 4),
                              Text(m.question.explanation, style: TextStyle(fontSize: 11.5, color: p.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
        ] else if (_tab == 0) ...[
          // Interactive Flip Flashcard matching the reel's hero card
          GestureDetector(
            onTap: () => setState(() => _flipped = !_flipped),
            child: SoftSurface(
              borderRadius: 34,
              elevation: 1.15,
              height: 270,
              padding: const EdgeInsets.all(24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.94, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey('$_cardIndex-$_flipped'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SoftChip(
                          label: card.subject,
                          accent: true,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        ),
                        const SizedBox(width: 8),
                        SoftChip(
                          label: card.topic,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (!_flipped) ...[
                      Text(
                        card.front,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tap card to reveal formula',
                        style: TextStyle(fontSize: 12, color: p.textMuted),
                      ),
                    ] else ...[
                      SoftRecessed(
                        borderRadius: 20,
                        depth: 0.65,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        child: Text(
                          card.formula,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        card.back,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: p.textSecondary,
                              height: 1.45,
                            ),
                      ),
                    ],
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Card switcher controls echoing the video's dots + circular arrow button
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SoftTap(
                width: 48,
                height: 48,
                isCircle: true,
                elevation: 0.6,
                onTap: () => setState(() {
                  _flipped = false;
                  _cardIndex =
                      (_cardIndex - 1 + MockData.flashcards.length) % MockData.flashcards.length;
                }),
                child: Icon(Icons.arrow_back_rounded, size: 19, color: p.textPrimary),
              ),
              const SizedBox(width: 18),
              SoftStepDots(
                count: MockData.flashcards.length,
                activeIndex: _cardIndex,
                onTap: (i) => setState(() {
                  _flipped = false;
                  _cardIndex = i;
                }),
              ),
              const SizedBox(width: 18),
              SoftCircleButton(
                size: 48,
                icon: Icons.arrow_forward_rounded,
                iconColor: p.accent,
                onTap: () => setState(() {
                  _flipped = false;
                  _cardIndex = (_cardIndex + 1) % MockData.flashcards.length;
                }),
              ),
            ],
          ),
          const SizedBox(height: 28),

          const SoftSectionHeader(title: 'Revision PDFs & Mind Maps'),
          const SizedBox(height: 12),
          ...MockData.notes.map((n) {
            final saved = app.isNoteSaved(n.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SoftSurface(
                borderRadius: 24,
                elevation: 0.72,
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    SoftRecessed(
                      width: 44,
                      height: 44,
                      borderRadius: 14,
                      depth: 0.55,
                      child: Icon(Icons.picture_as_pdf_outlined, color: p.accent, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.8)),
                          const SizedBox(height: 2),
                          Text('${n.tag} · ${n.pages} pgs · ${n.sizeLabel}', style: TextStyle(fontSize: 11.5, color: p.textMuted)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => app.toggleNoteSaved(n.id),
                      child: Icon(
                        saved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                        color: saved ? p.accent : p.textMuted,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: SoftTap(
                  borderRadius: 22,
                  elevation: 0.75,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  onTap: () => _openAskDoubtSheet(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('+ Ask Faculty', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5)),
                      const SizedBox(height: 2),
                      Text('Verified in ~15 min', style: TextStyle(fontSize: 11, color: p.textMuted)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SoftTap(
                  borderRadius: 22,
                  elevation: 0.75,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  onTap: () => _openAiDoubtSheet(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '✦ AI Instant Solve',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 13.5,
                              color: p.accent,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text('Step-by-step formula', style: TextStyle(fontSize: 11, color: p.textMuted)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...app.doubts.map((d) {
            final upvoted = app.upvotedDoubtIds.contains(d.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: SoftSurface(
                borderRadius: 26,
                elevation: 0.8,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SoftRecessed(
                          width: 32,
                          height: 32,
                          isCircle: true,
                          depth: 0.55,
                          child: Center(
                            child: Text(
                              d.authorInitials,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.author, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.textPrimary)),
                              Text('${d.subject} · ${d.timeAgo}', style: TextStyle(fontSize: 11, color: p.textMuted)),
                            ],
                          ),
                        ),
                        SoftChip(
                          label: d.isResolved ? 'Solved' : 'Pending',
                          accent: !d.isResolved,
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      d.question,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.38, color: p.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    SoftRecessed(
                      borderRadius: 18,
                      depth: 0.55,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.answeredBy,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: p.accent),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            d.answer,
                            style: TextStyle(fontSize: 12.5, height: 1.4, color: p.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SoftChip(
                      label: '${d.upvotes} helpful',
                      icon: upvoted ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                      isActive: upvoted,
                      onTap: () => app.toggleUpvote(d.id),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
