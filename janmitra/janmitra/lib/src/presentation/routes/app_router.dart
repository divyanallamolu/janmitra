import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:janmitra_ai/src/presentation/screens/auth/auth_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/citizen/ai_processing_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/citizen/citizen_home_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/citizen/complaint_review_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/citizen/submit_complaint_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/common/language_selection_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/common/splash_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/common/settings_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/mp/mp_complaint_details_screen.dart';
import 'package:janmitra_ai/src/presentation/screens/mp/mp_dashboard_screen.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>(
  (Ref ref) {
    return GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/language',
          builder: (context, state) => const LanguageSelectionScreen(),
        ),
        GoRoute(
          path: '/auth',
          builder: (context, state) => const AuthScreen(),
        ),
        GoRoute(
          path: '/citizen',
          builder: (context, state) => const CitizenHomeScreen(),
        ),
        GoRoute(
          path: '/submit-issue',
          builder: (context, state) => const SubmitComplaintScreen(),
        ),
        GoRoute(
          path: '/citizen/review',
          builder: (context, state) => const ComplaintReviewScreen(),
        ),
        GoRoute(
          path: '/ai-processing',
          builder: (context, state) => const AiProcessingScreen(),
        ),
        GoRoute(
          path: '/mp',
          builder: (context, state) => const MpDashboardScreen(),
        ),
        GoRoute(
          path: '/mp/complaint/:id',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return MpComplaintDetailsScreen(complaintId: id);
          },
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    );
  },
);
