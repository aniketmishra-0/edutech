import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../models/edtech_models.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';
import 'batch_detail_screen.dart';

class BatchesScreen extends StatefulWidget {
  const BatchesScreen({super.key});

  @override
  State<BatchesScreen> createState() => _BatchesScreenState();
}

class _BatchesScreenState extends State<BatchesScreen> {
  final _searchCtrl = TextEditingController();
  int _filterIndex = 0; // 0 All, 1 Enrolled, 2 Free, 3 Pro
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<BatchCourse> _filtered(AppState app) {
    return MockData.batches.where((b) {
      if (_filterIndex == 1 && !app.isEnrolled(b.id)) return false;
      if (_filterIndex == 2 && !b.isFree) return false;
      if (_filterIndex == 3 && b.isFree) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return b.title.toLowerCase().contains(q) ||
            b.subtitle.toLowerCase().contains(q) ||
            b.facultyName.toLowerCase().contains(q) ||
            b.subjects.any((s) => s.toLowerCase().contains(q));
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);
    final items = _filtered(app);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Batches', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Structured live cohorts with DPPs & notes',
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

        // Recessed search pill matching the exact auth input field
        SoftPillInput(
          label: 'Search',
          icon: Icons.search_rounded,
          controller: _searchCtrl,
          hintText: 'JEE, NEET, SSC, Physics...',
          onChanged: (val) => setState(() => _query = val.trim()),
        ),
        const SizedBox(height: 16),

        SoftSegmentedControl(
          labels: const ['All', 'Enrolled', 'Free', 'Pro'],
          selectedIndex: _filterIndex,
          onChanged: (i) => setState(() => _filterIndex = i),
        ),
        const SizedBox(height: 20),

        if (items.isEmpty)
          SoftSurface(
            borderRadius: 28,
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Icon(Icons.search_off_rounded, size: 36, color: p.textMuted),
                const SizedBox(height: 10),
                Text('No matching batches', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Try switching filters or clearing your search.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          )
        else
          ...items.map((batch) {
            final enrolled = app.isEnrolled(batch.id);
            final progress = app.batchProgress(batch);
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SoftTap(
                borderRadius: 28,
                elevation: 0.9,
                padding: const EdgeInsets.all(18),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => BatchDetailScreen(batch: batch),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (batch.isLiveNow)
                          SoftChip(
                            label: 'LIVE',
                            accent: true,
                            icon: Icons.circle,
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          )
                        else
                          SoftChip(
                            label: batch.examId.toUpperCase(),
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          ),
                        const SizedBox(width: 8),
                        SoftChip(
                          label: batch.language,
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        ),
                        const Spacer(),
                        Icon(Icons.star_rounded, size: 15, color: p.accent),
                        const SizedBox(width: 3),
                        Text(
                          '${batch.rating}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SoftRecessed(
                          width: 56,
                          height: 56,
                          borderRadius: 18,
                          depth: 0.7,
                          child: Center(
                            child: Text(
                              batch.facultyInitials,
                              style: TextStyle(
                                fontSize: 17,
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
                              Text(
                                batch.title,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                batch.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: batch.subjects
                          .map((s) => Text(
                                '#$s',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.textMuted,
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    if (enrolled) ...[
                      Row(
                        children: [
                          Text(
                            'Course progress',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${(progress * 100).round()}%',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: p.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SoftProgressBar(value: progress),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${batch.startDate} · ${batch.studentsLabel}',
                            style: TextStyle(fontSize: 11.5, color: p.textMuted),
                          ),
                        ),
                        if (enrolled)
                          SoftChip(
                            label: 'Open Batch',
                            accent: true,
                            icon: Icons.arrow_forward_rounded,
                          )
                        else if (batch.isFree)
                          Text(
                            'FREE',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: p.success,
                            ),
                          )
                        else
                          Row(
                            children: [
                              Text(
                                '₹${batch.originalPrice}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.textMuted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '₹${batch.price}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: p.accent,
                                ),
                              ),
                            ],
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
}
