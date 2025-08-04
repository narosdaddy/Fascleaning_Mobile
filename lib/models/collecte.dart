import 'package:json_annotation/json_annotation.dart';
import 'point_collecte.dart';
import 'user.dart';

part 'collecte.g.dart';

@JsonSerializable()
class Collecte {
  final int? id;
  final PointCollecte pointCollecte;
  final User agent;
  final DateTime dateCollecte;
  final StatutCollecte statut;
  final double? quantiteCollectee;
  final String? observations;
  final String? commentaire;
  final int? niveauAvantCollecte;
  final int? niveauApresCollecte;
  final bool actif;

  Collecte({
    this.id,
    required this.pointCollecte,
    required this.agent,
    required this.dateCollecte,
    required this.statut,
    this.quantiteCollectee,
    this.observations,
    this.commentaire,
    this.niveauAvantCollecte,
    this.niveauApresCollecte,
    this.actif = true,
  });

  factory Collecte.fromJson(Map<String, dynamic> json) => _$CollecteFromJson(json);
  Map<String, dynamic> toJson() => _$CollecteToJson(this);

  Collecte copyWith({
    int? id,
    PointCollecte? pointCollecte,
    User? agent,
    DateTime? dateCollecte,
    StatutCollecte? statut,
    double? quantiteCollectee,
    String? observations,
    String? commentaire,
    int? niveauAvantCollecte,
    int? niveauApresCollecte,
    bool? actif,
  }) {
    return Collecte(
      id: id ?? this.id,
      pointCollecte: pointCollecte ?? this.pointCollecte,
      agent: agent ?? this.agent,
      dateCollecte: dateCollecte ?? this.dateCollecte,
      statut: statut ?? this.statut,
      quantiteCollectee: quantiteCollectee ?? this.quantiteCollectee,
      observations: observations ?? this.observations,
      commentaire: commentaire ?? this.commentaire,
      niveauAvantCollecte: niveauAvantCollecte ?? this.niveauAvantCollecte,
      niveauApresCollecte: niveauApresCollecte ?? this.niveauApresCollecte,
      actif: actif ?? this.actif,
    );
  }

  bool get isCompleted => statut == StatutCollecte.terminee;
  bool get isInProgress => statut == StatutCollecte.enCours;
  bool get isPlanned => statut == StatutCollecte.planifiee;
  bool get isCancelled => statut == StatutCollecte.annulee;

  @override
  String toString() {
    return 'Collecte(id: $id, pointCollecte: ${pointCollecte.nom}, agent: ${agent.nom}, statut: $statut)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Collecte && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum StatutCollecte {
  @JsonValue('PLANIFIEE')
  planifiee,
  @JsonValue('EN_COURS')
  enCours,
  @JsonValue('TERMINEE')
  terminee,
  @JsonValue('ANNULEE')
  annulee,
}

extension StatutCollecteExtension on StatutCollecte {
  String get displayName {
    switch (this) {
      case StatutCollecte.planifiee:
        return 'Planifiée';
      case StatutCollecte.enCours:
        return 'En cours';
      case StatutCollecte.terminee:
        return 'Terminée';
      case StatutCollecte.annulee:
        return 'Annulée';
    }
  }

  String get icon {
    switch (this) {
      case StatutCollecte.planifiee:
        return '📅';
      case StatutCollecte.enCours:
        return '🔄';
      case StatutCollecte.terminee:
        return '✅';
      case StatutCollecte.annulee:
        return '❌';
    }
  }

  int get color {
    switch (this) {
      case StatutCollecte.planifiee:
        return 0xFF2196F3; // Blue
      case StatutCollecte.enCours:
        return 0xFFFF9800; // Orange
      case StatutCollecte.terminee:
        return 0xFF4CAF50; // Green
      case StatutCollecte.annulee:
        return 0xFFF44336; // Red
    }
  }
} 