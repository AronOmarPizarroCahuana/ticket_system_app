// lib/features/notifications/presentation/notifications_page.dart

import 'package:flutter/material.dart';
import '../../../core/widgets/app_header.dart';
import '../../user/data/user_service.dart';
import '../data/notification_service.dart';
import '../data/notification_model.dart' as model;
import './widgets/notifications_item.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationService _notificationService = NotificationService();
  final UserService _userService = UserService();

  List<model.Notification>? _notifications;
  bool _isLoading = true;
  String? _error;
  String? _userId;
  bool _showUnreadOnly = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Obtener userId del usuario actual
      final user = await _userService.getMe();
      _userId = user.id;

      // Obtener notificaciones
      final notifications = _showUnreadOnly
          ? await _notificationService.getUnreadNotifications(user.id)
          : await _notificationService.getAllNotifications(user.id);

      if (mounted) {
        setState(() {
          _notifications = notifications;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _markAsRead(String notificationId) async {
    try {
      await _notificationService.markAsRead(notificationId);
      await _loadNotifications(); // Recargar
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _markAllAsRead() async {
    if (_userId == null) return;

    try {
      await _notificationService.markAllAsRead(_userId!);
      await _loadNotifications();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Todas marcadas como leídas'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        title: '',
        showNotifications: false,
      ),
      body: Column(
        children: [
          // Filtros y acciones
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Toggle No leídas
                Expanded(
                  child: FilterChip(
                    label: Text(_showUnreadOnly ? 'No leídas' : 'Todas'),
                    selected: _showUnreadOnly,
                    onSelected: (selected) {
                      setState(() => _showUnreadOnly = selected);
                      _loadNotifications();
                    },
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Botón marcar todas como leídas
                if (_notifications != null && 
                    _notifications!.any((n) => !n.read))
                  TextButton.icon(
                    onPressed: _markAllAsRead,
                    icon: const Icon(Icons.done_all, size: 18),
                    label: const Text('Marcar todas'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.blue,
                    ),
                  ),
              ],
            ),
          ),

          // Lista de notificaciones
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(_error!),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadNotifications,
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      )
                    : _notifications == null || _notifications!.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.notifications_none,
                                  size: 80,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _showUnreadOnly 
                                      ? 'No hay notificaciones sin leer'
                                      : 'No hay notificaciones',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadNotifications,
                            child: ListView.builder(
                              itemCount: _notifications!.length,
                              itemBuilder: (context, index) {
                                final notification = _notifications![index];
                                return NotificationItem(
                                  notification: notification,
                                  onTap: () {
                                    // Si tiene taskId, navegar a la tarea
                                    if (notification.taskId != null) {
                                      // TODO: Navegar a detalle de tarea
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Ir a tarea: ${notification.taskTitle}'),
                                        ),
                                      );
                                    }
                                    
                                    // Marcar como leída si no lo está
                                    if (!notification.read) {
                                      _markAsRead(notification.id);
                                    }
                                  },
                                  onMarkAsRead: !notification.read
                                      ? () => _markAsRead(notification.id)
                                      : null,
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}