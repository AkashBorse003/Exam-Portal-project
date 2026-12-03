import 'category.dart';

/// NOTE: the backend field is spelled `numberOfQuetions` (sic). Kept as-is so
/// the JSON still matches the Spring Boot API.
class Quiz {
  final int? qid;
  String title;
  String description;
  String maxMarks;
  String numberOfQuetions;
  bool active;
  Category? category;
  int durationMinutes;
  double negativeMarking;
  double passPercentage;
  int maxAttempts;
  bool shuffleQuestions;
  bool allowReview;
  DateTime? availableFrom;
  DateTime? availableUntil;

  Quiz({
    this.qid,
    this.title = '',
    this.description = '',
    this.maxMarks = '',
    this.numberOfQuetions = '',
    this.active = true,
    this.category,
    this.durationMinutes = 0,
    this.negativeMarking = 0,
    this.passPercentage = 0,
    this.maxAttempts = 0,
    this.shuffleQuestions = true,
    this.allowReview = true,
    this.availableFrom,
    this.availableUntil,
  });

  factory Quiz.fromJson(Map<String, dynamic> j) => Quiz(
        qid: (j['qid'] as num?)?.toInt(),
        title: (j['title'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
        maxMarks: (j['maxMarks'] ?? '').toString(),
        numberOfQuetions: (j['numberOfQuetions'] ?? '').toString(),
        active: j['active'] == true || j['active'] == 'true',
        durationMinutes: (j['durationMinutes'] as num?)?.toInt() ?? 0,
        negativeMarking: (j['negativeMarking'] as num?)?.toDouble() ?? 0,
        passPercentage: (j['passPercentage'] as num?)?.toDouble() ?? 0,
        maxAttempts: (j['maxAttempts'] as num?)?.toInt() ?? 0,
        shuffleQuestions: j['shuffleQuestions'] != false,
        allowReview: j['allowReview'] != false,
        availableFrom: DateTime.tryParse((j['availableFrom'] ?? '').toString()),
        availableUntil: DateTime.tryParse((j['availableUntil'] ?? '').toString()),
        category: j['category'] is Map<String, dynamic>
            ? Category.fromJson(j['category'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        if (qid != null) 'qid': qid,
        'title': title,
        'description': description,
        'maxMarks': maxMarks,
        'numberOfQuetions': numberOfQuetions,
        'active': active,
        'durationMinutes': durationMinutes,
        'negativeMarking': negativeMarking,
        'passPercentage': passPercentage,
        'maxAttempts': maxAttempts,
        'shuffleQuestions': shuffleQuestions,
        'allowReview': allowReview,
        'availableFrom': availableFrom?.toIso8601String(),
        'availableUntil': availableUntil?.toIso8601String(),
        'category': {'cid': category?.cid},
      };

  num get maxMarksNum => num.tryParse(maxMarks) ?? 0;
  num get questionCountNum => num.tryParse(numberOfQuetions) ?? 0;
}
