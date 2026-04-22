import 'dart:io';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../data/etudiant_provider.dart';
import '../models/etudiant.dart';
import '../theme/app_theme.dart';

class AddEtudiantScreen extends StatefulWidget {
  final Etudiant? existing;
  const AddEtudiantScreen({super.key, this.existing});

  @override
  State<AddEtudiantScreen> createState() => _AddEtudiantScreenState();
}

class _AddEtudiantScreenState extends State<AddEtudiantScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomCtrl;
  late final TextEditingController _prenomCtrl;
  late final TextEditingController _telCtrl;
  String _groupe = 'G1';
  late DateTime _dateNaiss;
  String? _photoPath;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nomCtrl    = TextEditingController(text: e?.nom ?? '');
    _prenomCtrl = TextEditingController(text: e?.prenom ?? '');
    _telCtrl    = TextEditingController(text: e?.tel ?? '');
    _groupe     = e?.groupe ?? 'G1';
    _dateNaiss  = e?.dateNaiss ?? DateTime(2000, 1, 1);
    _photoPath  = e?.photo;
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _telCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.camera_alt,
                    color: AppTheme.secondary),
              ),
              title: Text('Caméra',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              onTap: () async {
                Navigator.pop(context);
                final img = await picker.pickImage(
                    source: ImageSource.camera, imageQuality: 80);
                if (img != null) {
                  setState(() => _photoPath = img.path);
                }
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.photo_library,
                    color: AppTheme.success),
              ),
              title: Text('Galerie',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              onTap: () async {
                Navigator.pop(context);
                final img = await picker.pickImage(
                    source: ImageSource.gallery, imageQuality: 80);
                if (img != null) {
                  setState(() => _photoPath = img.path);
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateNaiss,
      firstDate: DateTime(1970),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.secondary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateNaiss = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_isEdit) {
      EtudiantProvider.update(widget.existing!.copyWith(
        nom: _nomCtrl.text.trim(),
        prenom: _prenomCtrl.text.trim(),
        tel: _telCtrl.text.trim(),
        groupe: _groupe,
        dateNaiss: _dateNaiss,
        photo: _photoPath,
      ));
    } else {
      EtudiantProvider.add(Etudiant(
        id: EtudiantProvider.nextId(),
        nom: _nomCtrl.text.trim(),
        prenom: _prenomCtrl.text.trim(),
        tel: _telCtrl.text.trim(),
        groupe: _groupe,
        dateNaiss: _dateNaiss,
        photo: _photoPath,
      ));
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            _isEdit ? '✅ Étudiant modifié !' : '✅ Étudiant ajouté !'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifier Étudiant' : 'Nouvel Étudiant'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Photo picker
              FadeInDown(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                              color: AppTheme.secondary.withOpacity(0.3),
                              width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.secondary.withOpacity(0.20),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: _photoPath != null
                              ? Image.file(
                                  File(_photoPath!),
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.secondary,
                                        Color(0xFF0D47A1)
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      (_prenomCtrl.text.isNotEmpty &&
                                              _nomCtrl.text.isNotEmpty)
                                          ? '${_prenomCtrl.text[0]}${_nomCtrl.text[0]}'
                                              .toUpperCase()
                                          : '?',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 30,
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppTheme.secondary,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('Ajouter une photo',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppTheme.textGrey)),
              const SizedBox(height: 28),

              _label('Informations personnelles'),
              const SizedBox(height: 10),

              FadeInLeft(
                delay: const Duration(milliseconds: 100),
                child: TextFormField(
                  controller: _nomCtrl,
                  onChanged: (_) => setState(() {}),
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Champ requis' : null,
                  style: GoogleFonts.poppins(fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Nom',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              FadeInLeft(
                delay: const Duration(milliseconds: 180),
                child: TextFormField(
                  controller: _prenomCtrl,
                  onChanged: (_) => setState(() {}),
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Champ requis' : null,
                  style: GoogleFonts.poppins(fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Prénom',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              FadeInLeft(
                delay: const Duration(milliseconds: 260),
                child: TextFormField(
                  controller: _telCtrl,
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Champ requis' : null,
                  style: GoogleFonts.poppins(fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Téléphone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _label('Date de naissance'),
              const SizedBox(height: 10),

              FadeInLeft(
                delay: const Duration(milliseconds: 340),
                child: GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            color: AppTheme.secondary, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('dd / MM / yyyy')
                              .format(_dateNaiss),
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppTheme.textDark),
                        ),
                        const Spacer(),
                        const Icon(Icons.edit_calendar_outlined,
                            color: AppTheme.textGrey, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _label('Groupe'),
              const SizedBox(height: 10),

              FadeInUp(
                delay: const Duration(milliseconds: 400),
                child: Row(
                  children: ['G1', 'G2', 'G3', 'G4'].map((g) {
                    final sel = _groupe == g;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _groupe = g),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppTheme.secondary
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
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
                          child: Center(
                            child: Text(
                              g,
                              style: GoogleFonts.poppins(
                                color: sel
                                    ? Colors.white
                                    : AppTheme.textGrey,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 32),

              FadeInUp(
                delay: const Duration(milliseconds: 450),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _save,
                    icon: Icon(_isEdit
                        ? Icons.save_outlined
                        : Icons.person_add_alt_1),
                    label: Text(_isEdit
                        ? 'Enregistrer'
                        : 'Ajouter l\'étudiant'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppTheme.textGrey,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      );
}