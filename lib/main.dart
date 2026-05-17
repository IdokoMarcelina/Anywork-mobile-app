import 'package:anywork_frontend/core/providers/auth_provider.dart';
import 'package:anywork_frontend/core/providers/task_provider.dart';
import 'package:anywork_frontend/core/providers/chat_provider.dart';
import 'package:anywork_frontend/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authProvider = AuthProvider();
  final chatProvider = ChatProvider();

  // 🔥 IMPORTANT: full initialization
  await authProvider.initializeAuth();
  
  if (authProvider.isLoggedIn) {
    await chatProvider.initSocket();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: chatProvider),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
