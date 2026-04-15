import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/profile_setup_screen.dart';
import 'features/home/screens/main_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'core/audit/audit_log_navigator_observer.dart';
import 'core/audit/audit_log_service.dart';
import 'core/network/api_client.dart';
import 'features/history/repositories/history_repository.dart';
import 'features/history/bloc/history_bloc.dart';
import 'features/history/bloc/history_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuditLogService().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepository(),
        ),
        RepositoryProvider<HistoryRepository>(
          create: (_) => HistoryRepository(apiClient: ApiClient()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider<HistoryBloc>(
            create: (context) => HistoryBloc(
              repository: context.read<HistoryRepository>(),
            )..add(LoadHistoryData()),
          ),
        ],
        child: MaterialApp(
          title: 'TingTing',
          debugShowCheckedModeBanner: false,
          theme: TingTingTheme.lightTheme,
          navigatorObservers: [
            AuditLogNavigatorObserver(),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('vi', 'VN'),
            Locale('en', 'US'),
          ],
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/login': (context) => const LoginScreen(),
            '/profile_setup': (context) => const ProfileSetupScreen(),
            '/dashboard': (context) => const MainLayout(),
          },
        ),
      ),
    );
  }
}
