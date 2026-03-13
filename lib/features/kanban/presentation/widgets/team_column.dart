import 'package:flutter/material.dart';
import '../../../team/data/team_model.dart';
import 'team_member_card.dart';

/// Columna estática que muestra el equipo agrupado por cargo
class TeamColumn extends StatelessWidget {
  final List<TeamMember> members;
  final bool isLoading;

  const TeamColumn({
    super.key,
    required this.members,
    this.isLoading = false,
  });

  /// Agrupa los miembros por cargo
  Map<String, List<TeamMember>> _groupByPost() {
    final Map<String, List<TeamMember>> grouped = {};
    
    for (var member in members) {
      final post = member.post ?? 'Sin cargo';
      if (!grouped.containsKey(post)) {
        grouped[post] = [];
      }
      grouped[post]!.add(member);
    }
    
    // Ordenar los grupos por cantidad de miembros (descendente)
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    
    return Map.fromEntries(sortedEntries);
  }

  /// Obtiene el icono según el cargo
  IconData _getIconForPost(String post) {
    final postLower = post.toLowerCase();
    
    if (postLower.contains('director') || postLower.contains('ceo')) {
      return Icons.business_center;
    } else if (postLower.contains('gerente') || postLower.contains('manager')) {
      return Icons.manage_accounts;
    } else if (postLower.contains('coordinador')) {
      return Icons.dashboard;
    } else if (postLower.contains('desarrollador') || postLower.contains('developer')) {
      return Icons.code;
    } else if (postLower.contains('diseñador') || postLower.contains('designer')) {
      return Icons.palette;
    } else if (postLower.contains('analista')) {
      return Icons.analytics;
    } else if (postLower.contains('qa') || postLower.contains('tester')) {
      return Icons.bug_report;
    } else if (postLower.contains('devops')) {
      return Icons.cloud;
    } else if (postLower.contains('sin cargo')) {
      return Icons.person_outline;
    } else {
      return Icons.work;
    }
  }

  /// Obtiene el color según el cargo
  MaterialColor _getColorForPost(String post) {
    final postLower = post.toLowerCase();
    
    if (postLower.contains('director') || postLower.contains('ceo')) {
      return Colors.purple;
    } else if (postLower.contains('gerente') || postLower.contains('manager')) {
      return Colors.indigo;
    } else if (postLower.contains('coordinador')) {
      return Colors.teal;
    } else if (postLower.contains('desarrollador') || postLower.contains('developer')) {
      return Colors.blue;
    } else if (postLower.contains('diseñador') || postLower.contains('designer')) {
      return Colors.pink;
    } else if (postLower.contains('analista')) {
      return Colors.orange;
    } else if (postLower.contains('qa') || postLower.contains('tester')) {
      return Colors.red;
    } else if (postLower.contains('devops')) {
      return Colors.green;
    } else if (postLower.contains('sin cargo')) {
      return Colors.grey;
    } else {
      return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupedMembers = _groupByPost();
    
    return Container(
      width: 300,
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
              gradient: LinearGradient(
                colors: [
                  Colors.blue[600]!,
                  Colors.blue[400]!,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.groups_rounded, 
                    color: Colors.white, 
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Equipo',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 18,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${members.length}',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lista de miembros agrupados
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : members.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Sin miembros',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        itemCount: groupedMembers.length,
                        itemBuilder: (context, index) {
                          final post = groupedMembers.keys.elementAt(index);
                          final groupMembers = groupedMembers[post]!;
                          final color = _getColorForPost(post);
                          final icon = _getIconForPost(post);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header del grupo
                              Container(
                                margin: EdgeInsets.only(
                                  bottom: 12,
                                  top: index == 0 ? 0 : 16,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: color.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      icon,
                                      size: 18,
                                      color: color[700],
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        post,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: color[700],
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${groupMembers.length}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Miembros del grupo
                              ...groupMembers.map((member) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: TeamMemberCard(
                                    member: member,
                                  ),
                                );
                              }),
                            ],
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}