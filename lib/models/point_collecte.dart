import 'package:json_annotation/json_annotation.dart';

part 'point_collecte.g.dart';

@JsonSerializable()
class PointCollecte {
  final int? id;
  final String nom;
  final String adresse;
  final double latitude;
  final double longitude;
  final String? description;
  final TypeDechet typeDechet;
  final int? capaciteMax;
  final int niveauRemplissage;
  final DateTime? dateCreation;
  final DateTime? derniereCollecte;
  final bool actif;

  PointCollecte({
    this.id,
    required this.nom,
    required this.adresse,
    required this.latitude,
    required this.longitude,
    this.description,
    required this.typeDechet,
    this.capaciteMax,
    this.niveauRemplissage = 0,
    this.dateCreation,
    this.derniereCollecte,
    this.actif = true,
  });

  factory PointCollecte.fromJson(Map<String, dynamic> json) => _$PointCollecteFromJson(json);
  Map<String, dynamic> toJson() => _$PointCollecteToJson(this);

  PointCollecte copyWith({
    int? id,
    String? nom,
    String? adresse,
    double? latitude,
    double? longitude,
    String? description,
    TypeDechet? typeDechet,
    int? capaciteMax,
    int? niveauRemplissage,
    DateTime? dateCreation,
    DateTime? derniereCollecte,
    bool? actif,
  }) {
    return PointCollecte(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      adresse: adresse ?? this.adresse,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
      typeDechet: typeDechet ?? this.typeDechet,
      capaciteMax: capaciteMax ?? this.capaciteMax,
      niveauRemplissage: niveauRemplissage ?? this.niveauRemplissage,
      dateCreation: dateCreation ?? this.dateCreation,
      derniereCollecte: derniereCollecte ?? this.derniereCollecte,
      actif: actif ?? this.actif,
    );
  }

  bool get isFull => niveauRemplissage >= 80;
  bool get needsCollection => niveauRemplissage >= 60;
  double get fillPercentage => capaciteMax != null ? (niveauRemplissage / capaciteMax!) * 100 : 0.0;

  @override
  String toString() {
    return 'PointCollecte(id: $id, nom: $nom, adresse: $adresse, typeDechet: $typeDechet, niveauRemplissage: $niveauRemplissage)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PointCollecte && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum TypeDechet {
  @JsonValue('ORDURES_MENAGERES')
  orduresMenageres,
  @JsonValue('RECYCLAGE')
  recyclage,
  @JsonValue('VERRE')
  verre,
  @JsonValue('ORGANIQUE')
  organique,
  @JsonValue('DANGEREUX')
  dangereux,
}

extension TypeDechetExtension on TypeDechet {
  String get displayName {
    switch (this) {
      case TypeDechet.orduresMenageres:
        return 'Ordures Ménagères';
      case TypeDechet.recyclage:
        return 'Recyclage';
      case TypeDechet.verre:
        return 'Verre';
      case TypeDechet.organique:
        return 'Organique';
      case TypeDechet.dangereux:
        return 'Dangereux';
    }
  }

  String get icon {
    switch (this) {
      case TypeDechet.orduresMenageres:
        return '🗑️';
      case TypeDechet.recyclage:
        return '♻️';
      case TypeDechet.verre:
        return '🍷';
      case TypeDechet.organique:
        return '🌱';
      case TypeDechet.dangereux:
        return '⚠️';
    }
  }
} 