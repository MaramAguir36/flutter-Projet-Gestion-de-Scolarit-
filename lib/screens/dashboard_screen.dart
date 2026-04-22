import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/etudiant_provider.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final etudiants = EtudiantProvider.getAll();
    final total = etudiants.length;

    final Map<String, int> parGroupe = {};
    for (final e in etudiants) {
      parGroupe[e.groupe] = (parGroupe[e.groupe] ?? 0) + 1;
    }

    final double moyAge = etudiants.isEmpty
        ? 0
        : etudiants.map((e) => e.age).reduce((a, b) => a + b) /
            etudiants.length;

    final groupColors = [
      const Color(0xFF1565C0),
      const Color(0xFF6A1B9A),
      const Color(0xFF00695C),
      const Color(0xFFBF360C),
    ];

    final keys = parGroupe.keys.toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D1B2A), Color(0xFF1E3A5F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '📊 Dashboard',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Vue globale de la scolarité',
                          style: GoogleFonts.poppins(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ── Stat Cards ───────────────
                  Row(
                    children: [
                      _statCard(
                        '$total',
                        'Étudiants',
                        Icons.people_alt_rounded,
                        AppTheme.secondary,
                        0,
                      ),
                      const SizedBox(width: 12),
                      _statCard(
                        '${parGroupe.length}',
                        'Groupes',
                        Icons.group_work_rounded,
                        AppTheme.success,
                        1,
                      ),
                      const SizedBox(width: 12),
                      _statCard(
                        moyAge.toStringAsFixed(1),
                        'Âge moy.',
                        Icons.cake_rounded,
                        AppTheme.gold,
                        2,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Pie Chart ────────────────
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Répartition par groupe',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 200,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 45,
                                sections: List.generate(
                                  keys.length,
                                  (i) {
                                    final color = groupColors[
                                        i % groupColors.length];
                                    final val = parGroupe[keys[i]]!;
                                    return PieChartSectionData(
                                      value: val.toDouble(),
                                      title: '${keys[i]}\n$val',
                                      color: color,
                                      radius: 60,
                                      titleStyle: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Légende
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: List.generate(
                              keys.length,
                              (i) {
                                final color = groupColors[
                                    i % groupColors.length];
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: color,
                                        borderRadius:
                                            BorderRadius.circular(3),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${keys[i]} (${parGroupe[keys[i]]})',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppTheme.textGrey,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Bar Chart ────────────────
                  FadeInUp(
                    delay: const Duration(milliseconds: 350),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Étudiants par groupe',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 180,
                            child: BarChart(
                              BarChartData(
                                alignment:
                                    BarChartAlignment.spaceAround,
                                maxY: (parGroupe.values.isEmpty
                                        ? 1
                                        : parGroupe.values.reduce(
                                            (a, b) => a > b ? a : b))
                                    .toDouble() + 1,
                                barTouchData:
                                    BarTouchData(enabled: true),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 28,
                                      getTitlesWidget: (val, meta) {
                                        return Text(
                                          val.toInt().toString(),
                                          style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            color: AppTheme.textGrey,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (val, meta) {
                                        final idx = val.toInt();
                                        final isValid = idx >= 0 &&
                                            idx < keys.length;
                                        if (isValid) {
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(
                                                    top: 6),
                                            child: Text(
                                              keys[idx],
                                              style:
                                                  GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight:
                                                    FontWeight.w600,
                                                color:
                                                    AppTheme.textDark,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox();
                                      },
                                    ),
                                  ),
                                  rightTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                        showTitles: false),
                                  ),
                                  topTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                        showTitles: false),
                                  ),
                                ),
                                gridData: FlGridData(
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (val) {
                                    return FlLine(
                                      color: Colors.grey.shade100,
                                      strokeWidth: 1,
                                    );
                                  },
                                ),
                                borderData: FlBorderData(show: false),
                                barGroups: List.generate(
                                  keys.length,
                                  (i) => BarChartGroupData(
                                    x: i,
                                    barRods: [
                                      BarChartRodData(
                                        toY: parGroupe[keys[i]]!
                                            .toDouble(),
                                        color: groupColors[
                                            i % groupColors.length],
                                        width: 28,
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String value,
    String label,
    IconData icon,
    Color color,
    int delay,
  ) {
    return Expanded(
      child: FadeInDown(
        delay: Duration(milliseconds: delay * 100),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppTheme.textGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}