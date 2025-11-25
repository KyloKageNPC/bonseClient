class ApiEndpoints {
  // Base URL
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://your-api-endpoint.com',
  );

  // Auth Endpoints
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  
  // User Endpoints
  static const String userProfile = '/users/me';
  static const String updateProfile = '/users/me';
  static const String demographics = '/users/me/demographics';
  
  // Provider Endpoints
  static const String providers = '/providers';
  static String providerById(String id) => '/providers/$id';
  static String providerAvailability(String id) => '/providers/$id/availability';
  
  // Appointment Endpoints
  static const String appointments = '/appointments';
  static String appointmentById(String id) => '/appointments/$id';
  static String cancelAppointment(String id) => '/appointments/$id/cancel';
  static String rescheduleAppointment(String id) => '/appointments/$id/reschedule';
  static const String upcomingAppointments = '/appointments/upcoming';
  static const String pastAppointments = '/appointments/past';
  
  // Booking Endpoints
  static const String bookAppointment = '/bookings';
  static const String availableSlots = '/bookings/available-slots';
  
  // Waiting Room Endpoints
  static String joinWaitingRoom(String appointmentId) => '/waiting-room/$appointmentId/join';
  static String leaveWaitingRoom(String appointmentId) => '/waiting-room/$appointmentId/leave';
  
  // Document Endpoints
  static const String documents = '/documents';
  static String uploadDocument = '/documents/upload';
  static String documentById(String id) => '/documents/$id';
  static String deleteDocument(String id) => '/documents/$id';
  
  // Task Endpoints
  static const String tasks = '/tasks';
  static String taskById(String id) => '/tasks/$id';
  static String completeTask(String id) => '/tasks/$id/complete';
  
  // Payment Endpoints
  static const String paymentIntent = '/payments/intent';
  static const String paymentHistory = '/payments/history';
  static String confirmPayment(String id) => '/payments/$id/confirm';
  
  // Content Endpoints
  static const String wellnessContent = '/content/wellness';
  static const String iecContent = '/content/iec';
  
  // Notification Endpoints
  static const String registerDevice = '/notifications/register';
  static const String notificationPreferences = '/notifications/preferences';
  
  // WebSocket Events
  static const String wsConnect = '/ws/connect';
  static const String wsWaitingRoom = 'waiting_room';
  static const String wsAppointmentUpdate = 'appointment_update';
  static const String wsNewMessage = 'new_message';
}
