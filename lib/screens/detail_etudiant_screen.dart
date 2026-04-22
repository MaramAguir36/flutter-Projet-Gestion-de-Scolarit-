import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/etudiant.dart';
import '../theme/app_theme.dart';
import 'add_etudiant_screen.dart';

class DetailEtudiantScreen extends StatelessWidget {
  final Etudiant etudiant;
  const DetailEtudiantScreen({super.key, required this.etudiant});

  Color get _color {
    switch (etudiant.groupe) {
      case 'G1': return const Color(0xFF1565C0);
      case 'G2': return const Color(0xFF6A1B9A);
      case 'G3': return const Color(0xFF00695C);
      default:   return const Color(0xFFBF360C);
    }
  }

  Future<void> _call(BuildContext ctx) async {
    final uri = Uri(scheme: 'tel', path: etudiant.tel);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: _color,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    color: Colors.white),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddEtudiantScreen(existing: etudiant),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_color.withOpacity(0.85), _color],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.5),
                              width: 2),
                        ),
                        child: Center(
                          child: Text(
                            '${etudiant.prenom[0]}${etudiant.nom[0]}'
                                .toUpperCase(),
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 30,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        etudiant.nomComplet,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Groupe ${etudiant.groupe}',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _card('Informations', [
                    _row(Icons.badge_outlined,      'ID',         '#${etudiant.id}'),
                    _row(Icons.person_outline,      'Nom complet', etudiant.nomComplet),
                    _row(Icons.cake_outlined,       'Naissance',  DateFormat('dd/MM/yyyy').format(etudiant.dateNaiss)),
                    _row(Icons.hourglass_bottom,    'Âge',        '${etudiant.age} ans'),
                    _row(Icons.group_work_outlined, 'Groupe',     etudiant.groupe),
                    _row(Icons.phone_outlined,      'Téléphone',  etudiant.tel),
                  ]),
                  const SizedBox(height: 24),

                  // Bouton appel
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16)),
                      ),
                      onPressed: () => _call(context),
                      icon: const Icon(Icons.call, size: 22),
                      label: Text(
                        'Appeler ${etudiant.prenom}',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppTheme.textGrey,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
          ),
          const Divider(height: 1),
          ...rows,
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _color, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppTheme.textGrey)),
              Text(value,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppTheme.textDark,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}