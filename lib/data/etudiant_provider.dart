import '../models/etudiant.dart';

class EtudiantProvider {
  static final List<Etudiant> _etudiants = [
    Etudiant(
      id: '1', nom: 'Ben Ali', prenom: 'Mohamed',
      dateNaiss: DateTime(2001, 3, 15),
      tel: '+21622345678', groupe: 'G1',
    ),
    Etudiant(
      id: '2', nom: 'Trabelsi', prenom: 'Fatma',
      dateNaiss: DateTime(2002, 7, 22),
      tel: '+21655987654', groupe: 'G2',
    ),
    Etudiant(
      id: '3', nom: 'Gharbi', prenom: 'Yassine',
      dateNaiss: DateTime(2000, 11, 5),
      tel: '+21698123456', groupe: 'G1',
    ),
    Etudiant(
      id: '4', nom: 'Mansouri', prenom: 'Sarra',
      dateNaiss: DateTime(2003, 1, 30),
      tel: '+21620654321', groupe: 'G3',
    ),
    Etudiant(
      id: '5', nom: 'Chaabane', prenom: 'Amine',
      dateNaiss: DateTime(2001, 9, 12),
      tel: '+21650112233', groupe: 'G2',
    ),
    Etudiant(
      id: '6', nom: 'Jebali', prenom: 'Rim',
      dateNaiss: DateTime(2002, 5, 18),
      tel: '+21629887766', groupe: 'G3',
    ),
    Etudiant(
      id: '7', nom: 'Khelifi', prenom: 'Bilel',
      dateNaiss: DateTime(2000, 8, 25),
      tel: '+21699445566', groupe: 'G1',
    ),
    Etudiant(
      id: '8', nom: 'Saidi', prenom: 'Nour',
      dateNaiss: DateTime(2003, 4, 7),
      tel: '+21623334455', groupe: 'G2',
    ),
  ];

  static List<Etudiant> getAll() => List.from(_etudiants);

  static void add(Etudiant e) => _etudiants.add(e);

  static void update(Etudiant e) {
    final i = _etudiants.indexWhere((x) => x.id == e.id);
    if (i != -1) _etudiants[i] = e;
  }

  static void delete(String id) =>
      _etudiants.removeWhere((e) => e.id == id);

  static List<String> getGroupes() {
    final gs = _etudiants.map((e) => e.groupe).toSet().toList()..sort();
    return ['Tous', ...gs];
  }

  static String nextId() =>
      ((_etudiants.length) + 1).toString();
}