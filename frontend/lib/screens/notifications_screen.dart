import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationModel> _notifs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.getNotifications();
      if (mounted) {
        setState(() => _notifs = data.map((e) => NotificationModel.fromJson(e)).toList());
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Network error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    try {
      await ApiService.markAllNotificationsRead();
      _load();
    } catch (_) {}
  }

  Future<void> _handleRead(int id) async {
    await ApiService.markNotificationRead(id);
    _load();
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'approval':    return Icons.check_circle_outline;
      case 'rejection':   return Icons.cancel_outlined;
      case 'hall_ticket': return Icons.confirmation_num_outlined;
      default:            return Icons.notifications_outlined;
    }
  }

  Color _colorFor(String type) {
    switch (type) {
      case 'approval':    return AppTheme.success;
      case 'rejection':   return AppTheme.danger;
      case 'hall_ticket': return Colors.purple;
      default:            return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _notifs.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        title: Text('Notifications${unread > 0 ? ' ($unread)' : ''}'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read', style: TextStyle(color: AppTheme.primary)),
            ),
        ],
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
              : _notifs.isEmpty
                  ? const EmptyState(
                      icon: Icons.notifications_none_outlined,
                      title: 'No Notifications',
                      subtitle: 'You have no notifications yet.',
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        itemCount: _notifs.length,
                        itemBuilder: (_, i) {
                          final n = _notifs[i];
                          final color = _colorFor(n.type);
                          
                          return Dismissible(
                            key: Key('notif_${n.id}'),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) {
                              setState(() => _notifs.removeAt(i));
                              ApiService.markNotificationRead(n.id);
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: AppTheme.danger.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.delete, color: AppTheme.danger),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: n.isRead ? Colors.white.withOpacity(0.05) : color.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: CircleAvatar(
                                  backgroundColor: color.withOpacity(0.1),
                                  child: Icon(_iconFor(n.type), color: color, size: 20),
                                ),
                                title: Text(
                                  n.message,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
                                    color: n.isRead ? AppTheme.textSub : AppTheme.textMain,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    children: [
                                      Icon(Icons.access_time, size: 12, color: AppTheme.textSub),
                                      const SizedBox(width: 4),
                                      Text(
                                        n.createdAt.split('T').first,
                                        style: const TextStyle(fontSize: 11, color: AppTheme.textSub),
                                      ),
                                    ],
                                  ),
                                ),
                                onTap: () => _handleRead(n.id),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}