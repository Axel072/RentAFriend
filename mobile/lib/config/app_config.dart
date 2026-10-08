class AppConfig {
  static const coreUrl = String.fromEnvironment(
    'CORE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );
  static const profilesUrl = String.fromEnvironment(
    'PROFILES_URL',
    defaultValue: 'http://10.0.2.2:8081',
  );
}
