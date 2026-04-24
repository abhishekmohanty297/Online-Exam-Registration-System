import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';

class FacultyDashboard extends StatefulWidget {
  const FacultyDashboard({super.key});

  @override
  State<FacultyDashboard> createState() => _FacultyDashboardState();
}

class _FacultyDashboardState extends State<FacultyDashboard> {
  late Future<List<dynamic>> _registrations;

  @override
  void initState() {
    super.initState();
    _registrations = ApiService.getFacultyRegistrations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: const Text("Faculty Dashboard", style: TextStyle(color: AppTheme.textMain)),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _registrations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: AppTheme.danger)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyState(
              icon: Icons.list_alt,
              title: "No Registrations",
              subtitle: "No student registrations found.",
            );
          }

          final data = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemCount: data.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = data[index];
              final studentName = item['student_detail']?['username'] ?? "Unknown";
              final examSubject = item['exam_detail']?['subject_name'] ?? "Unknown";
              final status = item['status'] ?? 'pending';

              return Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            studentName,
                            style: const TextStyle(
                                fontSize: 18, 
                                fontWeight: FontWeight.bold, 
                                color: AppTheme.textMain),
                          ),
                          StatusBadge(status),
                        ],
                      ),
                      const Divider(color: Colors.white10),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.book, size: 16, color: AppTheme.textSub),
                          const SizedBox(width: 8),
                          Text("Exam: $examSubject", 
                               style: const TextStyle(color: AppTheme.textSub)),
                        ],
                      ),
                    ],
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