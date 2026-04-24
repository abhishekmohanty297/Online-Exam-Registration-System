import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';

class AdminUserListScreen extends StatelessWidget {
  const AdminUserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: const Text("Registered Users", style: TextStyle(color: AppTheme.textMain)),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.get('/auth/users/'), 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          } else if (snapshot.hasError) {
            return Center(
                child: Text("Error: ${snapshot.error}", 
                style: const TextStyle(color: AppTheme.danger)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyState(
              icon: Icons.people_outline,
              title: "No Users Found",
              subtitle: "There are currently no registered users.",
            );
          }

          final users = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final user = users[index];
              return Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primary.withOpacity(0.2),
                    child: Text(
                      user['username'][0].toUpperCase(),
                      style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    user['username'],
                    style: const TextStyle(color: AppTheme.textMain, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Role: ${user['role']} | Email: ${user['email']}",
                    style: const TextStyle(color: AppTheme.textSub),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}