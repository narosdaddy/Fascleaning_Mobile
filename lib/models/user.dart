import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  final int? id;
  final String username;
  final String nom;
  final String? prenom;
  final String email;
  final String role;
  final bool actif;
  final String? telephone;
  final String? adresse;
  final DateTime? dateCreation;
  final DateTime? derniereConnexion;

  User({
    this.id,
    required this.username,
    required this.nom,
    this.prenom,
    required this.email,
    required this.role,
    this.actif = true,
    this.telephone,
    this.adresse,
    this.dateCreation,
    this.derniereConnexion,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    int? id,
    String? username,
    String? nom,
    String? prenom,
    String? email,
    String? role,
    bool? actif,
    String? telephone,
    String? adresse,
    DateTime? dateCreation,
    DateTime? derniereConnexion,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      role: role ?? this.role,
      actif: actif ?? this.actif,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      dateCreation: dateCreation ?? this.dateCreation,
      derniereConnexion: derniereConnexion ?? this.derniereConnexion,
    );
  }

  bool get isAdmin => role == 'ADMIN';
  bool get isAgent => role == 'AGENT';
  bool get isClient => role == 'CLIENT';

  @override
  String toString() {
    return 'User(id: $id, username: $username, nom: $nom, email: $email, role: $role, actif: $actif)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
} 