import 'dart:typed_data';

class ExamTarget {
  const ExamTarget({
    required this.id,
    required this.name,
    required this.shortName,
    required this.subtitle,
  });

  final String id;
  final String name;
  final String shortName;
  final String subtitle;
}

class Lecture {
  const Lecture({
    required this.id,
    required this.title,
    required this.duration,
    required this.chapter,
    required this.faculty,
    required this.hasDpp,
    required this.hasNotes,
    required this.summary,
    this.isLive = false,
  });

  final String id;
  final String title;
  final String duration;
  final String chapter;
  final String faculty;
  final bool hasDpp;
  final bool hasNotes;
  final String summary;
  final bool isLive;
}

class BatchCourse {
  const BatchCourse({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.examId,
    required this.subjects,
    required this.facultyName,
    required this.facultyInitials,
    required this.price,
    required this.originalPrice,
    required this.isFree,
    required this.rating,
    required this.studentsLabel,
    required this.dppCount,
    required this.testCount,
    required this.language,
    required this.startDate,
    required this.lectures,
    this.isLiveNow = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String examId;
  final List<String> subjects;
  final String facultyName;
  final String facultyInitials;
  final int price;
  final int originalPrice;
  final bool isFree;
  final double rating;
  final String studentsLabel;
  final int dppCount;
  final int testCount;
  final String language;
  final String startDate;
  final List<Lecture> lectures;
  final bool isLiveNow;
}

class LiveClassItem {
  const LiveClassItem({
    required this.id,
    required this.batchId,
    required this.title,
    required this.subject,
    required this.faculty,
    required this.facultyInitials,
    required this.timeLabel,
    required this.watchingCount,
    required this.isLiveNow,
  });

  final String id;
  final String batchId;
  final String title;
  final String subject;
  final String faculty;
  final String facultyInitials;
  final String timeLabel;
  final String watchingCount;
  final bool isLiveNow;
}

enum QuestionType { mcq, numeric, multiCorrect }

class Question {
  const Question({
    required this.id,
    required this.subject,
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.marks,
    required this.negativeMarks,
    this.type = QuestionType.mcq,
    this.textHi,
    this.optionsHi,
    this.numericAnswer,
    this.topperSeconds = 24,
    this.imageBytes,
    this.optionImages,
    this.explanationImageBytes,
  });

  final String id;
  final String subject;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final double marks;
  final double negativeMarks;
  final QuestionType type;
  final String? textHi;
  final List<String>? optionsHi;
  final double? numericAnswer;
  final int topperSeconds;
  final Uint8List? imageBytes;
  final List<Uint8List?>? optionImages;
  final Uint8List? explanationImageBytes;
}

class MistakeEntry {
  const MistakeEntry({
    required this.question,
    required this.testTitle,
    required this.tag,
    required this.userAnswerLabel,
    required this.loggedAt,
  });

  final Question question;
  final String testTitle;
  final String tag; // Silly Mistake | Concept Gap | Skipped
  final String userAnswerLabel;
  final DateTime loggedAt;
}

enum TestCategory { live, fullMock, sectional, pyq }

class MockTest {
  const MockTest({
    required this.id,
    required this.title,
    required this.examId,
    required this.category,
    required this.durationMinutes,
    required this.totalMarks,
    required this.difficulty,
    required this.attemptsLabel,
    required this.syllabusTag,
    required this.questions,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String examId;
  final TestCategory category;
  final int durationMinutes;
  final int totalMarks;
  final String difficulty;
  final String attemptsLabel;
  final String syllabusTag;
  final List<Question> questions;
  final bool isCustom;
}

class TestAttempt {
  const TestAttempt({
    required this.testId,
    required this.testTitle,
    required this.completedAt,
    required this.score,
    required this.totalMarks,
    required this.correct,
    required this.incorrect,
    required this.unanswered,
    required this.timeTakenSeconds,
    required this.answers,
    this.violations = 0,
  });

  final String testId;
  final String testTitle;
  final DateTime completedAt;
  final double score;
  final double totalMarks;
  final int correct;
  final int incorrect;
  final int unanswered;
  final int timeTakenSeconds;
  final Map<int, int> answers;
  final int violations;

  double get accuracy {
    final attempted = correct + incorrect;
    if (attempted == 0) return 0;
    return correct / attempted;
  }

  double get percent => totalMarks <= 0 ? 0 : (score / totalMarks).clamp(0, 1);
}

class Flashcard {
  const Flashcard({
    required this.id,
    required this.subject,
    required this.topic,
    required this.front,
    required this.back,
    required this.formula,
  });

  final String id;
  final String subject;
  final String topic;
  final String front;
  final String back;
  final String formula;
}

class DoubtItem {
  const DoubtItem({
    required this.id,
    required this.author,
    required this.authorInitials,
    required this.subject,
    required this.question,
    required this.answer,
    required this.answeredBy,
    required this.timeAgo,
    required this.upvotes,
    this.isResolved = true,
  });

  final String id;
  final String author;
  final String authorInitials;
  final String subject;
  final String question;
  final String answer;
  final String answeredBy;
  final String timeAgo;
  final int upvotes;
  final bool isResolved;

  DoubtItem copyWith({int? upvotes}) => DoubtItem(
        id: id,
        author: author,
        authorInitials: authorInitials,
        subject: subject,
        question: question,
        answer: answer,
        answeredBy: answeredBy,
        timeAgo: timeAgo,
        upvotes: upvotes ?? this.upvotes,
        isResolved: isResolved,
      );
}

class StudyNote {
  const StudyNote({
    required this.id,
    required this.title,
    required this.subject,
    required this.pages,
    required this.sizeLabel,
    required this.tag,
  });

  final String id;
  final String title;
  final String subject;
  final int pages;
  final String sizeLabel;
  final String tag;
}
