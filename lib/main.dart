// lib/main.dart

import 'package:flutter/material.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/kanban/presentation/kanban_page.dart';
import 'features/notifications/presentation/notifications_page.dart'; // ⭐ IMPORTAR

void main() {
  runApp(const TicketSystemApp());
}

/// Aplicación principal
class TicketSystemApp extends StatelessWidget {
  const TicketSystemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Tickets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      
      // ⭐ AGREGAR RUTAS
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/kanban': (context) => const KanbanPage(),
        '/notifications': (context) => const NotificationsPage(), // ⭐ RUTA DE NOTIFICACIONES
       
      },
    );
  }
}