import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/common_widgets.dart'; // Ensure this contains AppTheme
import 'login_screen.dart';
import 'admin_user_list.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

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
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: const Text("Admin Dashboard", style: TextStyle(color: AppTheme.textMain)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.textMain),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Text(
              "Welcome, Admin", 
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textMain)
            ),
          ),
          
          // Menu Card
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.people, color: AppTheme.primary),
              ),
              title: const Text("Manage Users", style: TextStyle(color: AppTheme.textMain, fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right, color: AppTheme.textSub),
              onTap: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => AdminUserListScreen())
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}