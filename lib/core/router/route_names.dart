class RouteNames {
  // Auth
  static const String landing = '/';
  static const String signin = '/signin';
  static const String signup = '/signup';
  static const String verifyOtp = '/verify-otp';

  // Main
  static const String home = '/home';
  static const String postTask = '/post-task';
  static const String taskDetail = '/task/:taskId'; // dynamic
  static const String chat = '/chat';
  static const String chatRoom = '/chat/:conversationId'; // dynamic

  // Profile
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String settings = '/settings';
}
