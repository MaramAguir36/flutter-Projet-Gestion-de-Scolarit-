import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/etudiant_provider.dart';
import '../models/etudiant.dart';
import '../theme/app_theme.dart';
import '../widgets/etudiant_card.dart';
import 'add_etudiant_screen.dart';
import 'detail_etudiant_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Etudiant> _filtered = [];
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedGroupe = 'Tous';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() => _applyFilters(_searchCtrl.text, _selectedGroupe));
  }

  void _applyFilters(String query, String groupe) {
    final all = EtudiantProvider.getAll();
    _filtered = all.where((e) {
      final q = query.toLowerCase();
      final matchQ = q.isEmpty ||
          e.nom.toLowerCase().contains(q) ||
          e.prenom.toLowerCase().contains(q) ||
          e.tel.contains(q) ||
          e.groupe.toLowerCase().contains(q);
      final matchG = groupe == 'Tous' || e.groupe == groupe;
      return matchQ && matchG;
    }).toList();
  }

  Future<void> _callEtudiant(Etudiant e) async {
    final uri = Uri(scheme: 'tel', path: e.tel);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Appel vers ${e.nomComplet}...'),
            backgroundColor: AppTheme.secondary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _confirmDelete(Etudiant e) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Supprimer ?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
          'Voulez-vous supprimer ${e.nomComplet} ?',
          style: GoogleFonts.poppins(color: AppTheme.textGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              EtudiantProvider.delete(e.id);
              Navigator.pop(context);
              _refresh();
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groupes = EtudiantProvider.getGroupes();
    final total = EtudiantProvider.getAll().length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0A0E27), Color(0xFF1565C0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.school,
                                  color: Colors.white, size: 26),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gestion Scolarité',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  'Année 2024/2025',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white60,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _statCard(
                                '$total', 'Étudiants', Icons.people),
                            const SizedBox(width: 12),
                            _statCard(
                              '${groupes.length - 1}',
                              'Groupes',
                              Icons.group_work,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Container(
                color: const Color(0xFF1565C0),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (q) =>
                      setState(() => _applyFilters(q, _selectedGroupe)),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText:
                        'Rechercher nom, prénom, groupe, tél...',
                    hintStyle: const TextStyle(
                        color: Colors.white54, fontSize: 13),
                    prefixIcon: const Icon(Icons.search,
                        color: Colors.white60, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.white60, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() =>
                                  _applyFilters('', _selectedGroupe));
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ),
          ),

          // ── Filtres Groupe ───────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: groupes.map((g) {
                    final sel = _selectedGroupe == g;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedGroupe = g;
                        _applyFilters(_searchCtrl.text, g);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppTheme.secondary
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: sel
                                ? AppTheme.secondary
                                : Colors.grey.shade200,
                          ),
                          boxShadow: sel
                              ? [
                                  BoxShadow(
                                    color: AppTheme.secondary
                                        .withOpacity(0.30),
                                    blurRadius: 8,
                                  )
                                ]
                              : [],
                        ),
                        child: Text(
                          g,
                          style: GoogleFonts.poppins(
                            color: sel
                                ? Colors.white
                                : AppTheme.textGrey,
                            fontWeight: sel
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          // ── Résultat count ───────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
              child: Text(
                '${_filtered.length} étudiant${_filtered.length > 1 ? 's' : ''} trouvé${_filtered.length > 1 ? 's' : ''}',
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppTheme.textGrey,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ),

          // ── Liste ────────────────────────────
          _filtered.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 64,
                            color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          'Aucun étudiant trouvé',
                          style: GoogleFonts.poppins(
                              color: AppTheme.textGrey,
                              fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => EtudiantCard(
                      etudiant: _filtered[i],
                      index: i,                        // ✅ AJOUTÉ
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailEtudiantScreen(
                                etudiant: _filtered[i]),
                          ),
                        );
                        _refresh();
                      },
                      onCall: () => _callEtudiant(_filtered[i]),
                      onDelete: () => _confirmDelete(_filtered[i]),
                    ),
                    childCount: _filtered.length,
                  ),
                ),

          const SliverToBoxAdapter(child: SizedBox(height: 90)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const AddEtudiantScreen()),
          );
          _refresh();
        },
        icon: const Icon(Icons.person_add_alt_1, size: 20),
        label: Text('Ajouter',
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
                Text(label,
                    style: GoogleFonts.poppins(
                        color: Colors.white60, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}