import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'models/quiz_result.dart';
import 'pages/admin/add_category_page.dart';
import 'pages/admin/add_question_page.dart';
import 'pages/admin/add_quiz_page.dart';
import 'pages/admin/admin_shell.dart';
import 'pages/admin/manual_grading_page.dart';
import 'pages/admin/proctoring_events_page.dart';
import 'pages/admin/user_management_page.dart';
import 'pages/admin/exam_attempts_page.dart';
import 'pages/admin/reports_page.dart';
import 'pages/admin/notification_broadcast_page.dart';
import 'pages/admin/update_question_page.dart';
import 'pages/admin/update_quiz_page.dart';
import 'pages/admin/view_categories_page.dart';
import 'pages/admin/view_questions_page.dart';
import 'pages/admin/view_quizzes_page.dart';
import 'pages/admin/welcome_page.dart';
import 'pages/home_page.dart';
import 'pages/auth/account_recovery_page.dart';
import 'pages/login_page.dart';
import 'pages/profile_page.dart';
import 'pages/signup_page.dart';
import 'pages/user/instructions_page.dart';
import 'pages/user/student_history_page.dart';
import 'pages/user/notifications_page.dart';
import 'pages/user/load_quiz_page.dart';
import 'pages/user/result_page.dart';
import 'pages/user/start_quiz_page.dart';
import 'pages/user/user_shell.dart';
import 'services/locator.dart';

int _int(GoRouterState s, String name) => int.tryParse(s.pathParameters[name] ?? '') ?? 0;

/// Replaces AdminGuard / NormalGuard.
/// (In the Angular project both guards were never active: one threw
/// 'Method not implemented', the other was commented out of the routes.
/// Here they work as their code clearly intended.)
String? _redirect(BuildContext context, GoRouterState state) {
  final path = state.uri.path;
  final loggedIn = authService.isLoggedIn;
  final role = authService.role;

  if (path.startsWith('/admin')) {
    if (!loggedIn || role != 'ADMIN') return '/login';
  } else if (path.startsWith('/user-dashboard') || path.startsWith('/start') || path == '/result') {
    if (!loggedIn) return '/login';
    if (role != 'Normal') return role == 'ADMIN' ? '/admin' : '/login';
  }
  return null;
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  refreshListenable: authService, // re-run redirect on login / logout
  redirect: _redirect,
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupPage()),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/account-security', builder: (context, state) => const AccountRecoveryPage()),

    // ---- admin dashboard (sidebar + content) ----
    ShellRoute(
      builder: (context, state, child) => AdminShell(child: child),
      routes: [
        GoRoute(path: '/admin', builder: (context, state) => const WelcomePage()),
        GoRoute(path: '/admin/manual-grading', builder: (context, state) => const ManualGradingPage()),
        GoRoute(path: '/admin/proctoring-events', builder: (context, state) => const ProctoringEventsPage()),
        GoRoute(path: '/admin/users', builder: (context, state) => const UserManagementPage()),
        GoRoute(path: '/admin/exam-attempts', builder: (context, state) => const ExamAttemptsPage()),
        GoRoute(path: '/admin/reports', builder: (context, state) => const ReportsPage()),
        GoRoute(path: '/admin/notifications', builder: (context, state) => const NotificationBroadcastPage()),
        GoRoute(path: '/admin/profile', builder: (context, state) => const ProfilePage()),
        GoRoute(path: '/admin/categories', builder: (context, state) => const ViewCategoriesPage()),
        GoRoute(path: '/admin/add-categories', builder: (context, state) => const AddCategoryPage()),
        GoRoute(path: '/admin/view-quizes', builder: (context, state) => const ViewQuizzesPage()),
        GoRoute(path: '/admin/add-quiz', builder: (context, state) => const AddQuizPage()),
        GoRoute(
          path: '/admin/quiz/:qid',
          builder: (context, state) {
            final qid = _int(state, 'qid');
            return UpdateQuizPage(key: ValueKey('uq-$qid'), qid: qid);
          },
        ),
        GoRoute(
          path: '/admin/view-question/:qid/:qtitle',
          builder: (context, state) {
            final qid = _int(state, 'qid');
            return ViewQuestionsPage(
              key: ValueKey('vq-$qid'),
              qid: qid,
              qtitle: state.pathParameters['qtitle'] ?? '',
            );
          },
        ),
        GoRoute(
          path: '/admin/add-question/:qid/:qtitle',
          builder: (context, state) {
            final qid = _int(state, 'qid');
            return AddQuestionPage(
              key: ValueKey('aq-$qid'),
              qid: qid,
              qtitle: state.pathParameters['qtitle'] ?? '',
            );
          },
        ),
        GoRoute(
          path: '/admin/question/:quesid',
          builder: (context, state) {
            final id = _int(state, 'quesid');
            return UpdateQuestionPage(key: ValueKey('uqq-$id'), quesid: id);
          },
        ),
      ],
    ),

    // ---- user dashboard (categories sidebar + quiz list / instructions) ----
    ShellRoute(
      builder: (context, state, child) => UserShell(child: child),
      routes: [
        GoRoute(path: '/user-dashboard/history', builder: (context, state) => const StudentHistoryPage()),
        GoRoute(path: '/user-dashboard/notifications', builder: (context, state) => const NotificationsPage()),
        GoRoute(
          path: '/user-dashboard/instruction/:qid',
          builder: (context, state) {
            final qid = _int(state, 'qid');
            return InstructionsPage(key: ValueKey('ins-$qid'), qid: qid);
          },
        ),
        GoRoute(
          path: '/user-dashboard/:cid',
          builder: (context, state) {
            final cid = _int(state, 'cid');
            return LoadQuizPage(key: ValueKey('lq-$cid'), cid: cid);
          },
        ),
      ],
    ),

    // ---- exam + result (full screen) ----
    GoRoute(
      path: '/start/:qid',
      builder: (context, state) => StartQuizPage(key: ValueKey('start-${state.pathParameters['qid']}'), qid: _int(state, 'qid')),
    ),
    GoRoute(
      path: '/result',
      builder: (context, state) => ResultPage(result: state.extra is QuizResult ? state.extra as QuizResult : null),
    ),
  ],
);
