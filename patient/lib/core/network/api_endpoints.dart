class ApiEndpoints {
  static const String baseUrl = 'https://bmnconnectsbackend-production-6820.up.railway.app';
  static const String initiateLogin = '$baseUrl/api/portal/initiate-login';
  static const String verifyOtp = '$baseUrl/api/portal/verify-otp';
  static const String myDoctors = '$baseUrl/api/portal/my-doctors';
  static const String nextSession = '$baseUrl/api/portal/sessions/next';
  static const String sessions = '$baseUrl/api/portal/sessions';
  static const String profile = '$baseUrl/api/portal/profile';
  static const String moodOptions = '$baseUrl/api/portal/mood-options';
  static const String checkIn = '$baseUrl/api/portal/check-in';
  static const String checkInHistory = '$baseUrl/api/portal/check-in/history';
  static const String prepareInputs = '$baseUrl/api/portal/prepare-inputs';
  static const String prepareSessions = '$baseUrl/api/portal/prepare-sessions';
  static const String latestAppointment = '$baseUrl/api/portal/sessions/latest/appointment';
  static const String notifications = '$baseUrl/api/portal/notifications';
  static const String markNotificationsRead = '$baseUrl/api/portal/notifications/read-all';
  static const String contacts = '$baseUrl/api/communication/contacts';
  static const String unreadCount = '$baseUrl/api/communication/unread-count';
  static String history(String contactId) => '$baseUrl/api/communication/history/$contactId';
  static const String sendMessage = '$baseUrl/api/communication/send';
  static String markRead(String contactId) => '$baseUrl/api/communication/mark-read/$contactId';
  static const String myTasks = '$baseUrl/api/portal/my-task';
}

