import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:softprep/main.dart';

void main() {
  testWidgets('SoftPrep Auth flow matches reel and navigates to EdTech Home', (tester) async {
    await tester.pumpWidget(const SoftPrepApp());

    // First-time Cohort Onboarding step
    expect(find.text('Choose Your Cohort'), findsOneWidget);
    await tester.tap(find.text('SSC CGL'));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.text('JEE Main & Adv'));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.text('Continue →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Initial Sign In screen
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Join'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);

    // Switch to Join tab
    await tester.tap(find.text('Join'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);

    // Switch back to Sign in
    await tester.tap(find.text('Sign in'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Welcome back'), findsOneWidget);

    // Step 1 -> Step 2 (Password)
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Password'), findsOneWidget);

    // Step 2 -> Submitting -> Success ("You're in")
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text("You're in"), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    // Toggle Dark Mode while on success state (just like the reel)
    await tester.tap(find.byIcon(Icons.wb_sunny_outlined));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    // Enter SoftPrep EdTech Home
    final enterBtn = find.text('Enter SoftPrep →');
    await tester.ensureVisible(enterBtn);
    await tester.tap(enterBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('CONTINUE LEARNING'), findsOneWidget);
    expect(find.text('Batches'), findsOneWidget);
    expect(find.text('Tests'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Navigate to Tests tab & verify All Tests catalog + filtering
    await tester.tap(find.text('Tests'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Exam Readiness'), findsOneWidget);
    expect(find.text('Showing 6 tests'), findsOneWidget);
    expect(find.text('Drill'), findsOneWidget);

    // Filter to selected exam (JEE)
    await tester.tap(find.text('Filter: JEE'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Only JEE'), findsOneWidget);
    expect(find.text('Showing 3 tests'), findsOneWidget);

    // Scroll Tests list up to reveal the PYQ Analysis button clearly
    final analysisBtn = find.text('Analysis');
    await tester.dragUntilVisible(
      analysisBtn,
      find.byType(ListView).first,
      const Offset(0, -180),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(analysisBtn);
    await tester.pumpAndSettle();
    expect(find.text('Test Analysis'), findsOneWidget);
    expect(find.text('Proctored Clean ✓'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Subject Breakdown'),
      find.byType(ListView).first,
      const Offset(0, -180),
    );
    expect(find.text('Subject Breakdown'), findsOneWidget);
  });
}
