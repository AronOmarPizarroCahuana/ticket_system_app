// lib/features/user/presentation/widgets/profile_dropdown.dart

import 'package:flutter/material.dart';
import '../../data/user_service.dart';
import '../../data/user_model.dart';
import '../../../auth/data/auth_service.dart';
import '../../../auth/presentation/login_page.dart';
import '../pages/profile_page.dart';
import '../pages/change_password_page.dart';
import '../../../../core/utils/websocket_service.dart';

class ProfileDropdown extends StatefulWidget {
  const ProfileDropdown({super.key});

  @override
  State<ProfileDropdown> createState() => _ProfileDropdownState();
}

class _ProfileDropdownState extends State<ProfileDropdown> {
  final UserService _userService = UserService();
  final AuthService _authService = AuthService();
  final WebSocketService _wsService = WebSocketService();
  
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _userService.getMe();
      if (mounted) {
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    // Mostrar confirmación
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas salir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Salir'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        // ⭐ DESCONECTAR WEBSOCKET ANTES DEL LOGOUT
        print('🔌 Desconectando WebSocket...');
        _wsService.disconnect();

        // Hacer logout
        await _authService.logout();

        // Navegar al login
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al cerrar sesión: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (_currentUser == null) {
      return const Icon(Icons.account_circle, size: 32);
    }

    return PopupMenuButton<String>(
      offset: const Offset(0, 50),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.blue,
            backgroundImage: _currentUser!.photo != null
                ? NetworkImage(_currentUser!.photo!)
                : null,
            child: _currentUser!.photo == null
                ? Text(
                    _currentUser!.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          //const Icon(Icons.arrow_drop_down, color: Colors.black87),
        ],
      ),
      itemBuilder: (context) => [
        // Header con info del usuario
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _currentUser!.fullName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _currentUser!.email,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              if (_currentUser!.position != null) ...[
                const SizedBox(height: 4),
                Text(
                  _currentUser!.position!,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
              const Divider(),
            ],
          ),
        ),

        // Mi Perfil
        const PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 20),
              SizedBox(width: 12),
              Text('Mi Perfil'),
            ],
          ),
        ),

        // Cambiar Contraseña
        const PopupMenuItem<String>(
          value: 'change_password',
          child: Row(
            children: [
              Icon(Icons.lock_outline, size: 20),
              SizedBox(width: 12),
              Text('Cambiar Contraseña'),
            ],
          ),
        ),

        // Cerrar Sesión
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 20, color: Colors.red),
              SizedBox(width: 12),
              Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) async {
        switch (value) {
          case 'profile':
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ProfilePage(),
              ),
            );
            // Recargar datos después de editar perfil
            _loadUserData();
            break;

          case 'change_password':
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ChangePasswordPage(userId: _currentUser!.id),
              ),
            );
            break;

          case 'logout':
            await _logout();
            break;
        }
      },
    );
  }
}