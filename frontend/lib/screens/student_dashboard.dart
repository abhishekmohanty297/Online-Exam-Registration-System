import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/common_widgets.dart'; // Ensure this contains AppTheme
import 'course_list_screen.dart';
import 'exam_list_screen.dart';
import 'my_registrations_screen.dart';
import 'hall_ticket_screen.dart';
import 'login_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  String _userName = "Student";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final user = await AuthService.getCurrentUser();
    if (user != null && mounted) {
      setState(() {
        _userName = user['username'] ?? "Student";
      });
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Logout', style: TextStyle(color: AppTheme.textMain)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(color: AppTheme.textSub)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout', style: TextStyle(color: AppTheme.danger))),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.primary.withOpacity(0.2),
            child: const Icon(Icons.person, size: 35, color: AppTheme.primary),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Welcome back,", style: TextStyle(fontSize: 14, color: AppTheme.textSub)),
              Text(_userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: const Text("Student Dashboard", style: TextStyle(color: AppTheme.textMain)),
        iconTheme: const IconThemeData(color: AppTheme.textMain),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: AppTheme.textMain),
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.textMain),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildProfileHeader(),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _DashboardTile(
                  title: 'Courses',
                  icon: Icons.book,
                  color: AppTheme.primary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CourseListScreen())),
                ),
                _DashboardTile(
                  title: 'Exams',
                  icon: Icons.assignment,
                  color: AppTheme.success,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamListScreen())),
                ),
                _DashboardTile(
                  title: 'My Registrations',
                  icon: Icons.how_to_reg,
                  color: AppTheme.warning,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyRegistrationsScreen())),
                ),
                _DashboardTile(
                  title: 'Hall Tickets',
                  icon: Icons.confirmation_number,
                  color: Colors.purple,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HallTicketScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DashboardTile({required this.title, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
          ],
        ),
      ),
    );
  }
}