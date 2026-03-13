// lib/core/utils/websocket_service.dart

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import '../constants/api_constants.dart';
import 'secure_storage_helper.dart';

/// Servicio de WebSocket usando STOMP con SockJS (compatible con Spring Boot)
class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  WebSocketChannel? _channel;
  final _storage = SecureStorageHelper();
  
  // Streams para notificaciones y actualizaciones
  final _notificationController = StreamController<Map<String, dynamic>>.broadcast();
  final _boardUpdateController = StreamController<Map<String, dynamic>>.broadcast();
  
  Stream<Map<String, dynamic>> get notificationStream => _notificationController.stream;
  Stream<Map<String, dynamic>> get boardUpdateStream => _boardUpdateController.stream;

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  String? _sessionId;
  int _messageId = 0;

  /// Conectar al WebSocket con STOMP + SockJS
  Future<void> connect() async {
    if (_isConnected) {
      print('✅ WebSocket ya está conectado');
      return;
    }

    try {
      final token = await _storage.getToken();
      if (token == null) {
        print('❌ No hay token, no se puede conectar WebSocket');
        return;
      }

      // PASO 1: Obtener info de SockJS
      // Extraer dominio base sin /api
      final uri = Uri.parse(ApiConstants.baseUrl);
      final baseUrl = '${uri.scheme}://${uri.host}';
      final infoUrl = '$baseUrl/ws/info?t=${DateTime.now().millisecondsSinceEpoch}';
      
      print('📋 Obteniendo info de SockJS: $infoUrl');
      
      final infoResponse = await http.get(Uri.parse(infoUrl));
      
      if (infoResponse.statusCode != 200) {
        print('❌ Error al obtener info de SockJS: ${infoResponse.statusCode}');
        return;
      }

      final infoData = json.decode(infoResponse.body);
      print('✅ Info SockJS obtenida: $infoData');

      // PASO 2: Generar IDs de sesión
      final serverId = Random().nextInt(1000).toString().padLeft(3, '0');
      _sessionId = List.generate(8, (_) => 
        'abcdefghijklmnopqrstuvwxyz0123456789'[Random().nextInt(36)]
      ).join();

      // PASO 3: Construir URL del WebSocket
      // Formato: wss://dominio/ws/{server-id}/{session-id}/websocket
      final wsUrl = baseUrl
          .replaceAll('https://', 'wss://')
          .replaceAll('http://', 'ws://');
      
      final fullWsUrl = '$wsUrl/ws/$serverId/$_sessionId/websocket';

      print('🔌 Conectando a SockJS WebSocket: $fullWsUrl');

      // PASO 4: Conectar WebSocket
      _channel = WebSocketChannel.connect(Uri.parse(fullWsUrl));

      // PASO 5: Escuchar mensajes
      _channel!.stream.listen(
        (message) => _handleMessage(message, token),
        onError: (error) {
          print('❌ Error WebSocket: $error');
          _isConnected = false;
          _reconnect();
        },
        onDone: () {
          print('❌ WebSocket desconectado');
          _isConnected = false;
          _reconnect();
        },
      );

    } catch (e) {
      print('❌ Error al configurar WebSocket: $e');
      _reconnect();
    }
  }

  /// Manejar mensajes entrantes de SockJS
  void _handleMessage(dynamic message, String token) {
    if (message is! String) return;

    // SockJS usa prefijos especiales
    if (message == 'o') {
      // 'o' = Open frame - Conexión establecida
      print('✅ SockJS conexión abierta');
      _sendStompConnect(token);
      return;
    }

    if (message == 'h') {
      // 'h' = Heartbeat
      return;
    }

    if (message.startsWith('a[')) {
      // 'a[...]' = Array de mensajes
      try {
        final arrayContent = message.substring(1); // Quitar 'a'
        final List<dynamic> frames = json.decode(arrayContent);
        
        for (var frame in frames) {
          if (frame is String) {
            _parseStompFrame(frame);
          }
        }
      } catch (e) {
        print('❌ Error parseando array SockJS: $e');
      }
      return;
    }

    if (message.startsWith('c[')) {
      // 'c[...]' = Close frame
      print('❌ SockJS cerrado por el servidor');
      _isConnected = false;
      return;
    }
  }

  /// Enviar frame STOMP CONNECT
  void _sendStompConnect(String token) {
    final connectFrame = 'CONNECT\n'
        'accept-version:1.1,1.0\n'
        'heart-beat:10000,10000\n'
        'Authorization:Bearer $token\n'
        '\n'
        '\x00';

    _sendRawMessage(connectFrame);
    print('📤 CONNECT enviado');
  }

  /// Parsear frame STOMP
  void _parseStompFrame(String frame) {
    final lines = frame.split('\n');
    if (lines.isEmpty) return;

    final command = lines[0];

    if (command == 'CONNECTED') {
      print('✅ WebSocket STOMP conectado');
      _isConnected = true;
      _subscribeToChannels();
      return;
    }

    if (command == 'MESSAGE') {
      _handleStompMessage(lines);
      return;
    }

    if (command == 'ERROR') {
      print('❌ Error STOMP: $frame');
      return;
    }
  }

  /// Manejar mensaje STOMP
  void _handleStompMessage(List<String> lines) {
    // Extraer headers
    final headers = <String, String>{};
    int bodyStartIndex = 1;

    for (int i = 1; i < lines.length; i++) {
      if (lines[i].isEmpty) {
        bodyStartIndex = i + 1;
        break;
      }
      final colonIndex = lines[i].indexOf(':');
      if (colonIndex > 0) {
        final key = lines[i].substring(0, colonIndex);
        final value = lines[i].substring(colonIndex + 1);
        headers[key] = value;
      }
    }

    // Extraer body
    final bodyLines = lines.sublist(bodyStartIndex);
    final body = bodyLines.join('\n').replaceAll('\x00', '').trim();

    final destination = headers['destination'];

    if (destination == null || body.isEmpty) return;

    print('📬 Mensaje recibido en: $destination');
    print('📬 Body: $body');

    try {
      final data = json.decode(body);

      if (destination.contains('/queue/notifications')) {
        print('🔔 Nueva notificación: $data');
        _notificationController.add(data);
      } else if (destination.contains('/topic/board-updates')) {
        print('📋 Actualización de tablero: $data');
        _boardUpdateController.add(data);
      }
    } catch (e) {
      print('❌ Error parseando JSON: $e');
    }
  }

  /// Suscribirse a canales
  void _subscribeToChannels() {
    // Suscribirse a notificaciones personales
    final notificationSub = 'SUBSCRIBE\n'
        'id:sub-${_messageId++}\n'
        'destination:/user/queue/notifications\n'
        '\n'
        '\x00';
    _sendRawMessage(notificationSub);
    print('✅ Suscrito a /user/queue/notifications');

    // Suscribirse a actualizaciones de tableros
    final boardSub = 'SUBSCRIBE\n'
        'id:sub-${_messageId++}\n'
        'destination:/topic/board-updates\n'
        '\n'
        '\x00';
    _sendRawMessage(boardSub);
    print('✅ Suscrito a /topic/board-updates');
  }

  /// Enviar mensaje raw a través de SockJS
  void _sendRawMessage(String message) {
    if (_channel == null) return;

    // SockJS requiere formato: ["mensaje"]
    final sockjsMessage = json.encode([message]);
    _channel!.sink.add(sockjsMessage);
  }

  /// Reconectar después de un error
  void _reconnect() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!_isConnected) {
        print('🔄 Intentando reconectar...');
        connect();
      }
    });
  }

  /// Desconectar WebSocket
  void disconnect() {
    if (_channel != null) {
      print('🔌 Desconectando WebSocket...');
      
      // Enviar DISCONNECT frame
      final disconnectFrame = 'DISCONNECT\n'
          'receipt:disconnect-${_messageId++}\n'
          '\n'
          '\x00';
      _sendRawMessage(disconnectFrame);

      // Cerrar después de un breve delay
      Future.delayed(const Duration(milliseconds: 500), () {
        _channel?.sink.close();
        _channel = null;
        _isConnected = false;
        _sessionId = null;
      });
    }
  }

  /// Limpiar recursos
  void dispose() {
    _notificationController.close();
    _boardUpdateController.close();
    disconnect();
  }
}