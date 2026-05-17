class ApiEndpoints {
  static const String baseUrl = "https://anywork-backend-1.onrender.com";

  // Auth
  static const String signup = "/api/auth/signup";
  static const String verify = "/api/auth/verify";
  static const String login = "/api/auth/login";

  // Tasks
  static const String tasks = "/api/tasks";
  static const String categories = "/api/tasks/categories";
  static const String myPosted = "/api/tasks/my-posted";
  static const String myTasks = "/api/tasks/my-tasks";

  // FIXED TASK ROUTES
  static String taskById(String id) => '/api/tasks/$id';
  static String applyForTask(String id) => '/api/tasks/$id/apply';
  static String assignTask(String id) => '/api/tasks/$id/assign';
  static String completeTask(String id) => '/api/tasks/$id/complete';
  static String rateWorker(String id) => '/api/tasks/$id/rate';
  static String taskApplicants(String id) => '/api/tasks/$id/applicants';

  // Profile
  static const String editProfile = "/api/edit/edit-profile";
  static const String changePassword = "/api/edit/change-password";
  static const String me = "/api/edit/me";

  // Chat
  static const String conversations = "/api/chat/conversations";
  static String conversationWithUser(String userId) => "/api/chat/conversations/$userId";
  static String messages(String conversationId) => "/api/chat/conversations/$conversationId/messages";
  static const String unreadCount = "/api/chat/unread";
}
