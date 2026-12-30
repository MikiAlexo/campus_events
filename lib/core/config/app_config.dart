/// Build flavours supported by Campus Events and Clubs.
enum AppFlavor {
  development,
  production,
}

/// Environment configuration injected at build/run time via --dart-define.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.scheduleApiBaseUrl,
    required this.geminiApiKey,
    required this.useFirebaseEmulators,
  });

  final AppFlavor flavor;
  final String scheduleApiBaseUrl;
  final String geminiApiKey;
  final bool useFirebaseEmulators;

  factory AppConfig.fromEnvironment() {
    const flavorName = String.fromEnvironment(
      'APP_FLAVOR',
      defaultValue: 'development',
    );
    const flavor = flavorName == 'production'
        ? AppFlavor.production
        : AppFlavor.development;

    const defaultDevUrl = 'http://10.0.2.2:3000';
    const defaultProdUrl = 'https://api.campusevents.example.com';

    const apiOverride = String.fromEnvironment('SCHEDULE_API_BASE_URL');
    const scheduleApiBaseUrl = apiOverride != ''
        ? apiOverride
        : (flavor == AppFlavor.production ? defaultProdUrl : defaultDevUrl);

    const geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

    return const AppConfig(
      flavor: flavor,
      scheduleApiBaseUrl: scheduleApiBaseUrl,
      geminiApiKey: geminiApiKey,
      useFirebaseEmulators: flavor == AppFlavor.development,
    );
  }
}
