import 'dart:io';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/etudiant.dart';
import '../theme/app_theme.dart';

class EtudiantCard extends StatelessWidget {
  final Etudiant etudiant;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onCall;
  final VoidCallback onDelete;

  const EtudiantCard({
    super.key,
    required this.etudiant,
    required this.index,
    required this.onTap,
    required this.onCall,
    required this.onDelete,
  });

  Color get _color {
    switch (etudiant.groupe) {
      case 'G1': return const Color(0xFF1565C0);
      case 'G2': return const Color(0xFF6A1B9A);
      case 'G3': return const Color(0xFF00695C);
      case 'G4': return const Color(0xFFBF360C);
      default:   return AppTheme.secondary;
    }
  }

  String get _initiales =>
      '${etudiant.prenom[0]}${etudiant.nom[0]}'.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return FadeInUp(
      delay: Duration(milliseconds: index * 80),
      duration: const Duration(milliseconds: 400),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Bande colorée
                  Container(width: 5, color: color),

                  // Photo ou Avatar
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: _buildAvatar(color),
                  ),

                  // Infos
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 14),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Text(
                            etudiant.nomComplet,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              _chip(etudiant.groupe, color),
                              const SizedBox(width: 8),
                              _chip('${etudiant.age} ans',
                                  AppTheme.textGrey),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.phone_outlined,
                                  size: 13,
                                  color:
                                      color.withOpacity(0.7)),
                              const SizedBox(width: 4),
                              Text(
                                etudiant.tel,
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppTheme.textGrey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Actions
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        _actionBtn(
                          icon: Icons.call,
                          color: AppTheme.success,
                          onTap: onCall,
                        ),
                        const SizedBox(height: 8),
                        _actionBtn(
                          icon: Icons.delete_outline,
                          color: AppTheme.danger,
                          onTap: onDelete,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(Color color) {
    if (etudiant.photo != null && etudiant.photo!.isNotEmpty) {
      return Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          image: DecorationImage(
            image: FileImage(File(etudiant.photo!)),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.85), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          _initiales,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 19),
      ),
    );
  }
}