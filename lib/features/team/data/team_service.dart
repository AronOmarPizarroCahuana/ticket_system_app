import 'dart:convert';
import '../../../core/utils/http_client.dart';
import 'team_model.dart';

/// Servicio para manejar operaciones de equipo
class TeamService {
  static final TeamService _instance = TeamService._internal();
  factory TeamService() => _instance;
  TeamService._internal();

  final HttpClient _httpClient = HttpClient();

  /// Obtener equipo completo agrupado por roles
  Future<List<TeamByRole>> getTeam() async {
    try {
      print('🔵 Obteniendo equipo desde /users/team');
      
      final response = await _httpClient.get('/users/team');

      print('🔵 Response status: ${response.statusCode}');
      print('🔵 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final teamResponse = TeamResponse.fromJson(jsonData);

        if (teamResponse.isSuccess && teamResponse.data != null) {
          print('✅ Equipo obtenido: ${teamResponse.data!.length} roles');
          return teamResponse.data!;
        } else {
          throw Exception(teamResponse.message);
        }
      } else {
        throw Exception('Error al obtener el equipo: ${response.statusCode}');
      }
    } catch (e) {
      print('🔴 Error en getTeam: $e');
      throw Exception('Error al conectar con el servidor: $e');
    }
  }

  /// Obtener todos los miembros del equipo (sin agrupar)
  Future<List<TeamMember>> getAllMembers() async {
    try {
      final teamByRole = await getTeam();
      
      // Aplanar la lista de miembros
      final allMembers = <TeamMember>[];
      for (var roleGroup in teamByRole) {
        allMembers.addAll(roleGroup.members);
      }
      
      return allMembers;
    } catch (e) {
      throw Exception('Error al obtener miembros: $e');
    }
  }
}