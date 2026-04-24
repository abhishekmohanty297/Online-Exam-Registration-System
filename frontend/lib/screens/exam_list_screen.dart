import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';

class ExamListScreen extends StatefulWidget {
  final int? courseId;
  final String? courseTitle;

  const ExamListScreen({super.key, this.courseId, this.courseTitle});

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  List<ExamModel> _exams = [];
  bool _loading = true;
  String? _error;
  String _role = 'student';
  final Set<int> _registering = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      _role = (await AuthService.getRole()) ?? 'student';
      final data = await ApiService.getExams(courseId: widget.courseId);
      setState(() => _exams = data.map((e) => ExamModel.fromJson(e)).toList());
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        if (mounted) {
          showSnack(context, "Session expired. Please login again.", error: true);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
        }
      } else {
        setState(() => _error = e.message);
      }
    } catch (e) {
      setState(() => _error = 'Network error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register(ExamModel exam) async {
    setState(() => _registering.add(exam.id));
    try {
      await ApiService.registerForExam(exam.id);
      showSnack(context, "Registration successful!");
    } on ApiException catch (e) {
      if (e.statusCode == 400) {
        showSnack(context, "You are already registered for this exam.", error: true);
      } else {
        showSnack(context, "Registration failed: ${e.message}", error: true);
      }
    } catch (e) {
      if (mounted) showSnack(context, "An error occurred", error: true);
    } finally {
      if (mounted) setState(() => _registering.remove(exam.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: Text(widget.courseTitle ?? 'All Exams', style: const TextStyle(color: AppTheme.textMain)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, style: const TextStyle(color: AppTheme.danger)),
                      TextButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                )
              : _exams.isEmpty
                  ? const EmptyState(
                      icon: Icons.assignment_outlined,
                      title: 'No Exams Found',
                      subtitle: 'Exams for this course will appear here.',
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _exams.length,
                        itemBuilder: (_, i) => _ExamCard(
                          exam: _exams[i],
                          isStudent: _role.toLowerCase().trim() == 'student',
                          isRegistering: _registering.contains(_exams[i].id),
                          onRegister: () => _register(_exams[i]),
                        ),
                      ),
                    ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ExamModel exam;
  final bool isStudent;
  final bool isRegistering;
  final VoidCallback onRegister;

  const _ExamCard({
    required this.exam,
    required this.isStudent,
    required this.isRegistering,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(exam.subjectCode,
                      style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
                const Spacer(),
                Text('${exam.duration} min',
                    style: const TextStyle(color: AppTheme.textSub, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            Text(exam.subjectName,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textMain)),
            const SizedBox(height: 12),
            InfoRow(icon: Icons.book_outlined, label: 'Course', value: exam.courseTitle),
            InfoRow(icon: Icons.calendar_today, label: 'Date', value: exam.examDate),
            InfoRow(icon: Icons.access_time, label: 'Time', value: exam.examTime),
            InfoRow(icon: Icons.location_on_outlined, label: 'Venue', value: exam.venue),
            if (isStudent) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isRegistering ? null : onRegister,
                  icon: isRegistering
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.how_to_reg, size: 18),
                  label: Text(isRegistering ? 'Registering...' : 'Register for Exam'),
                ),
              ),
            ],
          ],
        ),
      );
}