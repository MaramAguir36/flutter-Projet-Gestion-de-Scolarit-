class Etudiant {
  final String id;
  final String nom;
  final String prenom;
  final DateTime dateNaiss;
  final String tel;
  final String? photo; // chemin image locale
  final String groupe;

  Etudiant({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaiss,
    required this.tel,
    this.photo,
    required this.groupe,
  });

  String get nomComplet => '$prenom $nom';

  int get age {
    final today = DateTime.now();
    int a = today.year - dateNaiss.year;
    if (today.month < dateNaiss.month ||
        (today.month == dateNaiss.month &&
            today.day < dateNaiss.day)) {
      a--;
    }
    return a;
  }

  Etudiant copyWith({
    String? id,
    String? nom,
    String? prenom,
    DateTime? dateNaiss,
    String? tel,
    String? photo,
    String? groupe,
  }) {
    return Etudiant(
      id:        id        ?? this.id,
      nom:       nom       ?? this.nom,
      prenom:    prenom    ?? this.prenom,
      dateNaiss: dateNaiss ?? this.dateNaiss,
      tel:       tel       ?? this.tel,
      photo:     photo     ?? this.photo,
      groupe:    groupe    ?? this.groupe,
    );
  }
}