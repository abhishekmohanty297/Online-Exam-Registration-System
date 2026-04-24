import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';

class AdminRegistrationsScreen extends StatefulWidget {
  const AdminRegistrationsScreen({super.key});

  @override
  State<AdminRegistrationsScreen> createState() => _AdminRegistrationsScreenState();
}

class _AdminRegistrationsScreenState extends State<AdminRegistrationsScreen>
    with SingleTickerProviderStateMixin {
  List<RegistrationModel> _all      = [];
  bool _loading                     = true;
  String? _error;
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getMyRegistrations(); // admin sees all
      setState(() => _all = data.map((e) => RegistrationModel.fromJson(e)).toList());
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Network error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _approve(RegistrationModel reg) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Approve Registration'),
      content: Text('Approve ${reg.student?.username ?? "this student"}\'s registration?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Approve'),
        ),
      ],
    ),
  );
  if (confirm != true) return;
  
  // Proceed with existing approve logic...
  try {
    await ApiService.approveRegistration(reg.id);
    if (mounted) showSnack(context, 'Registration approved!');
    _load();
  } on ApiException catch (e) {
    if (mounted) showSnack(context, e.message, error: true);
  }
}

  Future<void> _reject(RegistrationModel reg) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject Registration'),
        content: Text('Reject ${reg.student?.username ?? "this student"}\'s registration for '
            '${reg.exam?.subjectName ?? "this exam"}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiService.rejectRegistration(reg.id);
      if (mounted) showSnack(context, 'Registration rejected.');
      _load();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  // 1. Add this controller
  final TextEditingController _searchController = TextEditingController();

  // 2. Update your _filtered method
  List<RegistrationModel> _filtered(String status) {
    final query = _searchController.text.toLowerCase();
    return _all.where((r) {
      final nameMatch = r.student?.username.toLowerCase().contains(query) ?? false;
      return r.status == status && (query.isEmpty || nameMatch);
    }).toList();
  }

  
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Registrations'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
            Tab(text: 'Rejected'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                      TextButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                )
              : Column( // 1. Use a Column to stack Search and Tabs
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search by student name...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => setState(() {}),
                      ),
                    ),
                    Expanded( // 2. Expanded is required to fill the remaining screen space
                      child: TabBarView(
                        controller: _tabs,
                        children: [
                          _RegistrationList(
                            regs: _filtered('pending'),
                            onRefresh: _load,
                            onApprove: _approve,
                            onReject: _reject,
                          ),
                          _RegistrationList(regs: _filtered('approved'), onRefresh: _load),
                          _RegistrationList(regs: _filtered('rejected'), onRefresh: _load),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }
}

// ─────────────────────────────────────────────

class _RegistrationList extends StatelessWidget {
  final List<RegistrationModel> regs;
  final Future<void> Function() onRefresh;
  final Future<void> Function(RegistrationModel)? onApprove;
  final Future<void> Function(RegistrationModel)? onReject;

  const _RegistrationList({
    required this.regs,
    required this.onRefresh,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    if (regs.isEmpty) {
      return const EmptyState(
        icon: Icons.inbox_outlined,
        title: 'Nothing here',
        subtitle: 'No registrations in this category.',
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: regs.length,
        itemBuilder: (_, i) => _AdminRegCard(
          reg: regs[i],
          onApprove: onApprove,
          onReject:  onReject,
        ),
      ),
    );
  }
}

class _AdminRegCard extends StatelessWidget {
  final RegistrationModel reg;
  final Future<void> Function(RegistrationModel)? onApprove;
  final Future<void> Function(RegistrationModel)? onReject;

  const _AdminRegCard({required this.reg, this.onApprove, this.onReject});

  @override
  Widget build(BuildContext context) {
    final exam = reg.exam;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primary.withOpacity(0.12),
                  child: Text(
                    (reg.student?.username ?? 'U')[0].toUpperCase(),
                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reg.student?.username ?? 'Unknown',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(reg.student?.email ?? '',
                          style: const TextStyle(color: Colors.black45, fontSize: 12)),
                    ],
                  ),
                ),
                StatusBadge(reg.status),
              ],
            ),
            if (exam != null) ...[
              const Divider(height: 20),
              InfoRow(icon: Icons.assignment_outlined,
                  label: 'Exam', value: exam.subjectName),
              InfoRow(icon: Icons.code,
                  label: 'Code', value: exam.subjectCode),
              InfoRow(icon: Icons.calendar_today,
                  label: 'Date', value: exam.examDate),
            ],
            if (onApprove != null || onReject != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onApprove != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () => onApprove!(reg),
                        icon: const Icon(Icons.check, size: 16),
                        label: const Text('Approve'),
                      ),
                    ),
                  if (onApprove != null && onReject != null) const SizedBox(width: 10),
                  if (onReject != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.danger,
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () => onReject!(reg),
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('Reject'),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

