import 'package:ecotrack/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'controller/worker_task_controller.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyD06FCHhTa6rbtA7Ki9mRWWZt0QZpD5yvc",
      appId: "1:246315210121:android:c8c287be9ce01de7ff3d58",
      messagingSenderId: "246315210121",
      projectId: "ecotrack2-62b37",
      storageBucket: "ecotrack2-62b37.firebasestorage.app",
    ),
  );

  // 🟢 Wrap the app with MultiProvider to register controllers
  runApp(
    MultiProvider(
      providers: [
        // Register the Worker Task Controller
        ChangeNotifierProvider(create: (context) => WorkerTaskController()),

        // Add other global controllers here if you have them, e.g., AuthController
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, screenType) {
        return const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: LoginScreen(),
        );
      },
    );
  }
}
