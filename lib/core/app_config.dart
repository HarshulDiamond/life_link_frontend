/// Abstract class for base configuration.
/// This ensures that any environment-specific configuration
/// will have the required properties.
abstract class BaseConfig {
  String get apiUrl;
// You can add other environment-specific variables here,
// e.g., String get apiKey;
}

/// Development-specific configuration.
class DevConfig implements BaseConfig {
  @override
  String get apiUrl => 'https://9lifkvuv42.execute-api.ap-south-1.amazonaws.com/default/v1/api';
  // String get apiUrl => 'http://localhost:8000/v1/api';
}

/// Production-specific configuration.
class ProdConfig implements BaseConfig {
  @override
  String get apiUrl => 'https://bi4ma7ii0h.execute-api.ap-south-1.amazonaws.com/default/v1/api';
}

class AppConfig {
  // Private constructor
  AppConfig._();

  static late final BaseConfig _config;


  static void initialize() {

    const String environment = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'dev', // Default to 'dev' if not provided
    );

    switch (environment) {
      case 'prod':
        _config = ProdConfig();
        break;
      case 'dev':
      default:
        _config = DevConfig();
        break;
    }
  }

  /// Provides access to the current configuration.
  static BaseConfig get config => _config;
}
