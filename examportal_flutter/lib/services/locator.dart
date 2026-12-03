import 'api_client.dart';
import 'analytics_service.dart';
import 'auth_service.dart';
import 'exam_service.dart';
import 'category_service.dart';
import 'question_service.dart';
import 'quiz_service.dart';
import 'report_service.dart';
import 'notification_service.dart';
import 'grading_service.dart';
import 'proctoring_service.dart';
import 'admin_attempt_service.dart';
import 'result_service.dart';
import 'user_service.dart';

/// App-wide singletons - the Flutter equivalent of Angular's
/// `@Injectable({ providedIn: 'root' })` services.
final ApiClient apiClient = ApiClient();
final AuthService authService = AuthService(apiClient);
final CategoryService categoryService = CategoryService(apiClient);
final QuizService quizService = QuizService(apiClient);
final QuestionService questionService = QuestionService(apiClient);
final ResultService resultService = ResultService(apiClient);
final ExamService examService = ExamService(apiClient);
final UserService userService = UserService(apiClient);
final AnalyticsService analyticsService = AnalyticsService(apiClient);
final ReportService reportService = ReportService(apiClient);

final NotificationService notificationService = NotificationService(apiClient);
final GradingService gradingService = GradingService(apiClient);
final ProctoringService proctoringService = ProctoringService(apiClient);

final AdminAttemptService adminAttemptService = AdminAttemptService(apiClient);
