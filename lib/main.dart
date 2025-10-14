import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_link/app/theme.dart';
import 'package:life_link/core/di/service_locator.dart';
import 'package:life_link/core/services/storage_service.dart';
import 'package:life_link/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:life_link/features/home/presentation/pages/home_screen.dart';
import 'package:life_link/features/onboarding/presentation/pages/onboarding_screen.dart';

import 'core/app_config.dart';
import 'core/services/database_service/api_retrofit.dart';

import 'core/services/default_firebase_option.dart';
import 'core/services/firebase_service.dart';
import 'features/home/presentation/pages/bood_request/bloc/blood_request_bloc.dart';
import 'features/home/presentation/pages/donor_list_page.dart';
import 'features/location/location_bloc.dart';
import 'features/location/location_event.dart';

/// Entry point of the application.
Future<void> main() async {
  // Ensure Flutter bindings are initialized first.
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize the AppConfig based on the environment.
  AppConfig.initialize();

  // 2. Set up our service locator.
  await setupLocator();

  // // // 3. Initialize Firebase services
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  //
  // // 4. Initialize Firebase Cloud Messaging
  // await FirebaseApi().initNotifications();

  // Now it's safe to get services.
  final bool isLoggedIn = getIt<StorageService>().getToken() != null;
  runApp(BloodDonorApp(isLoggedIn: isLoggedIn));
}

class BloodDonorApp extends StatelessWidget {
  final bool isLoggedIn;

  const BloodDonorApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              AuthBloc(storageService: getIt(), apiClient: getIt<ApiClient>()),
        ),
        BlocProvider(
          create: (context) => LocationBloc()
            ..add(FetchLocation()), // Create and start fetching location
        ),
        BlocProvider(
            create: (context) => RequestsBloc(
                  httpClient: getIt<ApiClient>(),

                )..add(FetchNearbyRequests(true))),
      ],
      child: MaterialApp(
        title: 'LifeLink',
        theme: AppTheme.lightTheme, // Use your centralized theme
        debugShowCheckedModeBanner: false,
        home: isLoggedIn ? const HomeScreen() : const OnboardingScreen(),
      ),
    );
  }
}
