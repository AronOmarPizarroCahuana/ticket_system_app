// lib/features/kanban/presentation/widgets/status_column.dart

import 'package:flutter/material.dart';
import '../../../boards/data/board_model.dart';
import 'task_card.dart';

class StatusColumn extends StatelessWidget {
  final String status;
  final String title;
  final Color color;
  final IconData icon;
  final List<Task> tasks;
  final Function(Task task, String newBoardId) onTaskMoved;
  final VoidCallback? onDragStarted; // ⭐ CALLBACK CUANDO EMPIEZA EL DRAG
  final VoidCallback? onDragEnded;   // ⭐ CALLBACK CUANDO TERMINA EL DRAG
  final VoidCallback? onTaskUpdated; // ← AGREGAR ESTA LÍNEA

  const StatusColumn({
    super.key,
    required this.status,
    required this.title,
    required this.color,
    required this.icon,
    required this.tasks,
    required this.onTaskMoved,
    this.onDragStarted,
    this.onDragEnded,
    this.onTaskUpdated, // ← AGREGAR ESTA LÍNEA

  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: color,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${tasks.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Drop Zone
          Expanded(
            child: DragTarget<Task>(
              onWillAcceptWithDetails: (details) => details.data.boardId != status,
              onAcceptWithDetails: (details) {
                onTaskMoved(details.data, status);
              },
              builder: (context, candidateData, rejectedData) {
                final isHovering = candidateData.isNotEmpty;
                
                return Container(
                  decoration: BoxDecoration(
                    color: isHovering 
                        ? color.withOpacity(0.05)
                        : Colors.transparent,
                    border: isHovering 
                        ? Border.all(color: color, width: 2)
                        : null,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: tasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 56,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Sin tareas',
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Mantén presionado 3s',
                                style: TextStyle(
                                  color: Colors.grey[350],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: LongPressDraggable<Task>(
                                data: tasks[index],
                                delay: const Duration(seconds: 1), // ⭐ 3 SEGUNDOS
                                hapticFeedbackOnStart: true,
                                onDragStarted: onDragStarted, // ⭐ NOTIFICAR INICIO
                                onDragEnd: (details) => onDragEnded?.call(), // ⭐ NOTIFICAR FIN
                                onDraggableCanceled: (velocity, offset) => onDragEnded?.call(),
                                feedback: Material(
                                  elevation: 8,
                                  borderRadius: BorderRadius.circular(8),
                                  child: SizedBox(
                                    width: 290,
                                    child: Opacity(
                                      opacity: 0.9,
                                      child: TaskCard(task: tasks[index]),
                                    ),
                                  ),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.3,
                                  child: TaskCard(task: tasks[index]),
                                ),
                                child: TaskCard(task: tasks[index],onTaskUpdated: onTaskUpdated, ),
                                
                              ),
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}