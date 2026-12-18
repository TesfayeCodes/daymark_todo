
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/todo_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/edit_task_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      create: (_) => TodoProvider(),
      child: const DaymarkApp(),
    ),
  );
}

class DaymarkApp extends StatelessWidget {
  const DaymarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoProvider>(
      builder: (context, todoProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Daymark',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: todoProvider.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          initialRoute: '/',
          onGenerateRoute: (settings) {
            final uri = Uri.parse(settings.name ?? '/');

            if (uri.path == '/') {
              return MaterialPageRoute(
                builder: (_) => const HomeScreen(),
                settings: settings,
              );
            }

            if (uri.path == '/todo/new') {
              return MaterialPageRoute(
                builder: (_) => const EditTaskScreen(),
                settings: settings,
              );
            }

            if (uri.pathSegments.length == 2 &&
                uri.pathSegments[0] == 'todo' &&
                uri.pathSegments[1].isNotEmpty) {
              return MaterialPageRoute(
                builder: (_) => const EditTaskScreen(),
                settings: settings,
              );
            }

            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(
                  child: Text(
                    'Page not found',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              settings: settings,
            );
          },
        );
      },
    );
  }
}
