import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'view_models/auth_view_model.dart';
import 'view_models/todo_view_model.dart';
import 'view_models/theme_view_model.dart';
import 'views/auth/login_view.dart';
import 'views/auth/splash_view.dart';
import 'views/todo/todo_list_view.dart';
import 'persistence/todo_persistence.dart';
import 'services/notification_service.dart';
import 'services/cloud_sync_service.dart';
import 'repositories/todo_repository.dart';
import 'repositories/auth_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Persistence (Hive)
  final persistence = TodoPersistence();
  await persistence.init();

  // Initialize Services
  final notificationService = NotificationService();
  await notificationService.init();
  final cloudSyncService = CloudSyncService();

  // Initialize Repositories
  final todoRepository = TodoRepository(persistence);
  final authRepository = AuthRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider(create: (_) => AuthViewModel(authRepository)),
        ChangeNotifierProvider(
          create: (_) => TodoViewModel(todoRepository, notificationService)..loadTodos(),
        ),
        Provider.value(value: notificationService),
        Provider.value(value: cloudSyncService),
      ],
      child: const TodoApp(),
    ),
  );
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeViewModel = Provider.of<ThemeViewModel>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TodoPro Flutter',
      themeMode: themeViewModel.themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      initialRoute: '/', // Set Splash as initial route
      routes: {
        '/': (context) => const SplashView(),
        '/login': (context) => const LoginView(),
        '/todo': (context) => const TodoListView(),
      },
    );
  }
}
