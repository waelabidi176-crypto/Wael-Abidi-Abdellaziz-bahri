class Contact {
  final int? id;
  final String nom;
  final String prenom;
  final String telephone;
  final String? email;

  /// Photo encodee en Base64 (optionnelle)
  final String? photo;

  Contact({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
    this.email,
    this.photo,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String,
      telephone: json['telephone'] as String,
      email: json['email'] as String?,
      photo: json['photo'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'prenom': prenom,
        'telephone': telephone,
        'email': email,
        'photo': photo,
      };

  String get fullName => '$prenom $nom';

  String get initials {
    final p = prenom.isNotEmpty ? prenom[0] : '';
    final n = nom.isNotEmpty ? nom[0] : '';
    return (p + n).toUpperCase();
  }
}
