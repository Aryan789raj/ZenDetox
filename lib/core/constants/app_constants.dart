class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String emailVerification = '/email-verification';
  static const String dashboard = '/dashboard';
  static const String habits = '/habits';
  static const String habitDetail = '/habit-detail';
  static const String focus = '/focus';
  static const String blocking = '/blocking';
  static const String analytics = '/analytics';
  static const String premium = '/premium';
  static const String settings = '/settings';
  static const String social = '/social';
  static const String permissionSetup = '/permission-setup';
  static const String appSelector = '/app-selector';
}

class AppStrings {
  static const String appName = 'Dopamine Reset';
  static const String tagline = 'Reclaim your focus. Own your day.';

  // Onboarding
  static const String onboarding1Title = 'Break Free From\nDopamine Loops';
  static const String onboarding1Subtitle =
      'Your brain is being hijacked by infinite scroll. It\'s time to take back control.';
  static const String onboarding2Title = 'Build Habits That\nActually Stick';
  static const String onboarding2Subtitle =
      'Science-backed streaks and a live Dopamine Score keep you accountable every single day.';
  static const String onboarding3Title = 'Block. Focus.\nWin.';
  static const String onboarding3Subtitle =
      'Lock distracting apps, enter deep focus, and watch your score climb to 100.';

  // Categories
  static const List<String> habitCategories = [
    'Health',
    'Study',
    'Digital Detox',
    'Mindfulness',
    'Fitness',
    'Social',
    'Finance',
    'Custom',
  ];

  // Goals
  static const List<String> userGoals = [
    'Reduce screen time',
    'Build better habits',
    'Study & focus more',
    'Stop social media addiction',
    'Better sleep',
    'Mental wellness',
  ];
}

class AppDimensions {
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 28.0;
  static const double radiusCircle = 100.0;

  static const double iconS = 16.0;
  static const double iconM = 20.0;
  static const double iconL = 24.0;
  static const double iconXL = 32.0;

  static const double buttonHeight = 56.0;
  static const double cardMinHeight = 80.0;
  static const double navBarHeight = 72.0;
}
