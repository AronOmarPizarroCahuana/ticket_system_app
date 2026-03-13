// lib/features/kanban/presentation/widgets/task_card.dart

import 'package:flutter/material.dart';
import '../../../boards/data/board_model.dart';
import 'package:intl/intl.dart';
import 'task_detail_modal.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTaskUpdated;

  const TaskCard({
    super.key,
    required this.task,
    this.onTaskUpdated,
  });

  void _showTaskDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskDetailModal(
        task: task,
        onTaskUpdated: onTaskUpdated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getPriorityColor().withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título y prioridad
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (task.priority != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getPriorityLabel(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),

                // Descripción
                if (task.description != null && task.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    task.description!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                // Fecha de vencimiento
                if (task.dueDate != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 12,
                        color: _isOverdue() ? Colors.red : Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('dd/MM/yyyy').format(task.dueDate!),
                        style: TextStyle(
                          fontSize: 11,
                          color: _isOverdue() ? Colors.red : Colors.grey[600],
                          fontWeight: _isOverdue() ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],

                // Usuarios asignados
                if (task.assignedUsers != null && task.assignedUsers!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: -8,
                    children: [
                      ...task.assignedUsers!.take(3).map((user) {
                        return CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.blue,
                          backgroundImage: user.photo != null 
                              ? NetworkImage(user.photo!) 
                              : null,
                          child: user.photo == null
                              ? Text(
                                  user.initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        );
                      }),
                      if (task.assignedUsers!.length > 3)
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.grey[300],
                          child: Text(
                            '+${task.assignedUsers!.length - 3}',
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],

                // Ubicación si existe
                if (task.latitude != null && task.longitude != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 12, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Ubicación',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],

                // Espacio para el botón de info
                const SizedBox(height: 28),
              ],
            ),
          ),

          // Botón de información en la esquina inferior derecha
          Positioned(
            bottom: 8,
            right: 8,
            child: InkWell(
              onTap: () => _showTaskDetail(context),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: Colors.blue.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Colors.blue[700],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor() {
    if (task.priority == null) return Colors.grey;
    
    switch (task.priority!.toUpperCase()) {
      case 'HIGH':
      case 'ALTA':
        return Colors.red;
      case 'MEDIUM':
      case 'MEDIA':
        return Colors.orange;
      case 'LOW':
      case 'BAJA':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getPriorityLabel() {
    if (task.priority == null) return 'N/A';
    
    switch (task.priority!.toUpperCase()) {
      case 'HIGH':
        return 'ALTA';
      case 'MEDIUM':
        return 'MEDIA';
      case 'LOW':
        return 'BAJA';
      default:
        return task.priority!.toUpperCase();
    }
  }

  bool _isOverdue() {
    if (task.dueDate == null) return false;
    if (task.status == null) return false;
    
    return task.dueDate!.isBefore(DateTime.now()) && 
           task.status!.toUpperCase() != 'COMPLETED' &&
           task.status!.toUpperCase() != 'CLOSED';
  }
}