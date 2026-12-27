import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../models/edtech_models.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';

class BatchDetailScreen extends StatefulWidget {
  const BatchDetailScreen({super.key, required this.batch});

  final BatchCourse batch;

  @override
  State<BatchDetailScreen> createState() => _BatchDetailScreenState();
}

class _BatchDetailScreenState extends State<BatchDetailScreen> {
  int _tab = 0; // 0 Lectures, 1 Notes & DPPs

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    final batch = widget.batch;
    final enrolled = app.isEnrolled(batch.id);
    final progress = app.batchProgress(batch);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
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
                  child: Text(
                    batch.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
            const SizedBox(height: 20),

            // Overview card with signature orbital ring
            SoftSurface(
              borderRadius: 30,
              elevation: 1.0,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SoftStatRing(
                        progress: enrolled ? progress : batch.rating / 5.0,
                        label: enrolled ? '${(progress * 100).round()}%' : '${batch.rating}',
                        sublabel: enrolled ? 'DONE' : 'RATING',
                        size: 82,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(batch.facultyName, style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(batch.subtitle, style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: batch.subjects
                                  .map((s) => SoftChip(
                                        label: s,
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _Metric(label: 'Lectures', value: '${batch.lectures.length}'),
                      _Metric(label: 'DPPs', value: '${batch.dppCount}'),
                      _Metric(label: 'Tests', value: '${batch.testCount}'),
                    ],
                  ),
                  if (!enrolled) ...[
                    const SizedBox(height: 18),
                    SoftTap(
                      borderRadius: 99,
                      elevation: 0.7,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      onTap: () {
                        app.toggleEnroll(batch.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Enrolled in ${batch.title}!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Center(
                        child: Text(
                          batch.isFree
                              ? 'Enroll for Free →'
                              : 'Enroll Now · ₹${batch.price} →',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            SoftSegmentedControl(
              labels: const ['Lectures', 'Notes & DPPs'],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 18),

            if (_tab == 0)
              ...batch.lectures.map((lec) {
                final done = app.isLectureCompleted(lec.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SoftTap(
                    borderRadius: 24,
                    elevation: 0.75,
                    padding: const EdgeInsets.all(15),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => LecturePlayerScreen(batch: batch, lecture: lec),
                      ),
                    ),
                    child: Row(
                      children: [
                        SoftRecessed(
                          width: 44,
                          height: 44,
                          isCircle: true,
                          depth: 0.65,
                          child: Center(
                            child: Icon(
                              done ? Icons.check_rounded : Icons.play_arrow_rounded,
                              size: 20,
                              color: done ? p.success : p.accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (lec.isLive) ...[
                                    Text(
                                      'LIVE · ',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: p.accent,
                                      ),
                                    ),
                                  ],
                                  Expanded(
                                    child: Text(
                                      lec.chapter,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: p.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lec.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${lec.faculty} · ${lec.duration}',
                                style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => app.toggleLectureCompleted(lec.id),
                          child: Icon(
                            done ? Icons.check_circle_rounded : Icons.circle_outlined,
                            color: done ? p.success : p.textMuted,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              })
            else
              ...MockData.notes.map((note) {
                final saved = app.isNoteSaved(note.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SoftSurface(
                    borderRadius: 24,
                    elevation: 0.7,
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        SoftRecessed(
                          width: 44,
                          height: 44,
                          borderRadius: 14,
                          depth: 0.6,
                          child: Icon(Icons.description_outlined, color: p.accent, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(note.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                              const SizedBox(height: 3),
                              Text(
                                '${note.subject} · ${note.pages} pages · ${note.sizeLabel}',
                                style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        SoftTap(
                          width: 38,
                          height: 38,
                          isCircle: true,
                          elevation: 0.4,
                          onTap: () {
                            app.toggleNoteSaved(note.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(saved ? 'Removed from saved PDFs' : 'Saved "${note.title}" offline'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: Icon(
                            saved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                            size: 18,
                            color: saved ? p.accent : p.textMuted,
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
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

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
            color: p.textPrimary,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 11, color: p.textMuted)),
      ],
    );
  }
}

/// Interactive simulated PW-style video lecture player matching the soft UI.
class LecturePlayerScreen extends StatefulWidget {
  const LecturePlayerScreen({
    super.key,
    required this.batch,
    required this.lecture,
  });

  final BatchCourse batch;
  final Lecture lecture;

  @override
  State<LecturePlayerScreen> createState() => _LecturePlayerScreenState();
}

class _LecturePlayerScreenState extends State<LecturePlayerScreen> {
  bool _playing = true;
  double _progress = 0.34;
  double _speed = 1.0;
  int _tab = 0;
  int? _pollPick;
  final _chatCtrl = TextEditingController();
  final List<(String, String)> _chatMsgs = [
    ('Riya', 'Sir Gauss law symmetry trick op 🔥'),
    ('Kabir', 'Option B matches 2kq/a²!'),
  ];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_playing && mounted) {
        setState(() {
          _progress += 0.004 * _speed;
          if (_progress >= 1.0) {
            _progress = 1.0;
            _playing = false;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _chatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    final done = app.isLectureCompleted(widget.lecture.id);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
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
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.lecture.chapter,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                SoftChip(
                  label: '${_speed}x',
                  onTap: () => setState(() {
                    _speed = _speed == 1.0 ? 1.5 : (_speed == 1.5 ? 2.0 : 1.0);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Soft recessed video stage
            SoftSurface(
              borderRadius: 30,
              elevation: 1.0,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  SoftRecessed(
                    height: 196,
                    borderRadius: 22,
                    depth: 0.9,
                    color: p.isDark ? const Color(0xFF101114) : const Color(0xFF23252A),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: 14,
                          top: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: widget.lecture.isLive ? p.accent : Colors.white24,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              widget.lecture.isLive ? '● LIVE HD' : 'RECORDED · 1080P',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() => _playing = !_playing),
                              child: Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: p.accent,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  size: 30,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Text(
                                widget.lecture.title,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: p.accent,
                      inactiveTrackColor: p.divider,
                      thumbColor: p.accent,
                      trackHeight: 4,
                      overlayColor: p.accentSoft,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                    ),
                    child: Slider(
                      value: _progress,
                      onChanged: (v) => setState(() => _progress = v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        Text(
                          '${(_progress * 84).round()}m',
                          style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                        ),
                        const Spacer(),
                        Text(
                          widget.lecture.duration,
                          style: TextStyle(fontSize: 11.5, color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            Text(widget.lecture.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${widget.lecture.faculty} · ${widget.batch.title}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: SoftTap(
                    selected: done,
                    borderRadius: 99,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onTap: () => app.toggleLectureCompleted(widget.lecture.id),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          done ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                          size: 17,
                          color: done ? p.success : p.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          done ? 'Completed' : 'Mark Complete',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: done ? p.success : p.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SoftTap(
                  borderRadius: 99,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  onTap: () {
                    app.setTab(3);
                    Navigator.popUntil(context, (r) => r.isFirst);
                  },
                  child: Row(
                    children: [
                      Icon(Icons.forum_outlined, size: 17, color: p.accent),
                      const SizedBox(width: 6),
                      Text(
                        'Ask Doubt',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: p.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            SoftSegmentedControl(
              labels: const ['Summary', 'Live Poll', 'Live Chat'],
              selectedIndex: _tab,
              fontSize: 12,
              onChanged: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 14),

            if (_tab == 0)
              SoftSurface(
                borderRadius: 24,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.lecture.summary,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    const _TimestampRow(time: '00:00', title: 'Concept Warm-Up & Formula Recap'),
                    const _TimestampRow(time: '14:20', title: 'Core Derivation & Visual Intuition'),
                    const _TimestampRow(time: '38:45', title: 'High-Yield Exam Traps'),
                  ],
                ),
              )
            else if (_tab == 1)
              SoftSurface(
                borderRadius: 24,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SoftChip(label: 'LIVE ABCD POLL', accent: true, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4)),
                    const SizedBox(height: 10),
                    Text(
                      'Inside a hollow conducting sphere, electric field E is:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(4, (i) {
                      const opts = ['Maximum', 'Zero', 'Constant > 0', 'Infinite'];
                      const pcts = [0.08, 0.74, 0.13, 0.05];
                      final picked = _pollPick == i;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SoftTap(
                          selected: picked,
                          borderRadius: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          onTap: () => setState(() => _pollPick = i),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${String.fromCharCode(65 + i)}. ${opts[i]}',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.textPrimary),
                                  ),
                                  const Spacer(),
                                  if (_pollPick != null)
                                    Text(
                                      '${(pcts[i] * 100).round()}%',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: i == 1 ? p.success : p.textMuted),
                                    ),
                                ],
                              ),
                              if (_pollPick != null) ...[
                                const SizedBox(height: 6),
                                SoftProgressBar(value: pcts[i], height: 5, color: i == 1 ? p.success : p.accent),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              )
            else
              SoftSurface(
                borderRadius: 24,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ..._chatMsgs.map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Text('${m.$1}: ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: p.accent)),
                              Expanded(child: Text(m.$2, style: TextStyle(fontSize: 12.5, color: p.textPrimary))),
                            ],
                          ),
                        )),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SoftRecessed(
                            borderRadius: 99,
                            depth: 0.55,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            child: TextField(
                              controller: _chatCtrl,
                              style: TextStyle(fontSize: 12.5, color: p.textPrimary),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: 'Say something in class...',
                                hintStyle: TextStyle(fontSize: 12, color: p.textMuted),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SoftCircleButton(
                          size: 40,
                          icon: Icons.send_rounded,
                          iconColor: p.accent,
                          onTap: () {
                            final msg = _chatCtrl.text.trim();
                            if (msg.isEmpty) return;
                            setState(() {
                              _chatMsgs.add((app.userName.split(' ').first, msg));
                              _chatCtrl.clear();
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimestampRow extends StatelessWidget {
  const _TimestampRow({required this.time, required this.title});
  final String time;
  final String title;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SoftChip(
            label: time,
            accent: true,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
