// lib/features/kanban/presentation/widgets/task_detail_modal.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../boards/data/board_model.dart';
import '../../../tasks/data/task_service.dart';
import '../../../user/data/user_service.dart';
import '../../../user/data/user_model.dart';
import '../../../task-completions/data/task_completion_service.dart';
import '../../../task-completions/data/task_completion_model.dart';

class TaskDetailModal extends StatefulWidget {
  final Task task;
  final VoidCallback? onTaskUpdated;

  const TaskDetailModal({super.key, required this.task, this.onTaskUpdated});

  @override
  State<TaskDetailModal> createState() => _TaskDetailModalState();
}

class _TaskDetailModalState extends State<TaskDetailModal>
    with SingleTickerProviderStateMixin {
  final TaskService _taskService = TaskService();
  final UserService _userService = UserService();
  final TaskCompletionService _completionService = TaskCompletionService();
  final _formKey = GlobalKey<FormState>();
  final MapController _mapController = MapController();

  // Tab controller para las dos pestañas: Detalles | Historial
  late TabController _tabController;

  bool _isEditing = false;
  bool _isSaving = false;
  bool _isLoadingUsers = false;

  // Completaciones
  List<TaskCompletion> _completions = [];
  bool _isLoadingCompletions = false;
  bool _completionsLoaded = false;

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;

  // FocusNodes para control de teclado
  final FocusNode _titleFocus = FocusNode();
  final FocusNode _descriptionFocus = FocusNode();
  final FocusNode _latFocus = FocusNode();
  final FocusNode _lngFocus = FocusNode();

  String? _selectedPriority;
  DateTime? _selectedDueDate;
  List<User> _allUsers = [];
  List<String> _selectedUserIds = [];
  LatLng? _markerPosition;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Cargar completaciones al cambiar a la pestaña de historial
    _tabController.addListener(() {
      if (_tabController.index == 1 && !_completionsLoaded) {
        _loadCompletions();
      }
    });

    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController =
        TextEditingController(text: widget.task.description ?? '');
    _latitudeController =
        TextEditingController(text: widget.task.latitude ?? '');
    _longitudeController =
        TextEditingController(text: widget.task.longitude ?? '');

    _selectedPriority = widget.task.priority?.toUpperCase();
    _selectedDueDate = widget.task.dueDate;
    _selectedUserIds =
        widget.task.assignedUsers?.map((u) => u.id).toList() ?? [];

    if (widget.task.latitude != null && widget.task.longitude != null) {
      try {
        _markerPosition = LatLng(
          double.parse(widget.task.latitude!),
          double.parse(widget.task.longitude!),
        );
      } catch (_) {}
    }

    _loadAllUsers();

    _latitudeController.addListener(_updateMapFromFields);
    _longitudeController.addListener(_updateMapFromFields);

    // Rebuild en cambios de foco para mostrar/ocultar sufixIcon
    for (final fn in [
      _titleFocus,
      _descriptionFocus,
      _latFocus,
      _lngFocus
    ]) {
      fn.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _titleFocus.dispose();
    _descriptionFocus.dispose();
    _latFocus.dispose();
    _lngFocus.dispose();
    super.dispose();
  }

  void _dismissKeyboard() => FocusScope.of(context).unfocus();

  // ── Cargar completaciones ────────────────────────────────────────────────
  Future<void> _loadCompletions() async {
    setState(() => _isLoadingCompletions = true);
    try {
      final list =
          await _completionService.getCompletionsByTask(widget.task.id);
      if (mounted) {
        setState(() {
          _completions = list;
          _isLoadingCompletions = false;
          _completionsLoaded = true;
        });
      }
    } catch (e) {
      print('❌ Error al cargar completaciones: $e');
      if (mounted) {
        setState(() {
          _isLoadingCompletions = false;
          _completionsLoaded = true;
        });
      }
    }
  }

  Future<void> _loadAllUsers() async {
    setState(() => _isLoadingUsers = true);
    try {
      final users = await _userService.getUsers();
      if (mounted) setState(() { _allUsers = users; _isLoadingUsers = false; });
    } catch (e) {
      if (mounted) setState(() => _isLoadingUsers = false);
    }
  }

  void _updateMapFromFields() {
    if (_latitudeController.text.isNotEmpty &&
        _longitudeController.text.isNotEmpty) {
      try {
        final lat = double.parse(_latitudeController.text);
        final lng = double.parse(_longitudeController.text);
        setState(() => _markerPosition = LatLng(lat, lng));
        _mapController.move(_markerPosition!, 15.0);
      } catch (_) {}
    }
  }

  void _updateFieldsFromMap(LatLng position) {
    _latitudeController.text = position.latitude.toStringAsFixed(6);
    _longitudeController.text = position.longitude.toStringAsFixed(6);
  }

  Future<void> _showUserSelector() async {
    if (_allUsers.isEmpty && !_isLoadingUsers) await _loadAllUsers();
    final List<String> tempSelected = List.from(_selectedUserIds);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20)),
                    border:
                        Border(bottom: BorderSide(color: Colors.grey[200]!)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.people, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                          'Seleccionar Usuarios (${tempSelected.length})',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(
                            () => _selectedUserIds = List.from(tempSelected));
                        Navigator.pop(context);
                      },
                      child: const Text('Guardar'),
                    ),
                  ]),
                ),
                Expanded(
                  child: _isLoadingUsers
                      ? const Center(child: CircularProgressIndicator())
                      : _allUsers.isEmpty
                          ? const Center(
                              child: Text('No hay usuarios disponibles'))
                          : ListView.builder(
                              itemCount: _allUsers.length,
                              padding: const EdgeInsets.all(16),
                              itemBuilder: (context, index) {
                                final user = _allUsers[index];
                                final isSelected =
                                    tempSelected.contains(user.id);
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  elevation: isSelected ? 2 : 0,
                                  color: isSelected ? Colors.blue[50] : null,
                                  child: CheckboxListTile(
                                    value: isSelected,
                                    onChanged: (val) => setModalState(() {
                                      if (val == true)
                                        tempSelected.add(user.id);
                                      else
                                        tempSelected.remove(user.id);
                                    }),
                                    secondary: CircleAvatar(
                                      backgroundColor: Colors.blue,
                                      backgroundImage: user.photo != null
                                          ? NetworkImage(user.photo!)
                                          : null,
                                      child: user.photo == null
                                          ? Text(user.initials,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight:
                                                      FontWeight.bold))
                                          : null,
                                    ),
                                    title: Text(user.fullName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    subtitle: user.position != null
                                        ? Text(user.position!)
                                        : null,
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveChanges() async {
    _dismissKeyboard();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final updates = <String, dynamic>{
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        'assignedTo': _selectedUserIds,
        'priority': _selectedPriority,
        'dueDate': _selectedDueDate?.toIso8601String(),
        'latitude': _latitudeController.text.trim().isEmpty
            ? null
            : _latitudeController.text.trim(),
        'longitude': _longitudeController.text.trim().isEmpty
            ? null
            : _longitudeController.text.trim(),
      };

      print('📤 [TaskDetailModal] Payload: ${json.encode(updates)}');
      await _taskService.updateTask(widget.task.id, updates);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('✅ Tarea actualizada'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2)),
        );
        widget.onTaskUpdated?.call();
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('❌ Error: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('es', 'ES'),
    );
    if (picked != null) setState(() => _selectedDueDate = picked);
  }

  // ════════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _dismissKeyboard,
      behavior: HitTestBehavior.translucent,
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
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
                // ── Header ──────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20)),
                    border: Border(
                        bottom: BorderSide(color: Colors.grey[200]!)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.task_alt,
                              color: Colors.blue, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _isEditing
                                  ? 'Editar Tarea'
                                  : 'Detalles de Tarea',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          // Botón cerrar teclado
                          IconButton(
                            icon: Icon(Icons.keyboard_hide,
                                color: Colors.grey[500]),
                            tooltip: 'Cerrar teclado',
                            onPressed: _dismissKeyboard,
                          ),
                          if (!_isEditing)
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.blue),
                              onPressed: () =>
                                  setState(() => _isEditing = true),
                              tooltip: 'Editar',
                            ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      // ── Tabs ─────────────────────────────────────────
                      TabBar(
                        controller: _tabController,
                        labelColor: Colors.blue,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: Colors.blue,
                        tabs: const [
                          Tab(icon: Icon(Icons.info_outline), text: 'Detalles'),
                          Tab(
                              icon: Icon(Icons.history),
                              text: 'Historial'),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Contenido de las tabs ───────────────────────────────
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // ─── TAB 1: Detalles ───────────────────────────
                      _buildDetallesTab(scrollController),
                      // ─── TAB 2: Historial de completaciones ─────────
                      _buildHistorialTab(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── TAB DETALLES ────────────────────────────────────────────────────────────
  Widget _buildDetallesTab(ScrollController scrollController) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Form(
      key: _formKey,
      child: ListView(
        controller: scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20, 20, 20,
            bottomInset > 0 ? bottomInset + 16 : 24),
        children: [
          _buildInfoSection('Información General', Icons.info_outline, [
            _buildReadOnlyField('ID', widget.task.id),
            if (widget.task.createdAt != null)
              _buildReadOnlyField('Creado',
                  DateFormat('dd/MM/yyyy HH:mm').format(widget.task.createdAt!)),
            if (widget.task.updatedAt != null)
              _buildReadOnlyField('Actualizado',
                  DateFormat('dd/MM/yyyy HH:mm').format(widget.task.updatedAt!)),
          ]),
          const SizedBox(height: 24),

          _buildEditableTextField(
            label: 'Título',
            controller: _titleController,
            focusNode: _titleFocus,
            icon: Icons.title,
            textInputAction: TextInputAction.next,
            onSubmitted: () =>
                FocusScope.of(context).requestFocus(_descriptionFocus),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'El título es requerido'
                : null,
          ),
          const SizedBox(height: 16),

          _buildEditableTextField(
            label: 'Descripción',
            controller: _descriptionController,
            focusNode: _descriptionFocus,
            icon: Icons.description,
            maxLines: 4,
            textInputAction: TextInputAction.done,
            onSubmitted: _dismissKeyboard,
          ),
          const SizedBox(height: 16),

          _buildPriorityDropdown(),
          const SizedBox(height: 16),

          _buildDateField(),
          const SizedBox(height: 24),

          _buildAssignedUsersSection(),
          const SizedBox(height: 24),

          _buildLocationSection(),
          const SizedBox(height: 24),

          if (_isEditing)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () {
                            _dismissKeyboard();
                            setState(() {
                              _isEditing = false;
                              _titleController.text = widget.task.title;
                              _descriptionController.text =
                                  widget.task.description ?? '';
                              _latitudeController.text =
                                  widget.task.latitude ?? '';
                              _longitudeController.text =
                                  widget.task.longitude ?? '';
                              _selectedPriority =
                                  widget.task.priority?.toUpperCase();
                              _selectedDueDate = widget.task.dueDate;
                              _selectedUserIds = widget.task.assignedUsers
                                      ?.map((u) => u.id)
                                      .toList() ??
                                  [];
                            });
                          },
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white)))
                        : const Text('Guardar'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ── TAB HISTORIAL ───────────────────────────────────────────────────────────
  Widget _buildHistorialTab() {
    if (_isLoadingCompletions) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_completions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_toggle_off, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Sin completaciones registradas',
                style: TextStyle(fontSize: 16, color: Colors.grey[500])),
            const SizedBox(height: 8),
            Text('Arrastra esta tarea al tablero final\npara registrar una.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey[400])),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _loadCompletions,
              icon: const Icon(Icons.refresh),
              label: const Text('Recargar'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _completions.length,
      itemBuilder: (context, index) {
        // Más reciente primero
        final c = _completions[_completions.length - 1 - index];
        return _buildCompletionCard(c, index == 0);
      },
    );
  }

  Widget _buildCompletionCard(TaskCompletion c, bool isLatest) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isLatest ? Colors.green[300]! : Colors.grey[200]!,
            width: isLatest ? 2 : 1),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isLatest ? Colors.green[50] : Colors.grey[50],
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle,
                    color: isLatest ? Colors.green : Colors.grey,
                    size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    c.completedByName ?? 'Usuario desconocido',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
                if (isLatest)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('Última',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                const SizedBox(width: 8),
                Text(
                  c.completedAt != null
                      ? DateFormat('dd/MM/yyyy HH:mm').format(c.completedAt!)
                      : '—',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Descripción
                if (c.description != null && c.description!.isNotEmpty) ...[
                  Row(children: [
                    Icon(Icons.description_outlined,
                        size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Text('Descripción',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700])),
                  ]),
                  const SizedBox(height: 4),
                  Text(c.description!,
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey[800])),
                  const SizedBox(height: 12),
                ],

                // Notas
                if (c.notes != null && c.notes!.isNotEmpty) ...[
                  Row(children: [
                    Icon(Icons.notes, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Text('Notas',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700])),
                  ]),
                  const SizedBox(height: 4),
                  Text(c.notes!,
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey[800])),
                  const SizedBox(height: 12),
                ],

                // Evidencias
                if (c.imageUrls != null && c.imageUrls!.isNotEmpty) ...[
                  Row(children: [
                    Icon(Icons.photo_library_outlined,
                        size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Text('Evidencias (${c.imageUrls!.length})',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700])),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: c.imageUrls!.map((url) {
                      return GestureDetector(
                        onTap: () => _showImagePreview(url),
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[100],
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.broken_image,
                                      size: 24, color: Colors.grey[400]),
                                  Text('Error',
                                      style: TextStyle(
                                          fontSize: 9,
                                          color: Colors.grey[400])),
                                ],
                              ),
                            ),
                            loadingBuilder: (_, child, progress) =>
                                progress == null
                                    ? child
                                    : const Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2),
                                        ),
                                      ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],

                // Sin contenido
                if ((c.description == null || c.description!.isEmpty) &&
                    (c.notes == null || c.notes!.isEmpty) &&
                    (c.imageUrls == null || c.imageUrls!.isEmpty))
                  Text('Sin detalles adicionales.',
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[400],
                          fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showImagePreview(String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.network(url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.broken_image,
                            color: Colors.white, size: 64),
                      )),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Widgets de formulario ───────────────────────────────────────────────────
  Widget _buildInfoSection(
      String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, size: 20, color: Colors.blue[700]),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800])),
        ]),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text('$label:',
                style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableTextField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    VoidCallback? onSubmitted,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: _isEditing,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted != null ? (_) => onSubmitted() : null,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: !_isEditing,
        fillColor: _isEditing ? null : Colors.grey[100],
        // ✓ para cerrar teclado cuando el campo tiene foco
        suffixIcon: _isEditing && focusNode.hasFocus
            ? IconButton(
                icon:
                    const Icon(Icons.check, color: Colors.blue, size: 20),
                tooltip: 'Cerrar teclado',
                onPressed: _dismissKeyboard,
              )
            : null,
      ),
    );
  }

  Widget _buildPriorityDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedPriority,
      decoration: InputDecoration(
        labelText: 'Prioridad',
        prefixIcon: const Icon(Icons.flag, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: !_isEditing,
        fillColor: _isEditing ? null : Colors.grey[100],
      ),
      items: const [
        DropdownMenuItem(value: 'HIGH', child: Text('Alta')),
        DropdownMenuItem(value: 'MEDIUM', child: Text('Media')),
        DropdownMenuItem(value: 'LOW', child: Text('Baja')),
      ],
      onChanged: _isEditing
          ? (v) => setState(() => _selectedPriority = v)
          : null,
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _isEditing ? _selectDate : null,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Fecha de vencimiento',
          prefixIcon: const Icon(Icons.calendar_today, size: 20),
          suffixIcon: _isEditing && _selectedDueDate != null
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () => setState(() => _selectedDueDate = null))
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: !_isEditing,
          fillColor: _isEditing ? null : Colors.grey[100],
        ),
        child: Text(
          _selectedDueDate != null
              ? DateFormat('dd/MM/yyyy').format(_selectedDueDate!)
              : 'Sin fecha',
          style: TextStyle(
              color: _selectedDueDate != null ? Colors.black : Colors.grey),
        ),
      ),
    );
  }

  Widget _buildAssignedUsersSection() {
    final assigned =
        _allUsers.where((u) => _selectedUserIds.contains(u.id)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.people, size: 20, color: Colors.blue[700]),
          const SizedBox(width: 8),
          Text('Usuarios Asignados',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800])),
          const Spacer(),
          if (_isEditing)
            TextButton.icon(
              onPressed: _showUserSelector,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Editar'),
            ),
        ]),
        const SizedBox(height: 12),
        if (_selectedUserIds.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(children: [
              Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
              const SizedBox(width: 8),
              Text('No hay usuarios asignados',
                  style: TextStyle(color: Colors.grey[600])),
            ]),
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: (assigned.isNotEmpty
                    ? assigned
                    : (widget.task.assignedUsers ?? [])
                        .map((u) => User(
                            id: u.id,
                            name: u.name ?? '',
                            lastName: u.lastName ?? '',
                            email: u.email ?? '',
                            photo: u.photo,
                            position: u.position))
                        .toList())
                .map((u) => _buildUserChip(
                      initials: u.initials,
                      fullName: u.fullName,
                      position: u.position,
                      photo: u.photo,
                    ))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildUserChip({
    required String initials,
    required String fullName,
    String? position,
    String? photo,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.blue,
            backgroundImage: photo != null ? NetworkImage(photo) : null,
            child: photo == null
                ? Text(initials,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold))
                : null,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(fullName,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              if (position != null)
                Text(position,
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey[600])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.location_on, size: 20, color: Colors.blue[700]),
          const SizedBox(width: 8),
          Text('Ubicación',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800])),
        ]),
        const SizedBox(height: 12),
        if (_markerPosition != null)
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            clipBehavior: Clip.antiAlias,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _markerPosition!,
                initialZoom: 15.0,
                onTap: _isEditing
                    ? (_, point) {
                        setState(() {
                          _markerPosition = point;
                          _updateFieldsFromMap(point);
                        });
                      }
                    : null,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'dev.fleaflet.flutter_map.example',
                  tileProvider: NetworkTileProvider(),
                ),
                MarkerLayer(markers: [
                  Marker(
                    point: _markerPosition!,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on,
                        size: 40, color: Colors.red),
                  ),
                ]),
              ],
            ),
          )
        else if (_isEditing)
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_location, size: 32, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text('Ingresa coordenadas para ver el mapa',
                      style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildEditableTextField(
                label: 'Latitud',
                controller: _latitudeController,
                focusNode: _latFocus,
                icon: Icons.my_location,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true, signed: true),
                textInputAction: TextInputAction.next,
                onSubmitted: () =>
                    FocusScope.of(context).requestFocus(_lngFocus),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildEditableTextField(
                label: 'Longitud',
                controller: _longitudeController,
                focusNode: _lngFocus,
                icon: Icons.explore,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true, signed: true),
                textInputAction: TextInputAction.done,
                onSubmitted: _dismissKeyboard,
              ),
            ),
          ],
        ),
      ],
    );
  }
}