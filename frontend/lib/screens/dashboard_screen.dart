import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'course_list_screen.dart';
import 'exam_list_screen.dart';
import 'my_registrations_screen.dart';
import 'hall_ticket_screen.dart';
import 'notifications_screen.dart';
import 'admin_registrations_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  UserModel? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final data = await AuthService.getCachedUser();
    if (data != null && mounted) {
      setState(() {
        _user = UserModel.fromJson(data);
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.primary)));

    final isAdmin = _user?.role == 'admin';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Dashboard', style: TextStyle(color: AppTheme.textMain)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: AppTheme.textMain),
            onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.textMain), 
            onPressed: _logout
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppTheme.primary.withOpacity(0.2),
                    child: Text(
                      (_user?.username ?? 'U')[0].toUpperCase(),
                      style: const TextStyle(fontSize: 24, color: AppTheme.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome, ${_user?.username ?? ''}!',
                            style: const TextStyle(color: AppTheme.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isAdmin ? 'Administrator' : 'Student',
                            style: const TextStyle(color: AppTheme.primary, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('Quick Access',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textSub)),
            const SizedBox(height: 12),

            // Grid of nav tiles
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _NavTile(
                  icon: Icons.book_outlined,
                  label: 'Courses',
                  color: Colors.indigo,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CourseListScreen())),
                ),
                _NavTile(
                  icon: Icons.assignment_outlined,
                  label: 'Exams',
                  color: AppTheme.success,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ExamListScreen())),
                ),
                if (!isAdmin) ...[
                  _NavTile(
                    icon: Icons.how_to_reg_outlined,
                    label: 'My Registrations',
                    color: AppTheme.warning,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MyRegistrationsScreen())),
                  ),
                  _NavTile(
                    icon: Icons.confirmation_num_outlined,
                    label: 'Hall Tickets',
                    color: Colors.purple,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const HallTicketScreen())),
                  ),
                ],
                if (isAdmin)
                  _NavTile(
                    icon: Icons.admin_panel_settings_outlined,
                    label: 'Manage Registrations',
                    color: AppTheme.danger,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AdminRegistrationsScreen())),
                  ),
                _NavTile(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  color: AppTheme.primary,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textMain),
                ),
              ],
            ),
          ),
        ),
      );
}