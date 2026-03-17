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
  final VoidCallback? onDragStarted;
  final VoidCallback? onDragEnded;
  final VoidCallback? onTaskUpdated;

  /// Indica si esta columna es el último tablero (tablero de completación).
  /// Cuando es true se muestra un badge verde y el drop zone tiene un estilo especial.
  final bool isLastBoard;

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
    this.onTaskUpdated,
    this.isLastBoard = false, // ← valor por defecto: false
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        // Borde especial cuando es el último tablero
        border: isLastBoard
            ? Border.all(color: Colors.green.withOpacity(0.4), width: 2)
            : null,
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
          // ── Header ──────────────────────────────────────────────────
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
                // Badge "Finalizado" cuando es el último tablero
                if (isLastBoard) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 12,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Finalizado',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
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

          // ── Drop Zone ────────────────────────────────────────────────
          Expanded(
            child: DragTarget<Task>(
              onWillAcceptWithDetails: (details) =>
                  details.data.boardId != status,
              onAcceptWithDetails: (details) {
                onTaskMoved(details.data, status);
              },
              builder: (context, candidateData, rejectedData) {
                final isHovering = candidateData.isNotEmpty;

                // Color de hover especial para el último tablero
                final hoverColor = isLastBoard
                    ? Colors.green.withOpacity(0.08)
                    : color.withOpacity(0.05);
                final borderColor =
                    isLastBoard ? Colors.green : color;

                return Container(
                  decoration: BoxDecoration(
                    color: isHovering ? hoverColor : Colors.transparent,
                    border: isHovering
                        ? Border.all(color: borderColor, width: 2)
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
                                isLastBoard
                                    ? Icons.check_circle_outline
                                    : Icons.inbox_outlined,
                                size: 56,
                                color: isLastBoard
                                    ? Colors.green[200]
                                    : Colors.grey[300],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isLastBoard ? 'Arrastra aquí para completar' : 'Sin tareas',
                                style: TextStyle(
                                  color: isLastBoard
                                      ? Colors.green[300]
                                      : Colors.grey[400],
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Mantén presionado 1s',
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
                                delay: const Duration(seconds: 1),
                                hapticFeedbackOnStart: true,
                                onDragStarted: onDragStarted,
                                onDragEnd: (details) =>
                                    onDragEnded?.call(),
                                onDraggableCanceled: (velocity, offset) =>
                                    onDragEnded?.call(),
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
                                child: TaskCard(
                                  task: tasks[index],
                                  onTaskUpdated: onTaskUpdated,
                                ),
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