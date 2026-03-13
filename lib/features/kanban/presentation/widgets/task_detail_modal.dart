// lib/features/kanban/presentation/widgets/task_detail_modal.dart
import 'dart:convert'; // ← AGREGAR ESTA LÍNEA
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../boards/data/board_model.dart';
import '../../../tasks/data/task_service.dart';
import '../../../user/data/user_service.dart';
import '../../../user/data/user_model.dart';

class TaskDetailModal extends StatefulWidget {
  final Task task;
  final VoidCallback? onTaskUpdated;

  const TaskDetailModal({super.key, required this.task, this.onTaskUpdated});

  @override
  State<TaskDetailModal> createState() => _TaskDetailModalState();
}

class _TaskDetailModalState extends State<TaskDetailModal> {
  final TaskService _taskService = TaskService();
  final UserService _userService = UserService();
  final _formKey = GlobalKey<FormState>();
  final MapController _mapController = MapController();

  bool _isEditing = false;
  bool _isSaving = false;
  bool _isLoadingUsers = false;

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;

  String? _selectedPriority;
  DateTime? _selectedDueDate;
  List<User> _allUsers = [];
  List<String> _selectedUserIds = [];
  LatLng? _markerPosition;

  @override
  void initState() {
    super.initState();
    print('🚀 [TaskDetailModal] initState() INICIADO');

    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(
      text: widget.task.description ?? '',
    );
    _latitudeController = TextEditingController(
      text: widget.task.latitude ?? '',
    );
    _longitudeController = TextEditingController(
      text: widget.task.longitude ?? '',
    );

    _selectedPriority = widget.task.priority?.toUpperCase();
    _selectedDueDate = widget.task.dueDate;

    // Inicializar usuarios seleccionados
    _selectedUserIds =
        widget.task.assignedUsers?.map((u) => u.id).toList() ?? [];
    print('📋 [TaskDetailModal] Usuarios ya asignados: $_selectedUserIds');

    // Inicializar posición del marcador
    if (widget.task.latitude != null && widget.task.longitude != null) {
      try {
        _markerPosition = LatLng(
          double.parse(widget.task.latitude!),
          double.parse(widget.task.longitude!),
        );
      } catch (e) {
        _markerPosition = null;
      }
    }

    print('📞 [TaskDetailModal] Llamando a _loadAllUsers() desde initState...');
    _loadAllUsers();

    // Listeners para actualizar el mapa cuando cambien los campos
    _latitudeController.addListener(_updateMapFromFields);
    _longitudeController.addListener(_updateMapFromFields);

    print('✅ [TaskDetailModal] initState() COMPLETADO');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _loadAllUsers() async {
    print('🎬 [TaskDetailModal] _loadAllUsers() INICIADO');
    setState(() => _isLoadingUsers = true);
    try {
      print('📞 [TaskDetailModal] Llamando a _userService.getUsers()...');
      final users = await _userService.getUsers();
      print('✅ [TaskDetailModal] Usuarios recibidos: ${users.length}');
      setState(() {
        _allUsers = users;
        _isLoadingUsers = false;
      });
      print(
        '💾 [TaskDetailModal] Estado actualizado con ${_allUsers.length} usuarios',
      );
    } catch (e) {
      print('❌ [TaskDetailModal] Error capturado: $e');
      setState(() => _isLoadingUsers = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al cargar usuarios: $e')));
      }
    }
  }

  void _updateMapFromFields() {
    if (_latitudeController.text.isNotEmpty &&
        _longitudeController.text.isNotEmpty) {
      try {
        final lat = double.parse(_latitudeController.text);
        final lng = double.parse(_longitudeController.text);
        setState(() {
          _markerPosition = LatLng(lat, lng);
        });
        _mapController.move(_markerPosition!, 15.0);
      } catch (e) {
        // Ignorar errores de parseo mientras el usuario escribe
      }
    }
  }

  void _updateFieldsFromMap(LatLng position) {
    _latitudeController.text = position.latitude.toStringAsFixed(6);
    _longitudeController.text = position.longitude.toStringAsFixed(6);
  }

  String _getUserInitials(User user) {
    // Tu modelo User ya tiene el getter 'initials'
    return user.initials;
  }

  String _getUserFullName(User user) {
    // Tu modelo User ya tiene el getter 'fullName'
    return user.fullName;
  }

  Future<void> _showUserSelector() async {
    print('🎯 [TaskDetailModal] _showUserSelector() INICIADO');
    print('📋 [TaskDetailModal] _allUsers.length = ${_allUsers.length}');
    print('📋 [TaskDetailModal] _isLoadingUsers = $_isLoadingUsers');

    // Asegurar que los usuarios estén cargados
    if (_allUsers.isEmpty && !_isLoadingUsers) {
      print('⚠️ [TaskDetailModal] Lista vacía, cargando usuarios...');
      await _loadAllUsers();
    }

    print('📋 [TaskDetailModal] IDs seleccionados: $_selectedUserIds');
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
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[200]!),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.people, color: Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Seleccionar Usuarios (${tempSelected.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(
                            () => _selectedUserIds = List.from(tempSelected),
                          );
                          Navigator.pop(context);
                        },
                        child: const Text('Guardar'),
                      ),
                    ],
                  ),
                ),

                // Lista de usuarios
                Expanded(
                  child: _isLoadingUsers
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('Cargando usuarios...'),
                            ],
                          ),
                        )
                      : _allUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No hay usuarios disponibles',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _allUsers.length,
                          padding: const EdgeInsets.all(16),
                          itemBuilder: (context, index) {
                            final user = _allUsers[index];
                            final isSelected = tempSelected.contains(user.id);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              elevation: isSelected ? 2 : 0,
                              color: isSelected ? Colors.blue[50] : null,
                              child: CheckboxListTile(
                                value: isSelected,
                                onChanged: (bool? value) {
                                  setModalState(() {
                                    if (value == true) {
                                      tempSelected.add(user.id);
                                    } else {
                                      tempSelected.remove(user.id);
                                    }
                                  });
                                },
                                secondary: CircleAvatar(
                                  backgroundColor: Colors.blue,
                                  backgroundImage: user.photo != null
                                      ? NetworkImage(user.photo!)
                                      : null,
                                  child: user.photo == null
                                      ? Text(
                                          _getUserInitials(user),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : null,
                                ),
                                title: Text(
                                  _getUserFullName(user),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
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
  if (!_formKey.currentState!.validate()) return;

  setState(() => _isSaving = true);

  try {
    print('📤 [TaskDetailModal] Guardando cambios...');
    print('   IDs seleccionados: $_selectedUserIds');

    final updates = <String, dynamic>{
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim().isEmpty 
          ? null 
          : _descriptionController.text.trim(),
      'assignedTo': _selectedUserIds, // ← Array de IDs (puede estar vacío)
      'priority': _selectedPriority,
      'dueDate': _selectedDueDate?.toIso8601String(),
      'latitude': _latitudeController.text.trim().isEmpty 
          ? null 
          : _latitudeController.text.trim(),
      'longitude': _longitudeController.text.trim().isEmpty 
          ? null 
          : _longitudeController.text.trim(),
    };

    print('📤 [TaskDetailModal] Payload final:');
    print('   ${json.encode(updates)}');

    await _taskService.updateTask(widget.task.id, updates);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Tarea actualizada'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      widget.onTaskUpdated?.call();
      Navigator.of(context).pop();
    }
  } catch (e) {
    print('❌ [TaskDetailModal] Error al guardar: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _isSaving = false);
    }
  }
}

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('es', 'ES'),
    );

    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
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
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.task_alt, color: Colors.blue, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isEditing ? 'Editar Tarea' : 'Detalles de Tarea',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (!_isEditing)
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => setState(() => _isEditing = true),
                        tooltip: 'Editar',
                      ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              // Contenido
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    children: [
                      // ID y fechas
                      _buildInfoSection(
                        'Información General',
                        Icons.info_outline,
                        [
                          _buildReadOnlyField('ID', widget.task.id),
                          if (widget.task.createdAt != null)
                            _buildReadOnlyField(
                              'Creado',
                              DateFormat(
                                'dd/MM/yyyy HH:mm',
                              ).format(widget.task.createdAt!),
                            ),
                          if (widget.task.updatedAt != null)
                            _buildReadOnlyField(
                              'Actualizado',
                              DateFormat(
                                'dd/MM/yyyy HH:mm',
                              ).format(widget.task.updatedAt!),
                            ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Título
                      _buildEditableTextField(
                        label: 'Título',
                        controller: _titleController,
                        icon: Icons.title,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El título es requerido';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Descripción
                      _buildEditableTextField(
                        label: 'Descripción',
                        controller: _descriptionController,
                        icon: Icons.description,
                        maxLines: 4,
                      ),

                      const SizedBox(height: 16),

                      // Prioridad
                      _buildPriorityDropdown(),

                      const SizedBox(height: 16),

                      // Fecha de vencimiento
                      _buildDateField(),

                      const SizedBox(height: 24),

                      // Usuarios asignados
                      _buildAssignedUsersSection(),

                      const SizedBox(height: 24),

                      // Ubicación con mapa
                      _buildLocationSection(),

                      const SizedBox(height: 24),

                      // Botones de acción
                      if (_isEditing) ...[
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _isSaving
                                    ? null
                                    : () {
                                        setState(() {
                                          _isEditing = false;
                                          // Restaurar valores originales
                                          _titleController.text =
                                              widget.task.title;
                                          _descriptionController.text =
                                              widget.task.description ?? '';
                                          _latitudeController.text =
                                              widget.task.latitude ?? '';
                                          _longitudeController.text =
                                              widget.task.longitude ?? '';
                                          _selectedPriority = widget
                                              .task
                                              .priority
                                              ?.toUpperCase();
                                          _selectedDueDate =
                                              widget.task.dueDate;
                                          _selectedUserIds =
                                              widget.task.assignedUsers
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
                                  foregroundColor: Colors.white,
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                    : const Text('Guardar'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoSection(String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.blue[700]),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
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
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: _isEditing,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: !_isEditing,
        fillColor: _isEditing ? null : Colors.grey[100],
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
          ? (value) => setState(() => _selectedPriority = value)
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
                  onPressed: () => setState(() => _selectedDueDate = null),
                )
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
            color: _selectedDueDate != null ? Colors.black : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildAssignedUsersSection() {
    // Obtener usuarios asignados del servicio
    final assignedUsersFromService = _allUsers
        .where((u) => _selectedUserIds.contains(u.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.people, size: 20, color: Colors.blue[700]),
            const SizedBox(width: 8),
            Text(
              'Usuarios Asignados',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const Spacer(),
            if (_isEditing)
              TextButton.icon(
                onPressed: _showUserSelector,
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Editar'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_selectedUserIds.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
                const SizedBox(width: 8),
                Text(
                  'No hay usuarios asignados',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          )
        else if (assignedUsersFromService.isNotEmpty)
          // Mostrar usuarios del servicio (datos completos)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: assignedUsersFromService.map((user) {
              return _buildUserChip(
                initials: _getUserInitials(user),
                fullName: _getUserFullName(user),
                position: user.position,
                photo: user.photo,
              );
            }).toList(),
          )
        else
          // Fallback: mostrar usuarios de la tarea original
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                widget.task.assignedUsers?.map((user) {
                  return _buildUserChip(
                    initials: user.initials,
                    fullName: user.fullName,
                    position: user.position,
                    photo: user.photo,
                  );
                }).toList() ??
                [],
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
                ? Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                fullName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (position != null)
                Text(
                  position,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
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
        Row(
          children: [
            Icon(Icons.location_on, size: 20, color: Colors.blue[700]),
            const SizedBox(width: 8),
            Text(
              'Ubicación',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Mapa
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
                    ? (tapPosition, point) {
                        setState(() {
                          _markerPosition = point;
                          _updateFieldsFromMap(point);
                        });
                      }
                    : null,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'dev.fleaflet.flutter_map.example',
                  tileProvider: NetworkTileProvider(),
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _markerPosition!,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        size: 40,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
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
                  Text(
                    'Ingresa coordenadas para ver el mapa',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 12),

        // Campos de lat/long en fila
        Row(
          children: [
            Expanded(
              child: _buildEditableTextField(
                label: 'Latitud',
                controller: _latitudeController,
                icon: Icons.my_location,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildEditableTextField(
                label: 'Longitud',
                controller: _longitudeController,
                icon: Icons.explore,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
