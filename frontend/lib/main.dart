import 'package:exam_registration/screens/login_screen.dart';
import 'package:exam_registration/screens/notifications_screen.dart';
import 'package:exam_registration/screens/student_dashboard.dart';
import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'widgets/common_widgets.dart';

void main() {
  runApp(const ExamRegApp());
}

class ExamRegApp extends StatelessWidget {
  const ExamRegApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ExamReg',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      
      // 1. REMOVE 'home:'
      // 2. ADD 'initialRoute'
      initialRoute: '/', 
      
      routes: {
        // 3. Set the '/' route to your SplashScreen
        '/': (context) => const SplashScreen(), 
        '/login': (context) => const LoginScreen(),
        '/notifications': (context) => const NotificationsScreen(), 
        

        '/student_dashboard': (context) => const StudentDashboard(),
      },
    );
  }
}
