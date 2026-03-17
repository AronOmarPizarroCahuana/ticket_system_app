// lib/features/task_completions/presentation/task_completion_modal.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../boards/data/board_model.dart';
import '../data/task_completion_model.dart';
import '../data/task_completion_service.dart';

class TaskCompletionModal extends StatefulWidget {
  final Task task;
  final String targetBoardId;
  final VoidCallback? onCompleted;
  final VoidCallback? onCancelled;

  const TaskCompletionModal({
    super.key,
    required this.task,
    required this.targetBoardId,
    this.onCompleted,
    this.onCancelled,
  });

  @override
  State<TaskCompletionModal> createState() => _TaskCompletionModalState();
}

class _TaskCompletionModalState extends State<TaskCompletionModal> {
  final TaskCompletionService _service = TaskCompletionService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  final FocusNode _descriptionFocus = FocusNode();
  final FocusNode _notesFocus = FocusNode();
  final FocusNode _imageUrlFocus = FocusNode();

  final List<String> _imageUrls = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Rebuild cuando cambia el foco para mostrar/ocultar sufixIcon
    _descriptionFocus.addListener(() => setState(() {}));
    _notesFocus.addListener(() => setState(() {}));
    _imageUrlFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _notesController.dispose();
    _imageUrlController.dispose();
    _descriptionFocus.dispose();
    _notesFocus.dispose();
    _imageUrlFocus.dispose();
    super.dispose();
  }

  void _dismissKeyboard() => FocusScope.of(context).unfocus();

  void _addImageUrl() {
    final url = _imageUrlController.text.trim();
    if (url.isEmpty) return;
    _dismissKeyboard();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La URL debe comenzar con http:// o https://'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    setState(() {
      _imageUrls.add(url);
      _imageUrlController.clear();
    });
  }

  void _removeImageUrl(int index) => setState(() => _imageUrls.removeAt(index));

  Future<void> _submit() async {
    _dismissKeyboard();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final request = TaskCompletionRequest(
        taskId: widget.task.id,
        boardId: widget.targetBoardId,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        imageUrls: _imageUrls.isEmpty ? null : List.from(_imageUrls),
        completedAt: DateTime.now(),
      );

      await _service.registerCompletion(request);

      if (mounted) {
        Navigator.of(context).pop();
        widget.onCompleted?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('✅ Tarea completada y registrada'),
            ]),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error al registrar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _cancel() {
    _dismissKeyboard();
    Navigator.of(context).pop();
    widget.onCancelled?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    // GestureDetector cierra el teclado al tocar cualquier área vacía
    return GestureDetector(
      onTap: _dismissKeyboard,
      behavior: HitTestBehavior.translucent,
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Handle
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 8, 8, 12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    border:
                        Border(bottom: BorderSide(color: Colors.green[200]!)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.task_alt,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Registrar Completación',
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              widget.task.title,
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey[600]),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // Botón cerrar teclado — siempre visible
                      IconButton(
                        icon: Icon(Icons.keyboard_hide,
                            color: Colors.grey[600]),
                        tooltip: 'Cerrar teclado',
                        onPressed: _dismissKeyboard,
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _isSaving ? null : _cancel,
                      ),
                    ],
                  ),
                ),

                // Formulario con scroll
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      controller: scrollController,
                      // Al arrastrar el scroll, cierra el teclado
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(20, 16, 20,
                          // Espacio extra para que el botón no quede
                          // debajo del teclado
                          bottomInset > 0 ? bottomInset + 16 : 24),
                      children: [
                        _buildTaskSummary(),
                        const SizedBox(height: 20),

                        // ── Descripción ────────────────────────────────
                        _buildSectionLabel(
                          icon: Icons.description_outlined,
                          label: 'Descripción de lo realizado',
                          required: true,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descriptionController,
                          focusNode: _descriptionFocus,
                          maxLines: 4,
                          enabled: !_isSaving,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) => FocusScope.of(context)
                              .requestFocus(_notesFocus),
                          decoration: InputDecoration(
                            hintText:
                                'Describe brevemente lo que se realizó...',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: Colors.green, width: 2),
                            ),
                            // Ícono ✓ dentro del campo cuando tiene foco
                            suffixIcon: _descriptionFocus.hasFocus
                                ? IconButton(
                                    icon: const Icon(Icons.check,
                                        color: Colors.green),
                                    tooltip: 'Cerrar teclado',
                                    onPressed: _dismissKeyboard,
                                  )
                                : null,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'La descripción es requerida'
                              : null,
                        ),

                        const SizedBox(height: 20),

                        // ── Notas ──────────────────────────────────────
                        _buildSectionLabel(
                          icon: Icons.notes,
                          label: 'Notas adicionales',
                          required: false,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _notesController,
                          focusNode: _notesFocus,
                          maxLines: 3,
                          enabled: !_isSaving,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _dismissKeyboard(),
                          decoration: InputDecoration(
                            hintText:
                                'Observaciones, incidencias o comentarios...',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: Colors.green, width: 2),
                            ),
                            suffixIcon: _notesFocus.hasFocus
                                ? IconButton(
                                    icon: const Icon(Icons.check,
                                        color: Colors.green),
                                    tooltip: 'Cerrar teclado',
                                    onPressed: _dismissKeyboard,
                                  )
                                : null,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Evidencias ─────────────────────────────────
                        _buildSectionLabel(
                          icon: Icons.photo_library_outlined,
                          label: 'Evidencias (URLs de imágenes)',
                          required: false,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _imageUrlController,
                                focusNode: _imageUrlFocus,
                                enabled: !_isSaving,
                                keyboardType: TextInputType.url,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _addImageUrl(),
                                decoration: InputDecoration(
                                  hintText: 'https://ejemplo.com/img.jpg',
                                  prefixIcon:
                                      const Icon(Icons.link, size: 20),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                        color: Colors.green, width: 2),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _isSaving ? null : _addImageUrl,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.all(16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Icon(Icons.add),
                            ),
                          ],
                        ),

                        if (_imageUrls.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ..._imageUrls.asMap().entries.map((e) =>
                              _buildUrlChip(e.value, e.key)),
                        ] else ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(children: [
                              Icon(Icons.info_outline,
                                  size: 16, color: Colors.grey[500]),
                              const SizedBox(width: 8),
                              Text('Sin evidencias adjuntas (opcional)',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey[500])),
                            ]),
                          ),
                        ],

                        const SizedBox(height: 32),

                        // ── Botones ─────────────────────────────────────
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _isSaving ? null : _cancel,
                                icon: const Icon(Icons.undo),
                                label: const Text('Cancelar'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: _isSaving ? null : _submit,
                                icon: _isSaving
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.check_circle_outline),
                                label: Text(_isSaving
                                    ? 'Registrando...'
                                    : 'Confirmar Completación'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUrlChip(String url, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.image_outlined, size: 18, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(url,
                style: const TextStyle(fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: Colors.red),
            onPressed: () => _removeImageUrl(index),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskSummary() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.task, size: 16, color: Colors.blue[700]),
            const SizedBox(width: 6),
            Text('Tarea a completar',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700])),
          ]),
          const SizedBox(height: 6),
          Text(widget.task.title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          if (widget.task.description?.isNotEmpty == true) ...[
            const SizedBox(height: 4),
            Text(widget.task.description!,
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
          if (widget.task.dueDate != null) ...[
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.calendar_today, size: 12, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                  'Vence: ${DateFormat('dd/MM/yyyy').format(widget.task.dueDate!)}',
                  style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionLabel(
      {required IconData icon,
      required String label,
      required bool required}) {
    return Row(children: [
      Icon(icon, size: 18, color: Colors.grey[700]),
      const SizedBox(width: 6),
      Text(label,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800])),
      if (required) ...[
        const SizedBox(width: 4),
        const Text('*',
            style:
                TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      ],
    ]);
  }
}