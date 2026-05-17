import 'package:anywork_frontend/core/router/shell_scaffold.dart';
import 'package:anywork_frontend/pages/change_password.dart';
import 'package:anywork_frontend/pages/chat_list_page.dart';
import 'package:anywork_frontend/pages/chat_page.dart';
import 'package:anywork_frontend/pages/edit_profile.dart';
import 'package:anywork_frontend/pages/home.dart';
import 'package:anywork_frontend/pages/landing_page.dart';
import 'package:anywork_frontend/pages/my_task_page.dart';
import 'package:anywork_frontend/pages/post_task_page.dart';
import 'package:anywork_frontend/pages/profile.dart';
import 'package:anywork_frontend/pages/signin.dart';
import 'package:anywork_frontend/pages/signup.dart';
import 'package:anywork_frontend/pages/user_profile.dart';
import 'package:anywork_frontend/pages/verify_otp.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',

  /// 🔐 AUTH REDIRECT
  redirect: (context, state) {
    final auth = context.read<AuthProvider>();

    final loggedIn = auth.isLoggedIn;
    final isProtected =
        state.matchedLocation.startsWith('/home') ||
        state.matchedLocation.startsWith('/my-tasks') ||
        state.matchedLocation.startsWith('/chat') ||
        state.matchedLocation.startsWith('/profile');

    if (isProtected && !loggedIn) {
      return '/signin';
    }

    return null;
  },

  routes: [
    /// 🔓 PUBLIC ROUTES (NO FOOTER)
    GoRoute(path: '/', builder: (context, state) => const LandingPage()),
    GoRoute(path: '/signin', builder: (context, state) => const Signin()),
    GoRoute(path: '/signup', builder: (context, state) => const Signup()),

    GoRoute(
      path: '/verify-otp',
      builder: (context, state) {
        final email = state.extra as String;
        return VerifyOtpPage(email: email);
      },
    ),

    /// 🔥 SHELL ROUTE (FOOTER WRAPPER)
    ShellRoute(
      builder: (context, state, child) {
        return ShellScaffold(child: child);
      },
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const Home()),

        GoRoute(
          path: '/my-tasks',
          builder: (context, state) => const MyTasksPage(),
        ),

        GoRoute(
          path: '/chat',
          builder: (context, state) => const ChatListPage(),
        ),

        GoRoute(
          path: '/chat-room',
          builder: (context, state) {
            final extra = state.extra;
            Map<String, dynamic>? recipient;
            if (extra is Map) {
              recipient = Map<String, dynamic>.from(extra);
            } else if (extra is String) {
              // Raw ObjectId string — wrap as a minimal recipient
              recipient = <String, dynamic>{'recipient': {'_id': extra, 'name': 'User'}};
            }
            return ChatPage(recipient: recipient);
          },
        ),

        GoRoute(
          path: '/user-profile',
          builder: (context, state) {
            final user = state.extra as Map<String, dynamic>;
            return UserProfilePage(user: user);
          },
        ),

        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfilePage(),
        ),

        GoRoute(
          path: '/post-task',
          builder: (context, state) => const PostTaskPage(),
        ),

        GoRoute(
          path: '/edit-profile',
          builder: (context, state) => const EditProfilePage(),
        ),

        GoRoute(
          path: '/change-password',
          builder: (context, state) => const ChangePasswordPage(),
        ),
      ],
    ),
  ],
);
