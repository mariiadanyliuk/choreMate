import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';

import 'package:sentry_flutter/sentry_flutter.dart';

import 'bloc/auth_cubit.dart';
import 'core/config/app_config.dart';
import 'bloc/profile_cubit.dart';
import 'bloc/tasks_cubit.dart';
import 'features/auth/login_screen.dart';
import 'repositories/auth_repository.dart';
import 'repositories/category_repository.dart';
import 'repositories/household_repository.dart';
import 'repositories/preferences_repository.dart';
import 'repositories/storage_repository.dart';
import 'repositories/task_repository.dart';

/// Loads the Inter weights used on the auth screens before the first frame.
///
/// `google_fonts` fetches fonts at runtime. Without this, the first frames use
/// the fallback font, whose metrics make the left brand-panel text look wider,
/// and it visibly reflows once Inter arrives. Awaiting the same weights up
/// front keeps the first paint stable on login and registration.
Future<void> _preloadAuthFonts() async {
  try {
    await GoogleFonts.pendingFonts(<TextStyle>[
      GoogleFonts.inter(fontWeight: FontWeight.w400),
      GoogleFonts.inter(fontWeight: FontWeight.w500),
      GoogleFonts.inter(fontWeight: FontWeight.w600),
      GoogleFonts.inter(fontWeight: FontWeight.w700),
    ]).timeout(const Duration(seconds: 3));
  } catch (_) {
    // Offline or blocked fetch — fall back to the runtime-loaded font.
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _preloadAuthFonts();

  appLog('Starting with ${AppConfig.describe()}');

  await SentryFlutter.init((options) {
    options.dsn = 'https://450b9d97873cea4f71e6080776215136@o4512378920173568.ingest.de.sentry.io/4512378952351824';
    // Errors from dev and prod builds are kept apart in Sentry.
    options.environment = AppConfig.environment.name;
  }, appRunner: () => runApp(const ChoreMateApp()));

  await FirebaseAnalytics.instance.logEvent(
    name: 'lab4_testing',
    parameters: {'platform': 'web', 'environment': AppConfig.environment.name},
  );
}

class ChoreMateApp extends StatelessWidget {
  const ChoreMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => AuthRepository()),
        RepositoryProvider<PreferencesRepository>(
          create: (_) => PreferencesRepository(),
        ),
        RepositoryProvider<HouseholdRepository>(
          create: (context) => FirestoreHouseholdRepository(
            authRepository: context.read<AuthRepository>(),
          ),
        ),
        RepositoryProvider<StorageRepository>(
          create: (_) => StorageRepository(),
        ),
        RepositoryProvider<TaskRepository>(
          create: (context) => TaskRepository(
            authRepository: context.read<AuthRepository>(),
            preferences: context.read<PreferencesRepository>(),
            households: context.read<HouseholdRepository>(),
          ),
        ),
        RepositoryProvider<CategoryRepository>(
          create: (context) => CategoryRepository(
            authRepository: context.read<AuthRepository>(),
            households: context.read<HouseholdRepository>(),
            preferences: context.read<PreferencesRepository>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(
            create: (context) => AuthCubit(context.read<AuthRepository>()),
          ),
          BlocProvider<ProfileCubit>(
            create: (context) => ProfileCubit(
              authRepository: context.read<AuthRepository>(),
              preferences: context.read<PreferencesRepository>(),
              storage: context.read<StorageRepository>(),
              households: context.read<HouseholdRepository>(),
            ),
          ),
          BlocProvider<TasksCubit>(
            create: (context) => TasksCubit(
              repository: context.read<TaskRepository>(),
              preferences: context.read<PreferencesRepository>(),
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          // Browser tab title: «choreMate (dev)» or «choreMate».
          title: AppConfig.appName,
          // «DEV» ribbon over every screen in the dev environment.
          builder: (BuildContext context, Widget? child) {
            final Widget app = child ?? const SizedBox.shrink();
            if (!AppConfig.showEnvBanner) return app;
            return Banner(
              message: AppConfig.environment.name.toUpperCase(),
              location: BannerLocation.bottomEnd,
              textDirection: TextDirection.ltr,
              layoutDirection: TextDirection.ltr,
              color: const Color(0xFF2E7D32),
              child: app,
            );
          },
          theme: ThemeData(
            fontFamily: 'SF Pro Display',
            scaffoldBackgroundColor: Colors.white,
          ),
          home: const LoginScreen(),
        ),
      ),
    );
  }

  // генерування помилки для sentry
  // @override
  // Widget build(BuildContext context) {
  //   return MaterialApp(
  //     debugShowCheckedModeBanner: false,
  //     title: 'choreMate',
  //     theme: ThemeData(
  //       fontFamily: 'SF Pro Display',
  //       scaffoldBackgroundColor: Colors.white,
  //     ),

  //     home: Scaffold(
  //       body: Center(
  //         child: ElevatedButton(
  //           onPressed: () async {
  //             // Генерація тестової помилки для Завдання 2
  //             try {
  //               throw Exception("Test Exception for Lab 4 Sentry Report");
  //             } catch (exception, stackTrace) {
  //               await Sentry.captureException(
  //                 exception,
  //                 stackTrace: stackTrace,
  //               );
  //             }
  //           },
  //           child: const Text('Згенерувати помилку'),
  //         ),
  //       ),
  //     ),
  //   );
  // }
}
