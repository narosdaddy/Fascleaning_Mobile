// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      id: (json['id'] as num?)?.toInt(),
      username: json['username'] as String,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String?,
      email: json['email'] as String,
      role: json['role'] as String,
      actif: json['actif'] as bool? ?? true,
      telephone: json['telephone'] as String?,
      adresse: json['adresse'] as String?,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.parse(json['dateCreation'] as String),
      derniereConnexion: json['derniereConnexion'] == null
          ? null
          : DateTime.parse(json['derniereConnexion'] as String),
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'id': instance.id,
      'username': instance.username,
      'nom': instance.nom,
      'prenom': instance.prenom,
      'email': instance.email,
      'role': instance.role,
      'actif': instance.actif,
      'telephone': instance.telephone,
      'adresse': instance.adresse,
      'dateCreation': instance.dateCreation?.toIso8601String(),
      'derniereConnexion': instance.derniereConnexion?.toIso8601String(),
    };
