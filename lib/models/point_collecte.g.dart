// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'point_collecte.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PointCollecte _$PointCollecteFromJson(Map<String, dynamic> json) =>
    PointCollecte(
      id: (json['id'] as num?)?.toInt(),
      nom: json['nom'] as String,
      adresse: json['adresse'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      description: json['description'] as String?,
      typeDechet: $enumDecode(_$TypeDechetEnumMap, json['typeDechet']),
      capaciteMax: (json['capaciteMax'] as num?)?.toInt(),
      niveauRemplissage: (json['niveauRemplissage'] as num?)?.toInt() ?? 0,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.parse(json['dateCreation'] as String),
      derniereCollecte: json['derniereCollecte'] == null
          ? null
          : DateTime.parse(json['derniereCollecte'] as String),
      actif: json['actif'] as bool? ?? true,
    );

Map<String, dynamic> _$PointCollecteToJson(PointCollecte instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nom': instance.nom,
      'adresse': instance.adresse,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'description': instance.description,
      'typeDechet': _$TypeDechetEnumMap[instance.typeDechet]!,
      'capaciteMax': instance.capaciteMax,
      'niveauRemplissage': instance.niveauRemplissage,
      'dateCreation': instance.dateCreation?.toIso8601String(),
      'derniereCollecte': instance.derniereCollecte?.toIso8601String(),
      'actif': instance.actif,
    };

const _$TypeDechetEnumMap = {
  TypeDechet.orduresMenageres: 'ORDURES_MENAGERES',
  TypeDechet.recyclage: 'RECYCLAGE',
  TypeDechet.verre: 'VERRE',
  TypeDechet.organique: 'ORGANIQUE',
  TypeDechet.dangereux: 'DANGEREUX',
};
