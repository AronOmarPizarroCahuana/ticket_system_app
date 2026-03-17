// lib/features/kanban/presentation/kanban_page.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/utils/websocket_service.dart';
import '../../boards/data/board_service.dart';
import '../../boards/data/board_model.dart';
import '../../tasks/data/task_service.dart';
import '../../team/data/team_service.dart';
import '../../team/data/team_model.dart';
import '../../task-completions/presentation/task_completion_modal.dart'; // ← NUEVO
import 'widgets/status_column.dart';
import 'widgets/team_column.dart';

class KanbanPage extends StatefulWidget {
  const KanbanPage({super.key});

  @override
  State<KanbanPage> createState() => _KanbanPageState();
}

class _KanbanPageState extends State<KanbanPage> {
  final BoardService _boardService = BoardService();
  final TaskService _taskService = TaskService();
  final TeamService _teamService = TeamService();
  final WebSocketService _wsService = WebSocketService();
  final ScrollController _scrollController = ScrollController();

  List<Board>? _boards;
  List<TeamMember>? _teamMembers;
  bool _isLoading = true;
  bool _isLoadingTeam = true;
  String? _error;
  bool _isDragging = false;

  StreamSubscription? _boardUpdateSubscription;
  bool _hasRealtimeUpdate = false;

  @override
  void initState() {
    super.initState();
    _loadBoards();
    _loadTeam();
    _setupWebSocketListener();
  }

  @override
  void dispose() {
    _boardUpdateSubscription?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  // ── Determinar si un boardId es el último tablero ──────────────────────────
  /// Retorna true cuando [boardId] corresponde al último tablero de la lista.
  /// Se considera "último" tanto por posición en el array como por el título
  /// que contenga "cerrado" o "completado".
  bool _isLastBoard(String boardId) {
    if (_boards == null || _boards!.isEmpty) return false;

    // 1. Por título semántico (cerrado / completado)
    final board = _boards!.firstWhere(
      (b) => b.id == boardId,
      orElse: () => _boards!.last,
    );
    final titleLower = board.title.toLowerCase();
    if (titleLower.contains('cerrado') || titleLower.contains('completado')) {
      return true;
    }

    // 2. Por posición — último elemento de la lista
    return _boards!.last.id == boardId;
  }

  // Cargar equipo
  Future<void> _loadTeam() async {
    try {
      setState(() => _isLoadingTeam = true);

      final members = await _teamService.getAllMembers();

      if (mounted) {
        setState(() {
          _teamMembers = members;
          _isLoadingTeam = false;
        });
      }
    } catch (e) {
      print('❌ Error al cargar equipo: $e');
      if (mounted) {
        setState(() {
          _teamMembers = [];
          _isLoadingTeam = false;
        });
      }
    }
  }

  void _setupWebSocketListener() {
    _boardUpdateSubscription = _wsService.boardUpdateStream.listen(
      (update) {
        if (!mounted) return;

        print('📋 Actualización de tablero recibida: ${update['type']}');

        setState(() => _hasRealtimeUpdate = true);

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _hasRealtimeUpdate = false);
        });

        final type = update['type'] as String?;

        switch (type) {
          case 'TASK_MOVED':
            _handleRealtimeTaskMoved(update);
            break;
          case 'TASK_CREATED':
            _handleRealtimeTaskCreated(update);
            break;
          case 'TASK_UPDATED':
            _handleRealtimeTaskUpdated(update);
            break;
          case 'TASK_DELETED':
            _handleRealtimeTaskDeleted(update);
            break;
          case 'BOARD_CREATED':
            _loadBoards();
            break;
          default:
            print('⚠️ Tipo de actualización desconocido: $type');
        }
      },
      onError: (error) {
        print('❌ Error en stream de actualizaciones: $error');
      },
    );

    print('✅ Listener de WebSocket configurado en KanbanPage');
  }

  void _handleRealtimeTaskMoved(Map<String, dynamic> update) {
    if (_boards == null) return;

    final taskId = update['taskId'] as String?;
    final fromBoardId = update['fromBoardId'] as String?;
    final toBoardId = update['toBoardId'] as String?;
    final newIndex = update['newIndex'] as int?;

    if (taskId == null || fromBoardId == null || toBoardId == null) {
      print('⚠️ Datos incompletos en TASK_MOVED');
      return;
    }

    setState(() {
      final fromBoard = _boards!.firstWhere(
        (b) => b.id == fromBoardId,
        orElse: () => _boards!.first,
      );

      final taskIndex =
          fromBoard.tasks?.indexWhere((t) => t.id == taskId) ?? -1;

      if (taskIndex == -1) {
        print('⚠️ Tarea no encontrada en el tablero origen');
        return;
      }

      final task = fromBoard.tasks![taskIndex];
      fromBoard.tasks!.removeAt(taskIndex);

      final toBoard = _boards!.firstWhere(
        (b) => b.id == toBoardId,
        orElse: () => _boards!.first,
      );

      final updatedTask = Task(
        id: task.id,
        title: task.title,
        description: task.description,
        assignedTo: task.assignedTo,
        assignedUsers: task.assignedUsers,
        priority: task.priority,
        dueDate: task.dueDate,
        latitude: task.latitude,
        longitude: task.longitude,
        boardId: toBoardId,
        status: task.status,
        position: newIndex ?? (toBoard.tasks?.length ?? 0),
        createdAt: task.createdAt,
        updatedAt: task.updatedAt,
        enabled: task.enabled,
      );

      toBoard.tasks ??= [];
      if (newIndex != null && newIndex < toBoard.tasks!.length) {
        toBoard.tasks!.insert(newIndex, updatedTask);
      } else {
        toBoard.tasks!.add(updatedTask);
      }
    });

    print('✅ Tarea movida en tiempo real: $taskId');
  }

  void _handleRealtimeTaskCreated(Map<String, dynamic> update) {
    if (_boards == null) return;

    final taskData = update['task'] as Map<String, dynamic>?;
    final boardId = update['boardId'] as String?;

    if (taskData == null || boardId == null) {
      print('⚠️ Datos incompletos en TASK_CREATED');
      return;
    }

    setState(() {
      try {
        final newTask = Task.fromJson(taskData);

        final board = _boards!.firstWhere(
          (b) => b.id == boardId,
          orElse: () => _boards!.first,
        );

        board.tasks ??= [];
        board.tasks!.add(newTask);

        print('✅ Nueva tarea agregada en tiempo real: ${newTask.id}');
      } catch (e) {
        print('❌ Error al agregar tarea: $e');
      }
    });
  }

  void _handleRealtimeTaskUpdated(Map<String, dynamic> update) {
    if (_boards == null) return;

    final taskId = update['taskId'] as String?;
    final taskData = update['task'] as Map<String, dynamic>?;

    if (taskId == null || taskData == null) {
      print('⚠️ Datos incompletos en TASK_UPDATED');
      return;
    }

    setState(() {
      try {
        final updatedTask = Task.fromJson(taskData);

        for (var board in _boards!) {
          if (board.tasks == null) continue;

          final taskIndex = board.tasks!.indexWhere((t) => t.id == taskId);
          if (taskIndex != -1) {
            board.tasks![taskIndex] = updatedTask;
            print('✅ Tarea actualizada en tiempo real: $taskId');
            break;
          }
        }
      } catch (e) {
        print('❌ Error al actualizar tarea: $e');
      }
    });
  }

  void _handleRealtimeTaskDeleted(Map<String, dynamic> update) {
    if (_boards == null) return;

    final taskId = update['taskId'] as String?;

    if (taskId == null) {
      print('⚠️ Datos incompletos en TASK_DELETED');
      return;
    }

    setState(() {
      for (var board in _boards!) {
        if (board.tasks == null) continue;

        final taskIndex = board.tasks!.indexWhere((t) => t.id == taskId);
        if (taskIndex != -1) {
          board.tasks!.removeAt(taskIndex);
          print('✅ Tarea eliminada en tiempo real: $taskId');
          break;
        }
      }
    });
  }

  Future<void> _loadBoards() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final boards = await _boardService.getBoardsWithTasks();

      if (mounted) {
        setState(() {
          _boards = boards;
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

  Map<String, dynamic> _getBoardConfig(String title) {
    final titleLower = title.toLowerCase();

    if (titleLower.contains('pendiente')) {
      return {'icon': Icons.pending_actions, 'color': Colors.orange};
    } else if (titleLower.contains('asignado')) {
      return {'icon': Icons.assignment_ind, 'color': Colors.purple};
    } else if (titleLower.contains('proceso')) {
      return {'icon': Icons.sync, 'color': Colors.teal};
    } else if (titleLower.contains('cerrado') ||
        titleLower.contains('completado')) {
      return {'icon': Icons.check_circle, 'color': Colors.green};
    } else {
      return {'icon': Icons.circle, 'color': Colors.grey};
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final position = renderBox.globalToLocal(details.globalPosition);
    final screenWidth = MediaQuery.of(context).size.width;

    const edgeThreshold = 100.0;
    const scrollSpeed = 8.0;

    if (position.dx > screenWidth - edgeThreshold) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;

      if (currentScroll < maxScroll) {
        _scrollController.jumpTo(
          (currentScroll + scrollSpeed).clamp(0.0, maxScroll),
        );
      }
    } else if (position.dx < edgeThreshold) {
      final currentScroll = _scrollController.offset;

      if (currentScroll > 0) {
        _scrollController.jumpTo(
          (currentScroll - scrollSpeed).clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Tablero'),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _loadBoards,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    )
                  : _boards == null || _boards!.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.dashboard_outlined,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No hay tableros configurados',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          color: Colors.grey[100],
                          child: Listener(
                            onPointerMove: (event) {
                              if (_isDragging) {
                                _handleDragUpdate(DragUpdateDetails(
                                  globalPosition: event.position,
                                  delta: event.delta,
                                ));
                              }
                            },
                            child: ListView.builder(
                              controller: _scrollController,
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.all(16),
                              physics: const BouncingScrollPhysics(),
                              itemCount: _boards!.length + 1,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  return TeamColumn(
                                    members: _teamMembers ?? [],
                                    isLoading: _isLoadingTeam,
                                  );
                                }

                                final boardIndex = index - 1;
                                final board = _boards![boardIndex];
                                final config = _getBoardConfig(board.title);
                                final tasks = board.tasks ?? [];

                                return StatusColumn(
                                  status: board.id,
                                  title: board.title,
                                  icon: config['icon'],
                                  color: config['color'],
                                  tasks: tasks,
                                  // ── Pasar si es el último tablero ──────
                                  isLastBoard: _isLastBoard(board.id),
                                  onTaskMoved: (task, newBoardId) =>
                                      _handleTaskMoved(task, newBoardId),
                                  onDragStarted: () =>
                                      setState(() => _isDragging = true),
                                  onDragEnded: () =>
                                      setState(() => _isDragging = false),
                                );
                              },
                            ),
                          ),
                        ),

          // Indicador de actualización en tiempo real
          if (_hasRealtimeUpdate)
            Positioned(
              top: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sync, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Actualización en tiempo real',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Lógica principal de movimiento ─────────────────────────────────────────
  void _handleTaskMoved(Task task, String newBoardId) async {
    final originalBoardId = task.boardId;
    final isCompletionBoard = _isLastBoard(newBoardId);

    // Actualización optimista en UI
    setState(() {
      final fromBoard = _boards!.firstWhere((b) => b.id == task.boardId);
      final toBoard = _boards!.firstWhere((b) => b.id == newBoardId);

      fromBoard.tasks?.removeWhere((t) => t.id == task.id);

      final updatedTask = Task(
        id: task.id,
        title: task.title,
        description: task.description,
        assignedTo: task.assignedTo,
        assignedUsers: task.assignedUsers,
        priority: task.priority,
        dueDate: task.dueDate,
        latitude: task.latitude,
        longitude: task.longitude,
        boardId: newBoardId,
        status: task.status,
        position: toBoard.tasks?.length ?? 0,
        createdAt: task.createdAt,
        updatedAt: task.updatedAt,
        enabled: task.enabled,
      );

      toBoard.tasks ??= [];
      toBoard.tasks!.add(updatedTask);
    });

    try {
      final toBoard = _boards!.firstWhere((b) => b.id == newBoardId);
      final newIndex = (toBoard.tasks?.length ?? 1) - 1;

      print('📤 PATCH /tasks/${task.id}/move');
      print('  fromBoardId: $originalBoardId');
      print('  toBoardId: $newBoardId');
      print('  newIndex: $newIndex');

      await _taskService.moveTask(
        taskId: task.id,
        fromBoardId: originalBoardId,
        toBoardId: newBoardId,
        newIndex: newIndex,
      );

      print('✅ Tarea movida exitosamente');

      // ── Si es el último tablero → mostrar modal de completación ──────────
      if (isCompletionBoard && mounted) {
        // Pequeño delay para que el usuario vea el movimiento antes del modal
        await Future.delayed(const Duration(milliseconds: 300));

        if (mounted) {
          _showCompletionModal(
            task: task.copyWith(boardId: newBoardId),
            targetBoardId: newBoardId,
            originalBoardId: originalBoardId,
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Tarea movida'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('❌ Error: $e');
      await _loadBoards();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error al mover tarea: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // ── Mostrar modal de completación ──────────────────────────────────────────
  void _showCompletionModal({
    required Task task,
    required String targetBoardId,
    required String originalBoardId,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,        // Obliga a usar los botones del modal
      enableDrag: false,
      builder: (context) => TaskCompletionModal(
        task: task,
        targetBoardId: targetBoardId,
        onCompleted: () {
          // El movimiento ya fue hecho; solo refrescamos para tener
          // datos actualizados del backend.
          _loadBoards();
        },
        onCancelled: () {
          // Revertir el movimiento visualmente y en el backend
          _revertTaskMove(
            task: task,
            fromBoardId: targetBoardId,
            toBoardId: originalBoardId,
          );
        },
      ),
    );
  }

  // ── Revertir movimiento si el usuario cancela ──────────────────────────────
  Future<void> _revertTaskMove({
    required Task task,
    required String fromBoardId,
    required String toBoardId,
  }) async {
    // Optimistic UI revert
    setState(() {
      final fromBoard = _boards!.firstWhere(
        (b) => b.id == fromBoardId,
        orElse: () => _boards!.first,
      );
      final toBoard = _boards!.firstWhere(
        (b) => b.id == toBoardId,
        orElse: () => _boards!.first,
      );

      fromBoard.tasks?.removeWhere((t) => t.id == task.id);

      final revertedTask = Task(
        id: task.id,
        title: task.title,
        description: task.description,
        assignedTo: task.assignedTo,
        assignedUsers: task.assignedUsers,
        priority: task.priority,
        dueDate: task.dueDate,
        latitude: task.latitude,
        longitude: task.longitude,
        boardId: toBoardId,
        status: task.status,
        position: toBoard.tasks?.length ?? 0,
        createdAt: task.createdAt,
        updatedAt: task.updatedAt,
        enabled: task.enabled,
      );

      toBoard.tasks ??= [];
      toBoard.tasks!.add(revertedTask);
    });

    try {
      final toBoard = _boards!.firstWhere((b) => b.id == toBoardId);
      final newIndex = (toBoard.tasks?.length ?? 1) - 1;

      await _taskService.moveTask(
        taskId: task.id,
        fromBoardId: fromBoardId,
        toBoardId: toBoardId,
        newIndex: newIndex,
      );

      print('↩️ Movimiento revertido correctamente');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('↩️ Movimiento cancelado'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('❌ Error al revertir movimiento: $e');
      await _loadBoards();
    }
  }
}

// ── Extensión helper para copiar Task con campos modificados ──────────────────
extension TaskCopyWith on Task {
  Task copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? enabled,
    String? title,
    String? description,
    List<String>? assignedTo,
    List<AssignedUser>? assignedUsers,
    String? priority,
    DateTime? dueDate,
    String? latitude,
    String? longitude,
    String? boardId,
    String? status,
    int? position,
  }) {
    return Task(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      enabled: enabled ?? this.enabled,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedUsers: assignedUsers ?? this.assignedUsers,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      boardId: boardId ?? this.boardId,
      status: status ?? this.status,
      position: position ?? this.position,
    );
  }
}