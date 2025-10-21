import 'package:dio/dio.dart';
import 'package:life_link/core/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/database_service/api_retrofit.dart';
import '../app_config.dart';

// Example import for your Retrofit service
// import 'package:life_link/features/blood_requests/data/remote/api_service.dart';

final getIt = GetIt.instance;

/// Sets up the service locator for dependency injection.
/// This function now combines your SharedPreferences setup with the
/// environment-specific network configuration.
Future<void> setupLocator() async {
  // --- EXTERNAL / ASYNC ---
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  // --- CONFIG ---
  getIt.registerSingleton<BaseConfig>(AppConfig.config);

  // --- SERVICES ---
  getIt.registerSingleton<StorageService>(
    StorageService(prefs: getIt<SharedPreferences>()),
  );

  // --- NETWORK (Dio) ---
// --- NETWORK (Dio) ---
  getIt.registerSingleton<Dio>(
    Dio(
      BaseOptions(
        baseUrl: getIt<BaseConfig>().apiUrl,
        connectTimeout: const Duration(milliseconds: 15000),
        receiveTimeout: const Duration(milliseconds: 15000),
      ),
    )
      ..interceptors.add(LogInterceptor(responseBody: true, requestBody: true))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            // Endpoints that do NOT require Authorization
            const noAuthEndpoints = [
              '/users/register',
              '/users/send-otp',
              '/users/verify-otp',
              '/users/update-fcm-token',
            ];

            // If the request path is not in the excluded list, add the token
            final requiresAuth = !noAuthEndpoints.any((e) => options.path.contains(e));

            if (requiresAuth) {
              final storage = getIt<StorageService>();
              final token = await storage.getToken();

              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = token;
              }
            }

            return handler.next(options);
          },
        ),
      )

  );


  // --- API CLIENT (Retrofit) ---
  // ✅ 3. UNCOMMENT AND REGISTER your ApiClient. This is the direct fix.
  getIt.registerSingleton<ApiClient>(
    ApiClient(getIt<Dio>()),
  );
}
class GetIt {
  static final GetIt _instance = GetIt._internal();
  factory GetIt() => _instance;
  GetIt._internal();
  static GetIt get instance => _instance;

  final Map<Type, dynamic> _services = {};
  final Map<Type, Function> _serviceFactories = {};
  final Map<Type, List<Type>> _dependencies = {};
  final List<Type> _readyServices = [];

  void registerSingleton<T extends Object>(T service) {
    _services[T] = service;
    _readyServices.add(T);
  }

  void registerSingletonWithDependencies<T extends Object>(T Function() factory,
      {required List<Type> dependsOn}) {
    _serviceFactories[T] = factory;
    _dependencies[T] = dependsOn;
  }

  Future<void> registerSingletonAsync<T extends Object>(
      Future<T> Function() factory) async {
    final instance = await factory();
    _services[T] = instance;
    _readyServices.add(T);
  }

  T call<T extends Object>() {
    return get<T>();
  }

  T get<T extends Object>() {
    if (_services.containsKey(T)) {
      return _services[T] as T;
    }

    if (_serviceFactories.containsKey(T)) {
      final instance = _serviceFactories[T]!();
      _services[T] = instance;
      return instance;
    }

    throw Exception('Service of type $T not found');
  }


  Future<void> allReady() async {
    while (_dependencies.keys.any((type) => !_readyServices.contains(type))) {
      for (final type in _dependencies.keys) {
        if (!_readyServices.contains(type)) {
          final deps = _dependencies[type]!;
          if (deps.every((dep) => _readyServices.contains(dep))) {
            final instance = _serviceFactories[type]!();
            _services[type] = instance;
            _readyServices.add(type);
          }
        }
      }
      await Future.delayed(const Duration(milliseconds: 50));
    }
  }
}

