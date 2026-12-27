import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../models/edtech_models.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _attempts.add(
      TestAttempt(
        testId: 'test-pyq-2025',
        testTitle: 'JEE Main 2025 · Jan Shift 1 PYQ',
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
        score: 11,
        totalMarks: 16,
        correct: 3,
        incorrect: 1,
        unanswered: 0,
        timeTakenSeconds: 412,
        answers: const {0: 0, 1: 2, 2: 1, 3: 1},
      ),
    );
  }

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;
  bool get isDark {
    if (_themeMode == ThemeMode.dark) return true;
    if (_themeMode == ThemeMode.light) return false;
    return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
  }

  bool _hapticsEnabled = true;
  bool get hapticsEnabled => _hapticsEnabled;

  bool _remindersEnabled = true;
  bool get remindersEnabled => _remindersEnabled;

  bool _hasChosenCohort = false;
  bool get hasChosenCohort => _hasChosenCohort;

  void triggerHaptic([String kind = 'select']) {
    if (!_hapticsEnabled) return;
    switch (kind) {
      case 'light':
        HapticFeedback.lightImpact();
      case 'medium':
        HapticFeedback.mediumImpact();
      case 'heavy':
        HapticFeedback.heavyImpact();
      default:
        HapticFeedback.selectionClick();
    }
  }

  void toggleHaptics([bool? on]) {
    _hapticsEnabled = on ?? !_hapticsEnabled;
    if (_hapticsEnabled) HapticFeedback.mediumImpact();
    notifyListeners();
  }

  void toggleReminders([bool? on]) {
    triggerHaptic('select');
    _remindersEnabled = on ?? !_remindersEnabled;
    notifyListeners();
  }

  void confirmCohort([String? examId]) {
    triggerHaptic('medium');
    if (examId != null) _selectedExamId = examId;
    _hasChosenCohort = true;
    notifyListeners();
  }

  void resetCohortOnboarding() {
    triggerHaptic('medium');
    _hasChosenCohort = false;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    triggerHaptic('light');
    _themeMode = mode;
    notifyListeners();
  }

  final List<({String title, bool done})> _dailyMissions = [
    (title: 'Watch 1 live lecture', done: true),
    (title: 'Solve 10 DPP questions', done: true),
    (title: 'Revise 3 formula cards', done: false),
  ];
  List<({String title, bool done})> get dailyMissions => List.unmodifiable(_dailyMissions);

  void toggleDailyMission(int idx) {
    if (idx < 0 || idx >= _dailyMissions.length) return;
    final cur = _dailyMissions[idx];
    triggerHaptic(cur.done ? 'light' : 'medium');
    _dailyMissions[idx] = (title: cur.title, done: !cur.done);
    notifyListeners();
  }

  int get examDaysLeft => switch (_selectedExamId) {
        'jee' => 34,
        'neet' => 128,
        'ssc' => 72,
        'upsc' => 151,
        _ => 45,
      };

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  String _userName = 'Aarav Sharma';
  String get userName => _userName;

  String _userEmail = 'aarav.prep@gmail.com';
  String get userEmail => _userEmail;

  String _selectedExamId = 'jee';
  String get selectedExamId => _selectedExamId;
  ExamTarget get selectedExam => MockData.exams.firstWhere(
        (e) => e.id == _selectedExamId,
        orElse: () => MockData.exams.first,
      );

  int _tabIndex = 0;
  int get tabIndex => _tabIndex;

  final Set<String> _enrolledBatchIds = {'lakshya-jee', 'sprint-free'};
  Set<String> get enrolledBatchIds => _enrolledBatchIds;

  final Set<String> _completedLectureIds = {'lec-2', 'lec-3'};
  Set<String> get completedLectureIds => _completedLectureIds;

  final Set<String> _bookmarkedNoteIds = {'n-1'};
  Set<String> get bookmarkedNoteIds => _bookmarkedNoteIds;

  final List<TestAttempt> _attempts = [];
  List<TestAttempt> get attempts => List.unmodifiable(_attempts);

  final List<MockTest> _customTests = [];
  List<MockTest> get customTests => List.unmodifiable(_customTests);
  List<MockTest> get allTests => [..._customTests, ...MockData.mockTests];

  final List<DoubtItem> _doubts = List<DoubtItem>.from(MockData.initialDoubts);
  List<DoubtItem> get doubts => List.unmodifiable(_doubts);

  final Set<String> _upvotedDoubtIds = {};
  Set<String> get upvotedDoubtIds => _upvotedDoubtIds;

  bool _isHindi = false;
  bool get isHindi => _isHindi;

  bool _hasPassPro = false;
  bool get hasPassPro => _hasPassPro;

  int _streakFreezes = 2;
  int get streakFreezes => _streakFreezes;

  String _announcement = 'Sunday 10 AM · All India Live Test #09 is open for registration!';
  String get announcement => _announcement;

  final List<MistakeEntry> _mistakes = [];
  List<MistakeEntry> get mistakes => List.unmodifiable(_mistakes);

  void toggleLanguage() {
    _isHindi = !_isHindi;
    notifyListeners();
  }

  void activatePassPro() {
    _hasPassPro = true;
    notifyListeners();
  }

  void setAnnouncement(String msg) {
    _announcement = msg.trim();
    notifyListeners();
  }

  void useStreakFreeze() {
    if (_streakFreezes > 0) {
      _streakFreezes--;
      notifyListeners();
    }
  }

  void recordMistakes(MockTest test, Map<int, int> answers, Map<int, int> qSeconds) {
    for (var i = 0; i < test.questions.length; i++) {
      final q = test.questions[i];
      final pick = answers[i];
      if (pick == q.correctIndex) continue;
      final tag = pick == null
          ? 'Skipped'
          : ((qSeconds[i] ?? 0) < 10 ? 'Silly Mistake' : 'Concept Gap');
      final ansLabel = pick == null ? 'Not attempted' : q.options[pick];
      _mistakes.removeWhere((m) => m.question.id == q.id);
      _mistakes.insert(
        0,
        MistakeEntry(
          question: q,
          testTitle: test.title,
          tag: tag,
          userAnswerLabel: ansLabel,
          loggedAt: DateTime.now(),
        ),
      );
    }
    notifyListeners();
  }

  void clearMistake(String questionId) {
    _mistakes.removeWhere((m) => m.question.id == questionId);
    notifyListeners();
  }

  void addCustomTest(MockTest test) {
    _customTests.insert(0, test);
    notifyListeners();
  }

  void deleteCustomTest(String testId) {
    _customTests.removeWhere((t) => t.id == testId);
    notifyListeners();
  }

  int get streakDays => 14;
  int get dailyGoalMinutes => 120;
  int get studiedMinutesToday => 86;

  String get userInitials {
    final parts = _userName.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return 'SP';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void toggleTheme([bool? dark]) {
    final targetDark = dark ?? !isDark;
    setThemeMode(targetDark ? ThemeMode.dark : ThemeMode.light);
  }

  void signIn({String? name, required String email}) {
    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
    } else if (email.contains('@')) {
      final raw = email.split('@').first.replaceAll(RegExp(r'[._0-9]+'), ' ').trim();
      if (raw.isNotEmpty) {
        _userName = raw
            .split(RegExp(r'\s+'))
            .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
      }
    }
    _userEmail = email.trim().isEmpty ? 'aarav.prep@gmail.com' : email.trim();
    _isAuthenticated = true;
    _tabIndex = 0;
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void setTab(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    notifyListeners();
  }

  void selectExam(String examId) {
    if (_selectedExamId == examId) return;
    _selectedExamId = examId;
    notifyListeners();
  }

  bool isEnrolled(String batchId) => _enrolledBatchIds.contains(batchId);

  void toggleEnroll(String batchId) {
    if (_enrolledBatchIds.contains(batchId)) {
      return;
    }
    _enrolledBatchIds.add(batchId);
    notifyListeners();
  }

  bool isLectureCompleted(String lectureId) =>
      _completedLectureIds.contains(lectureId);

  void toggleLectureCompleted(String lectureId) {
    if (_completedLectureIds.contains(lectureId)) {
      _completedLectureIds.remove(lectureId);
    } else {
      _completedLectureIds.add(lectureId);
    }
    notifyListeners();
  }

  double batchProgress(BatchCourse batch) {
    if (batch.lectures.isEmpty) return 0;
    final done =
        batch.lectures.where((l) => _completedLectureIds.contains(l.id)).length;
    return done / batch.lectures.length;
  }

  void addAttempt(TestAttempt attempt) {
    _attempts.insert(0, attempt);
    notifyListeners();
  }

  TestAttempt? latestAttemptFor(String testId) {
    for (final a in _attempts) {
      if (a.testId == testId) return a;
    }
    return null;
  }

  void toggleUpvote(String doubtId) {
    final idx = _doubts.indexWhere((d) => d.id == doubtId);
    if (idx == -1) return;
    final already = _upvotedDoubtIds.contains(doubtId);
    if (already) {
      _upvotedDoubtIds.remove(doubtId);
      _doubts[idx] = _doubts[idx].copyWith(upvotes: _doubts[idx].upvotes - 1);
    } else {
      _upvotedDoubtIds.add(doubtId);
      _doubts[idx] = _doubts[idx].copyWith(upvotes: _doubts[idx].upvotes + 1);
    }
    notifyListeners();
  }

  void postDoubt({required String subject, required String question}) {
    final q = question.trim();
    if (q.isEmpty) return;
    _doubts.insert(
      0,
      DoubtItem(
        id: 'd-${DateTime.now().millisecondsSinceEpoch}',
        author: _userName,
        authorInitials: userInitials,
        subject: subject,
        question: q,
        answer:
            'Posted to $subject mentors! Expected detailed video & step-by-step solution within 15 minutes.',
        answeredBy: 'SoftPrep Doubt Engine',
        timeAgo: 'Just now',
        upvotes: 1,
        isResolved: false,
      ),
    );
    notifyListeners();
  }

  bool isNoteSaved(String noteId) => _bookmarkedNoteIds.contains(noteId);

  void toggleNoteSaved(String noteId) {
    if (_bookmarkedNoteIds.contains(noteId)) {
      _bookmarkedNoteIds.remove(noteId);
    } else {
      _bookmarkedNoteIds.add(noteId);
    }
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in context');
    return scope!.notifier!;
  }
}
