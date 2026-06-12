import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/navigation_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_bloc/auth_state.dart';
import 'features/auth/presentation/pages/splash_screen.dart';
import 'features/auth/presentation/bloc/therapist_bloc/therapist_bloc.dart';
import 'features/home/presentation/bloc/session_bloc/session_bloc.dart';
import 'features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'features/home/presentation/bloc/mood_bloc/mood_bloc.dart';
import 'features/home/presentation/bloc/checkin_bloc/checkin_bloc.dart';
import 'features/home/presentation/bloc/history_bloc/history_bloc.dart';
import 'features/auth/data/services/auth_api_service.dart';
import 'features/main/presentation/main_screen.dart';
import 'features/sessions/presentation/bloc/sessions_bloc.dart';
import 'features/notification/data/repositories/notification_repository.dart';
import 'features/notification/presentation/bloc/notification_bloc.dart';
import 'features/messages/presentation/bloc/contacts_bloc.dart';
import 'features/messages/presentation/bloc/contacts_event.dart';
import 'features/task/presentation/bloc/task_bloc.dart';
import 'features/task/presentation/bloc/task_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await LocalStorageService.init();
  } catch (_) {
    // Storage init failed — app will treat user as unauthenticated
  }
  final apiService = AuthApiService();
  runApp(MyApp(apiService: apiService));
}

class MyApp extends StatelessWidget {
  final AuthApiService apiService;

  const MyApp({super.key, required this.apiService});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<TherapistBloc>(
          create: (context) => TherapistBloc(),
        ),
        BlocProvider<SessionBloc>(
          create: (context) => SessionBloc(),
        ),
        BlocProvider<ProfileBloc>(
          create: (context) => ProfileBloc(),
        ),
        BlocProvider<MoodBloc>(
          create: (context) => MoodBloc(),
        ),
        BlocProvider<CheckInBloc>(
          create: (context) => CheckInBloc(),
        ),
        BlocProvider<HistoryBloc>(
          create: (context) => HistoryBloc(apiService),
        ),
        BlocProvider<SessionsBloc>(
          create: (context) => SessionsBloc(apiService: apiService),
        ),
        BlocProvider<NotificationBloc>(
          create: (context) => NotificationBloc(NotificationRepository()),
        ),
        BlocProvider<ContactsBloc>(
          create: (context) => ContactsBloc(apiService: apiService)..add(FetchContactsEvent()),
        ),
        BlocProvider<TaskBloc>(
          create: (context) => TaskBloc()..add(FetchTasksEvent()),
        ),
      ],
      child: MaterialApp(
        navigatorKey: NavigationService.navigatorKey,
        title: 'BMN Connects',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthenticatedState) {
          return const MainScreen();
        }
        if (state is UnauthenticatedState) {
          return const SplashScreen();
        }
        // AuthInitialState or AuthLoadingState — show loading spinner
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
