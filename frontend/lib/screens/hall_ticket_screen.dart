import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';

class HallTicketScreen extends StatefulWidget {
  const HallTicketScreen({super.key});

  @override
  State<HallTicketScreen> createState() => _HallTicketScreenState();
}

class _HallTicketScreenState extends State<HallTicketScreen> {
  List<HallTicketModel> _tickets = [];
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
      final data = await ApiService.getMyHallTickets();
      if (mounted) {
        setState(() => _tickets = data.map((e) => HallTicketModel.fromJson(e)).toList());
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Network error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Hall Tickets', style: TextStyle(color: AppTheme.textMain)),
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
              : _tickets.isEmpty
                  ? const EmptyState(
                      icon: Icons.confirmation_num_outlined,
                      title: 'No Hall Tickets',
                      subtitle: 'Hall tickets will appear here once issued by admin.',
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _tickets.length,
                        itemBuilder: (_, i) => _HallTicketCard(ticket: _tickets[i]),
                      ),
                    ),
    );
  }
}

class _HallTicketCard extends StatelessWidget {
  final HallTicketModel ticket;

  const _HallTicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    final exam = ticket.exam;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(13),
                topRight: Radius.circular(13),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.confirmation_num, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                const Text('HALL TICKET',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13,
                        letterSpacing: 1.2)),
                const Spacer(),
                Text('#${ticket.id}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Student & seat row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Student', style: TextStyle(color: AppTheme.textSub, fontSize: 11)),
                          Text(ticket.student?.username ?? 'N/A',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textMain)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Seat No.', style: TextStyle(color: AppTheme.textSub, fontSize: 11)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(ticket.seatNumber,
                              style: const TextStyle(color: Colors.white,
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(color: Colors.white10, height: 24),
                if (exam != null) ...[
                  InfoRow(icon: Icons.assignment_outlined,  label: 'Subject', value: exam.subjectName),
                  InfoRow(icon: Icons.code,                 label: 'Code',    value: exam.subjectCode),
                  InfoRow(icon: Icons.calendar_today,       label: 'Date',    value: exam.examDate),
                  InfoRow(icon: Icons.access_time,          label: 'Time',    value: exam.examTime),
                  InfoRow(icon: Icons.location_on_outlined, label: 'Venue',   value: exam.venue),
                ],
                const Divider(color: Colors.white10, height: 24),
                InfoRow(icon: Icons.meeting_room_outlined, label: 'Hall', value: ticket.hallName),
                const SizedBox(height: 8),
                Text(
                  'Issued: ${ticket.issuedAt.split('T').first}',
                  style: const TextStyle(color: AppTheme.textSub, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}