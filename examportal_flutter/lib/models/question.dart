import 'quiz.dart';

class Question {
  final int? quesid;
  String content; // HTML (the Angular app used CKEditor + innerHTML)
  String option1;
  String option2;
  String option3;
  String option4;
  String answer;
  String explanation;
  String questionType;
  String difficulty;
  double marks;
  String tags;
  String sectionName;
  bool shuffleOptions;
  Quiz? quiz;

  /// The quiz object exactly as the server sent it. Sent back unchanged on update
  /// (what the Angular app did); for a brand-new question only `{qid}` is sent.
  Map<String, dynamic>? rawQuiz;

  /// Only used while attempting a quiz (never sent to the server).
  String givenAnswer;

  Question({
    this.quesid,
    this.content = '',
    this.option1 = '',
    this.option2 = '',
    this.option3 = '',
    this.option4 = '',
    this.answer = '',
    this.explanation = '',
    this.questionType = 'SINGLE_CHOICE',
    this.difficulty = 'MEDIUM',
    this.marks = 1,
    this.tags = '',
    this.sectionName = '',
    this.shuffleOptions = false,
    this.quiz,
    this.rawQuiz,
    this.givenAnswer = '',
  });

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        quesid: (j['quesid'] as num?)?.toInt(),
        content: (j['content'] ?? '').toString(),
        option1: (j['option1'] ?? '').toString(),
        option2: (j['option2'] ?? '').toString(),
        option3: (j['option3'] ?? '').toString(),
        option4: (j['option4'] ?? '').toString(),
        answer: (j['answer'] ?? '').toString(),
        explanation: (j['explanation'] ?? '').toString(),
        questionType: (j['questionType'] ?? 'SINGLE_CHOICE').toString(),
        difficulty: (j['difficulty'] ?? 'MEDIUM').toString(),
        marks: (j['marks'] as num?)?.toDouble() ?? 1,
        tags: (j['tags'] ?? '').toString(),
        sectionName: (j['sectionName'] ?? '').toString(),
        shuffleOptions: j['shuffleOptions'] == true,
        quiz: j['quiz'] is Map<String, dynamic>
            ? Quiz.fromJson(j['quiz'] as Map<String, dynamic>)
            : null,
        rawQuiz: j['quiz'] is Map<String, dynamic> ? j['quiz'] as Map<String, dynamic> : null,
      );

  Map<String, dynamic> toJson() => {
        if (quesid != null) 'quesid': quesid,
        'content': content,
        'option1': option1,
        'option2': option2,
        'option3': option3,
        'option4': option4,
        'answer': answer,
        'explanation': explanation,
        'questionType': questionType,
        'difficulty': difficulty,
        'marks': marks,
        'tags': tags,
        'sectionName': sectionName,
        'shuffleOptions': shuffleOptions,
        'quiz': rawQuiz ?? (quiz?.qid != null ? {'qid': quiz!.qid} : null),
      };

  List<String> get options => [option1, option2, option3, option4];
}
