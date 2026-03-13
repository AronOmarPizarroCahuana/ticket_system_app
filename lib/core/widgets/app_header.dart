// lib/core/widgets/app_header.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../../features/user/presentation/widgets/profile_dropdown.dart';
import '../../features/user/data/user_service.dart';
import '../../features/notifications/data/notification_service.dart';
import '../utils/websocket_service.dart';

class AppHeader extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final bool showNotifications;

  const AppHeader({
    super.key,
    this.title = '',
    this.showNotifications = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  final NotificationService _notificationService = NotificationService();
  final UserService _userService = UserService();
  final WebSocketService _wsService = WebSocketService();
  
  int _unreadCount = 0;
  bool _isLoading = false;
  StreamSubscription? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    if (widget.showNotifications) {
      _loadUnreadCount();
      _setupWebSocketListener();
    }
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    super.dispose();
  }

  /// Configurar listener del WebSocket
  void _setupWebSocketListener() {
    _notificationSubscription = _wsService.notificationStream.listen(
      (notificationData) {
        print('🔔 Nueva notificación en AppHeader: $notificationData');
        
        // Incrementar contador
        if (mounted) {
          setState(() {
            _unreadCount++;
          });

          // Mostrar SnackBar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.notifications, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      notificationData['title']?.toString() ?? 'Nueva notificación',
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.blue,
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Ver',
                textColor: Colors.white,
                onPressed: () {
                  Navigator.pushNamed(context, '/notifications');
                },
              ),
            ),
          );
        }
      },
      onError: (error) {
        print('❌ Error en stream de notificaciones: $error');
      },
    );
  }

  Future<void> _loadUnreadCount() async {
    if (_isLoading) return;
    
    try {
      setState(() => _isLoading = true);
      
      final user = await _userService.getMe();
      final count = await _notificationService.getUnreadCount(user.id);
      
      if (mounted) {
        setState(() {
          _unreadCount = count;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error al cargar contador: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      title: Row(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.confirmation_number,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            widget.title,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      actions: [
        // Notificaciones
        if (widget.showNotifications)
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined, color: Colors.black87),
                // Badge de notificaciones
                if (_unreadCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        _unreadCount > 99 ? '99+' : '$_unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () async {
              await Navigator.pushNamed(context, '/notifications');
              _loadUnreadCount(); // Recargar al volver
            },
          ),

        const SizedBox(width: 8),

        const Padding(
          padding: EdgeInsets.only(right: 16.0),
          child: ProfileDropdown(),
        ),
      ],
    );
  }
}