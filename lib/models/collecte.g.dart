// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collecte.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Collecte _$CollecteFromJson(Map<String, dynamic> json) => Collecte(
      id: (json['id'] as num?)?.toInt(),
      pointCollecte:
          PointCollecte.fromJson(json['pointCollecte'] as Map<String, dynamic>),
      agent: User.fromJson(json['agent'] as Map<String, dynamic>),
      dateCollecte: DateTime.parse(json['dateCollecte'] as String),
      statut: $enumDecode(_$StatutCollecteEnumMap, json['statut']),
      quantiteCollectee: (json['quantiteCollectee'] as num?)?.toDouble(),
      observations: json['observations'] as String?,
      commentaire: json['commentaire'] as String?,
      niveauAvantCollecte: (json['niveauAvantCollecte'] as num?)?.toInt(),
      niveauApresCollecte: (json['niveauApresCollecte'] as num?)?.toInt(),
      actif: json['actif'] as bool? ?? true,
    );

Map<String, dynamic> _$CollecteToJson(Collecte instance) => <String, dynamic>{
      'id': instance.id,
      'pointCollecte': instance.pointCollecte,
      'agent': instance.agent,
      'dateCollecte': instance.dateCollecte.toIso8601String(),
      'statut': _$StatutCollecteEnumMap[instance.statut]!,
      'quantiteCollectee': instance.quantiteCollectee,
      'observations': instance.observations,
      'commentaire': instance.commentaire,
      'niveauAvantCollecte': instance.niveauAvantCollecte,
      'niveauApresCollecte': instance.niveauApresCollecte,
      'actif': instance.actif,
    };

const _$StatutCollecteEnumMap = {
  StatutCollecte.planifiee: 'PLANIFIEE',
  StatutCollecte.enCours: 'EN_COURS',
  StatutCollecte.terminee: 'TERMINEE',
  StatutCollecte.annulee: 'ANNULEE',
};
