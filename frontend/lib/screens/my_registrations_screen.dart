import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../services/api_service.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';
import '../services/api_constants.dart';

class MyRegistrationsScreen extends StatefulWidget {
  const MyRegistrationsScreen({super.key});

  @override
  State<MyRegistrationsScreen> createState() => _MyRegistrationsScreenState();
}

class _MyRegistrationsScreenState extends State<MyRegistrationsScreen> {
  List<RegistrationModel> _regs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.get(ApiConstants.registrations);
      if (mounted) {
        setState(() => _regs = data.map((e) => RegistrationModel.fromJson(e)).toList());
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Network error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> downloadHallTicket(int registrationId) async {
    final Uri url = Uri.parse('${ApiConstants.baseUrl}/api/hall-tickets/$registrationId/download_pdf/');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) showSnack(context, "Could not open download link.", error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: const Text('My Registrations', style: TextStyle(color: AppTheme.textMain)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : _error != null
              ? Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, style: const TextStyle(color: AppTheme.danger)),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ))
              : _regs.isEmpty
                  ? const EmptyState(
                      icon: Icons.how_to_reg_outlined,
                      title: 'No Registrations',
                      subtitle: 'Register for exams and they will appear here.',
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _regs.length,
                        itemBuilder: (_, i) => _RegistrationCard(
                          reg: _regs[i], 
                          onDownload: () => downloadHallTicket(_regs[i].id)
                        ),
                      ),
                    ),
    );
  }
}

class _RegistrationCard extends StatelessWidget {
  final RegistrationModel reg;
  final VoidCallback onDownload;

  const _RegistrationCard({required this.reg, required this.onDownload});

  @override
  Widget build(BuildContext context) {
    final exam = reg.exam;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exam?.subjectName ?? 'Unknown Exam',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textMain),
                  ),
                ),
                StatusBadge(reg.status),
              ],
            ),
            if (exam != null) ...[
              const SizedBox(height: 10),
              InfoRow(icon: Icons.code,           label: 'Code',  value: exam.subjectCode),
              InfoRow(icon: Icons.calendar_today, label: 'Date',  value: exam.examDate),
              InfoRow(icon: Icons.access_time,    label: 'Time',  value: exam.examTime),
              InfoRow(icon: Icons.location_on_outlined, label: 'Venue', value: exam.venue),
            ],
            const SizedBox(height: 12),
            if (reg.status == 'approved') 
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onDownload,
                  icon: const Icon(Icons.download),
                  label: const Text('Download Hall Ticket'),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Registered on: ${reg.registeredAt.split('T').first}',
              style: const TextStyle(color: AppTheme.textSub, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}