// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_definition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExercisePhase _$ExercisePhaseFromJson(Map<String, dynamic> json) =>
    _ExercisePhase(
      step: (json['step'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      feelCue: json['feelCue'] as String,
      avoidCue: json['avoidCue'] as String,
      alignmentCue: json['alignmentCue'] as String,
    );

Map<String, dynamic> _$ExercisePhaseToJson(_ExercisePhase instance) =>
    <String, dynamic>{
      'step': instance.step,
      'title': instance.title,
      'description': instance.description,
      'feelCue': instance.feelCue,
      'avoidCue': instance.avoidCue,
      'alignmentCue': instance.alignmentCue,
    };

_ExerciseDefinition _$ExerciseDefinitionFromJson(
  Map<String, dynamic> json,
) => _ExerciseDefinition(
  id: json['id'] as String,
  nameFr: json['nameFr'] as String,
  equipment: json['equipment'] as String,
  barWeightKg: (json['barWeightKg'] as num?)?.toDouble() ?? 20.0,
  primaryMuscles: (json['primaryMuscles'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  secondaryMuscles:
      (json['secondaryMuscles'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  alternatives:
      (json['alternatives'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  mediaUrl: json['mediaUrl'] as String?,
  gifAsset: json['gifAsset'] as String?,
  gifUrl: json['gifUrl'] as String?,
  searchAliases:
      (json['searchAliases'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  phases:
      (json['phases'] as List<dynamic>?)
          ?.map((e) => ExercisePhase.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ExercisePhase>[],
  feelCues:
      (json['feelCues'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  avoidCues:
      (json['avoidCues'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  alignmentCues:
      (json['alignmentCues'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$ExerciseDefinitionToJson(_ExerciseDefinition instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nameFr': instance.nameFr,
      'equipment': instance.equipment,
      'barWeightKg': instance.barWeightKg,
      'primaryMuscles': instance.primaryMuscles,
      'secondaryMuscles': instance.secondaryMuscles,
      'alternatives': instance.alternatives,
      'mediaUrl': instance.mediaUrl,
      'gifAsset': instance.gifAsset,
      'gifUrl': instance.gifUrl,
      'searchAliases': instance.searchAliases,
      'phases': instance.phases,
      'feelCues': instance.feelCues,
      'avoidCues': instance.avoidCues,
      'alignmentCues': instance.alignmentCues,
    };
