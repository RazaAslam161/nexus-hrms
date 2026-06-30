/// Application-wide constants.
class AppConstants {
  AppConstants._();

  // ── App Info ──
  static const String appName = 'NEXUS HRMS';
  static const String companyName = 'Meta Labs Tech';
  static const String companyTagline = 'Intelligent Tech for Tomorrow';
  static const String companyEmail = 'info@metalabstech.com';
  static const String companyWebsite = 'https://metalabstech.com';
  static const String companyPhone = '+92 337 9649228';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // ── HR Policy ──
  /// Annual paid-leave entitlement (days). Centralized here so the dashboard
  /// balance is no longer a magic number scattered in the UI.
  static const int annualLeaveEntitlement = 20;

  // ── Company working hours (used by the attendance monitor) ──
  /// Official start of the working day (24h). Default 10:00 AM.
  static const int workStartHour = 10;
  static const int workStartMinute = 0;

  /// Official end of the working day (24h). Default 5:00 PM.
  static const int workEndHour = 17;
  static const int workEndMinute = 0;

  /// Minutes after the start time before a check-in counts as "late".
  static const int lateGraceMinutes = 10;

  /// Human-readable working hours, e.g. "10:00 AM – 5:00 PM".
  static String get workingHoursLabel => '10:00 AM – 5:00 PM';

  // ── Animation Durations ──
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration animPageTransition = Duration(milliseconds: 350);

  // ── Spacing ──
  static const double spacingXS = 4;
  static const double spacingSM = 8;
  static const double spacingMD = 16;
  static const double spacingLG = 24;
  static const double spacingXL = 32;
  static const double spacingXXL = 48;

  // ── Border Radius ──
  static const double radiusSM = 8;
  static const double radiusMD = 12;
  static const double radiusLG = 16;
  static const double radiusXL = 20;
  static const double radiusFull = 100;

  // ── Content Padding ──
  static const double screenPadding = 20;
  static const double cardPadding = 16;

  // ── Firestore Collections ──
  static const String usersCollection = 'users';
  static const String attendanceCollection = 'attendance';
  static const String leaveCollection = 'leaves';
  static const String employeesCollection = 'employees';
  static const String departmentsCollection = 'departments';
  static const String notificationsCollection = 'notifications';

  // ── Date / Time Formats ──
  static const String dateFormat = 'dd MMM yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'dd MMM yyyy, hh:mm a';

  // ── Pagination ──
  static const int defaultPageSize = 20;
}
