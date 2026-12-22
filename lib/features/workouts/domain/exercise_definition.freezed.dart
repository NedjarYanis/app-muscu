// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exercise_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExercisePhase {

 int get step; String get title; String get description; String get feelCue; String get avoidCue; String get alignmentCue;
/// Create a copy of ExercisePhase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExercisePhaseCopyWith<ExercisePhase> get copyWith => _$ExercisePhaseCopyWithImpl<ExercisePhase>(this as ExercisePhase, _$identity);

  /// Serializes this ExercisePhase to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExercisePhase;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExercisePhase&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.feelCue, _this.feelCue) || other.feelCue == _this.feelCue)&&(identical(other.avoidCue, _this.avoidCue) || other.avoidCue == _this.avoidCue)&&(identical(other.alignmentCue, _this.alignmentCue) || other.alignmentCue == _this.alignmentCue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExercisePhase;
  return Object.hash(runtimeType,_this.step,_this.title,_this.description,_this.feelCue,_this.avoidCue,_this.alignmentCue);
}

@override
String toString() {
  final _this = this as ExercisePhase;
  return 'ExercisePhase(step: ${_this.step}, title: ${_this.title}, description: ${_this.description}, feelCue: ${_this.feelCue}, avoidCue: ${_this.avoidCue}, alignmentCue: ${_this.alignmentCue})';
}


}

/// @nodoc
abstract mixin class $ExercisePhaseCopyWith<$Res>  {
  factory $ExercisePhaseCopyWith(ExercisePhase value, $Res Function(ExercisePhase) _then) = _$ExercisePhaseCopyWithImpl;
@useResult
$Res call({
 int step, String title, String description, String feelCue, String avoidCue, String alignmentCue
});




}
/// @nodoc
class _$ExercisePhaseCopyWithImpl<$Res>
    implements $ExercisePhaseCopyWith<$Res> {
  _$ExercisePhaseCopyWithImpl(this._self, this._then);

  final ExercisePhase _self;
  final $Res Function(ExercisePhase) _then;

/// Create a copy of ExercisePhase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? title = null,Object? description = null,Object? feelCue = null,Object? avoidCue = null,Object? alignmentCue = null,}) {
  return _then(ExercisePhase(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,feelCue: null == feelCue ? _self.feelCue : feelCue // ignore: cast_nullable_to_non_nullable
as String,avoidCue: null == avoidCue ? _self.avoidCue : avoidCue // ignore: cast_nullable_to_non_nullable
as String,alignmentCue: null == alignmentCue ? _self.alignmentCue : alignmentCue // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ExercisePhase].
extension ExercisePhasePatterns on ExercisePhase {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExercisePhase value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExercisePhase() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExercisePhase value)  $default,){
final _that = this;
switch (_that) {
case _ExercisePhase():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExercisePhase value)?  $default,){
final _that = this;
switch (_that) {
case _ExercisePhase() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int step,  String title,  String description,  String feelCue,  String avoidCue,  String alignmentCue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExercisePhase() when $default != null:
return $default(_that.step,_that.title,_that.description,_that.feelCue,_that.avoidCue,_that.alignmentCue);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int step,  String title,  String description,  String feelCue,  String avoidCue,  String alignmentCue)  $default,) {final _that = this;
switch (_that) {
case _ExercisePhase():
return $default(_that.step,_that.title,_that.description,_that.feelCue,_that.avoidCue,_that.alignmentCue);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int step,  String title,  String description,  String feelCue,  String avoidCue,  String alignmentCue)?  $default,) {final _that = this;
switch (_that) {
case _ExercisePhase() when $default != null:
return $default(_that.step,_that.title,_that.description,_that.feelCue,_that.avoidCue,_that.alignmentCue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExercisePhase implements ExercisePhase {
  const _ExercisePhase({required this.step, required this.title, required this.description, required this.feelCue, required this.avoidCue, required this.alignmentCue});
  factory _ExercisePhase.fromJson(Map<String, dynamic> json) => _$ExercisePhaseFromJson(json);

@override final  int step;
@override final  String title;
@override final  String description;
@override final  String feelCue;
@override final  String avoidCue;
@override final  String alignmentCue;

/// Create a copy of ExercisePhase
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExercisePhaseCopyWith<_ExercisePhase> get copyWith => __$ExercisePhaseCopyWithImpl<_ExercisePhase>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExercisePhaseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExercisePhase&&(identical(other.step, step) || other.step == step)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.feelCue, feelCue) || other.feelCue == feelCue)&&(identical(other.avoidCue, avoidCue) || other.avoidCue == avoidCue)&&(identical(other.alignmentCue, alignmentCue) || other.alignmentCue == alignmentCue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,step,title,description,feelCue,avoidCue,alignmentCue);
}

@override
String toString() {
    return 'ExercisePhase(step: $step, title: $title, description: $description, feelCue: $feelCue, avoidCue: $avoidCue, alignmentCue: $alignmentCue)';
}


}

/// @nodoc
abstract mixin class _$ExercisePhaseCopyWith<$Res> implements $ExercisePhaseCopyWith<$Res> {
  factory _$ExercisePhaseCopyWith(_ExercisePhase value, $Res Function(_ExercisePhase) _then) = __$ExercisePhaseCopyWithImpl;
@override @useResult
$Res call({
 int step, String title, String description, String feelCue, String avoidCue, String alignmentCue
});




}
/// @nodoc
class __$ExercisePhaseCopyWithImpl<$Res>
    implements _$ExercisePhaseCopyWith<$Res> {
  __$ExercisePhaseCopyWithImpl(this._self, this._then);

  final _ExercisePhase _self;
  final $Res Function(_ExercisePhase) _then;

/// Create a copy of ExercisePhase
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? title = null,Object? description = null,Object? feelCue = null,Object? avoidCue = null,Object? alignmentCue = null,}) {
  return _then(_ExercisePhase(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,feelCue: null == feelCue ? _self.feelCue : feelCue // ignore: cast_nullable_to_non_nullable
as String,avoidCue: null == avoidCue ? _self.avoidCue : avoidCue // ignore: cast_nullable_to_non_nullable
as String,alignmentCue: null == alignmentCue ? _self.alignmentCue : alignmentCue // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ExerciseDefinition {

 String get id; String get nameFr; String get equipment; double get barWeightKg; List<String> get primaryMuscles; List<String> get secondaryMuscles; List<String> get alternatives; String? get mediaUrl; String? get gifAsset; String? get gifUrl; List<String> get searchAliases; List<ExercisePhase> get phases; List<String> get feelCues; List<String> get avoidCues; List<String> get alignmentCues;
/// Create a copy of ExerciseDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExerciseDefinitionCopyWith<ExerciseDefinition> get copyWith => _$ExerciseDefinitionCopyWithImpl<ExerciseDefinition>(this as ExerciseDefinition, _$identity);

  /// Serializes this ExerciseDefinition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExerciseDefinition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExerciseDefinition&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nameFr, _this.nameFr) || other.nameFr == _this.nameFr)&&(identical(other.equipment, _this.equipment) || other.equipment == _this.equipment)&&(identical(other.barWeightKg, _this.barWeightKg) || other.barWeightKg == _this.barWeightKg)&&const DeepCollectionEquality().equals(other.primaryMuscles, _this.primaryMuscles)&&const DeepCollectionEquality().equals(other.secondaryMuscles, _this.secondaryMuscles)&&const DeepCollectionEquality().equals(other.alternatives, _this.alternatives)&&(identical(other.mediaUrl, _this.mediaUrl) || other.mediaUrl == _this.mediaUrl)&&(identical(other.gifAsset, _this.gifAsset) || other.gifAsset == _this.gifAsset)&&(identical(other.gifUrl, _this.gifUrl) || other.gifUrl == _this.gifUrl)&&const DeepCollectionEquality().equals(other.searchAliases, _this.searchAliases)&&const DeepCollectionEquality().equals(other.phases, _this.phases)&&const DeepCollectionEquality().equals(other.feelCues, _this.feelCues)&&const DeepCollectionEquality().equals(other.avoidCues, _this.avoidCues)&&const DeepCollectionEquality().equals(other.alignmentCues, _this.alignmentCues));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExerciseDefinition;
  return Object.hash(runtimeType,_this.id,_this.nameFr,_this.equipment,_this.barWeightKg,const DeepCollectionEquality().hash(_this.primaryMuscles),const DeepCollectionEquality().hash(_this.secondaryMuscles),const DeepCollectionEquality().hash(_this.alternatives),_this.mediaUrl,_this.gifAsset,_this.gifUrl,const DeepCollectionEquality().hash(_this.searchAliases),const DeepCollectionEquality().hash(_this.phases),const DeepCollectionEquality().hash(_this.feelCues),const DeepCollectionEquality().hash(_this.avoidCues),const DeepCollectionEquality().hash(_this.alignmentCues));
}

@override
String toString() {
  final _this = this as ExerciseDefinition;
  return 'ExerciseDefinition(id: ${_this.id}, nameFr: ${_this.nameFr}, equipment: ${_this.equipment}, barWeightKg: ${_this.barWeightKg}, primaryMuscles: ${_this.primaryMuscles}, secondaryMuscles: ${_this.secondaryMuscles}, alternatives: ${_this.alternatives}, mediaUrl: ${_this.mediaUrl}, gifAsset: ${_this.gifAsset}, gifUrl: ${_this.gifUrl}, searchAliases: ${_this.searchAliases}, phases: ${_this.phases}, feelCues: ${_this.feelCues}, avoidCues: ${_this.avoidCues}, alignmentCues: ${_this.alignmentCues})';
}


}

/// @nodoc
abstract mixin class $ExerciseDefinitionCopyWith<$Res>  {
  factory $ExerciseDefinitionCopyWith(ExerciseDefinition value, $Res Function(ExerciseDefinition) _then) = _$ExerciseDefinitionCopyWithImpl;
@useResult
$Res call({
 String id, String nameFr, String equipment, double barWeightKg, List<String> primaryMuscles, List<String> secondaryMuscles, List<String> alternatives, String? mediaUrl, String? gifAsset, String? gifUrl, List<String> searchAliases, List<ExercisePhase> phases, List<String> feelCues, List<String> avoidCues, List<String> alignmentCues
});




}
/// @nodoc
class _$ExerciseDefinitionCopyWithImpl<$Res>
    implements $ExerciseDefinitionCopyWith<$Res> {
  _$ExerciseDefinitionCopyWithImpl(this._self, this._then);

  final ExerciseDefinition _self;
  final $Res Function(ExerciseDefinition) _then;

/// Create a copy of ExerciseDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameFr = null,Object? equipment = null,Object? barWeightKg = null,Object? primaryMuscles = null,Object? secondaryMuscles = null,Object? alternatives = null,Object? mediaUrl = freezed,Object? gifAsset = freezed,Object? gifUrl = freezed,Object? searchAliases = null,Object? phases = null,Object? feelCues = null,Object? avoidCues = null,Object? alignmentCues = null,}) {
  return _then(ExerciseDefinition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as String,barWeightKg: null == barWeightKg ? _self.barWeightKg : barWeightKg // ignore: cast_nullable_to_non_nullable
as double,primaryMuscles: null == primaryMuscles ? _self.primaryMuscles : primaryMuscles // ignore: cast_nullable_to_non_nullable
as List<String>,secondaryMuscles: null == secondaryMuscles ? _self.secondaryMuscles : secondaryMuscles // ignore: cast_nullable_to_non_nullable
as List<String>,alternatives: null == alternatives ? _self.alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<String>,mediaUrl: freezed == mediaUrl ? _self.mediaUrl : mediaUrl // ignore: cast_nullable_to_non_nullable
as String?,gifAsset: freezed == gifAsset ? _self.gifAsset : gifAsset // ignore: cast_nullable_to_non_nullable
as String?,gifUrl: freezed == gifUrl ? _self.gifUrl : gifUrl // ignore: cast_nullable_to_non_nullable
as String?,searchAliases: null == searchAliases ? _self.searchAliases : searchAliases // ignore: cast_nullable_to_non_nullable
as List<String>,phases: null == phases ? _self.phases : phases // ignore: cast_nullable_to_non_nullable
as List<ExercisePhase>,feelCues: null == feelCues ? _self.feelCues : feelCues // ignore: cast_nullable_to_non_nullable
as List<String>,avoidCues: null == avoidCues ? _self.avoidCues : avoidCues // ignore: cast_nullable_to_non_nullable
as List<String>,alignmentCues: null == alignmentCues ? _self.alignmentCues : alignmentCues // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExerciseDefinition].
extension ExerciseDefinitionPatterns on ExerciseDefinition {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExerciseDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExerciseDefinition() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExerciseDefinition value)  $default,){
final _that = this;
switch (_that) {
case _ExerciseDefinition():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExerciseDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _ExerciseDefinition() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nameFr,  String equipment,  double barWeightKg,  List<String> primaryMuscles,  List<String> secondaryMuscles,  List<String> alternatives,  String? mediaUrl,  String? gifAsset,  String? gifUrl,  List<String> searchAliases,  List<ExercisePhase> phases,  List<String> feelCues,  List<String> avoidCues,  List<String> alignmentCues)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExerciseDefinition() when $default != null:
return $default(_that.id,_that.nameFr,_that.equipment,_that.barWeightKg,_that.primaryMuscles,_that.secondaryMuscles,_that.alternatives,_that.mediaUrl,_that.gifAsset,_that.gifUrl,_that.searchAliases,_that.phases,_that.feelCues,_that.avoidCues,_that.alignmentCues);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nameFr,  String equipment,  double barWeightKg,  List<String> primaryMuscles,  List<String> secondaryMuscles,  List<String> alternatives,  String? mediaUrl,  String? gifAsset,  String? gifUrl,  List<String> searchAliases,  List<ExercisePhase> phases,  List<String> feelCues,  List<String> avoidCues,  List<String> alignmentCues)  $default,) {final _that = this;
switch (_that) {
case _ExerciseDefinition():
return $default(_that.id,_that.nameFr,_that.equipment,_that.barWeightKg,_that.primaryMuscles,_that.secondaryMuscles,_that.alternatives,_that.mediaUrl,_that.gifAsset,_that.gifUrl,_that.searchAliases,_that.phases,_that.feelCues,_that.avoidCues,_that.alignmentCues);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nameFr,  String equipment,  double barWeightKg,  List<String> primaryMuscles,  List<String> secondaryMuscles,  List<String> alternatives,  String? mediaUrl,  String? gifAsset,  String? gifUrl,  List<String> searchAliases,  List<ExercisePhase> phases,  List<String> feelCues,  List<String> avoidCues,  List<String> alignmentCues)?  $default,) {final _that = this;
switch (_that) {
case _ExerciseDefinition() when $default != null:
return $default(_that.id,_that.nameFr,_that.equipment,_that.barWeightKg,_that.primaryMuscles,_that.secondaryMuscles,_that.alternatives,_that.mediaUrl,_that.gifAsset,_that.gifUrl,_that.searchAliases,_that.phases,_that.feelCues,_that.avoidCues,_that.alignmentCues);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExerciseDefinition implements ExerciseDefinition {
  const _ExerciseDefinition({required this.id, required this.nameFr, required this.equipment, this.barWeightKg = 20.0, required  List<String> primaryMuscles,  List<String> secondaryMuscles = const <String>[],  List<String> alternatives = const <String>[], this.mediaUrl, this.gifAsset, this.gifUrl,  List<String> searchAliases = const <String>[],  List<ExercisePhase> phases = const <ExercisePhase>[],  List<String> feelCues = const <String>[],  List<String> avoidCues = const <String>[],  List<String> alignmentCues = const <String>[]}): _primaryMuscles = primaryMuscles,_secondaryMuscles = secondaryMuscles,_alternatives = alternatives,_searchAliases = searchAliases,_phases = phases,_feelCues = feelCues,_avoidCues = avoidCues,_alignmentCues = alignmentCues;
  factory _ExerciseDefinition.fromJson(Map<String, dynamic> json) => _$ExerciseDefinitionFromJson(json);

@override final  String id;
@override final  String nameFr;
@override final  String equipment;
@override@JsonKey() final  double barWeightKg;
 final  List<String> _primaryMuscles;
@override List<String> get primaryMuscles {
  if (_primaryMuscles is EqualUnmodifiableListView) return _primaryMuscles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_primaryMuscles);
}

 final  List<String> _secondaryMuscles;
@override@JsonKey() List<String> get secondaryMuscles {
  if (_secondaryMuscles is EqualUnmodifiableListView) return _secondaryMuscles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_secondaryMuscles);
}

 final  List<String> _alternatives;
@override@JsonKey() List<String> get alternatives {
  if (_alternatives is EqualUnmodifiableListView) return _alternatives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alternatives);
}

@override final  String? mediaUrl;
@override final  String? gifAsset;
@override final  String? gifUrl;
 final  List<String> _searchAliases;
@override@JsonKey() List<String> get searchAliases {
  if (_searchAliases is EqualUnmodifiableListView) return _searchAliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_searchAliases);
}

 final  List<ExercisePhase> _phases;
@override@JsonKey() List<ExercisePhase> get phases {
  if (_phases is EqualUnmodifiableListView) return _phases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phases);
}

 final  List<String> _feelCues;
@override@JsonKey() List<String> get feelCues {
  if (_feelCues is EqualUnmodifiableListView) return _feelCues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_feelCues);
}

 final  List<String> _avoidCues;
@override@JsonKey() List<String> get avoidCues {
  if (_avoidCues is EqualUnmodifiableListView) return _avoidCues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_avoidCues);
}

 final  List<String> _alignmentCues;
@override@JsonKey() List<String> get alignmentCues {
  if (_alignmentCues is EqualUnmodifiableListView) return _alignmentCues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alignmentCues);
}


/// Create a copy of ExerciseDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExerciseDefinitionCopyWith<_ExerciseDefinition> get copyWith => __$ExerciseDefinitionCopyWithImpl<_ExerciseDefinition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExerciseDefinitionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExerciseDefinition&&(identical(other.id, id) || other.id == id)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&(identical(other.barWeightKg, barWeightKg) || other.barWeightKg == barWeightKg)&&const DeepCollectionEquality().equals(other.primaryMuscles, _primaryMuscles)&&const DeepCollectionEquality().equals(other.secondaryMuscles, _secondaryMuscles)&&const DeepCollectionEquality().equals(other.alternatives, _alternatives)&&(identical(other.mediaUrl, mediaUrl) || other.mediaUrl == mediaUrl)&&(identical(other.gifAsset, gifAsset) || other.gifAsset == gifAsset)&&(identical(other.gifUrl, gifUrl) || other.gifUrl == gifUrl)&&const DeepCollectionEquality().equals(other.searchAliases, _searchAliases)&&const DeepCollectionEquality().equals(other.phases, _phases)&&const DeepCollectionEquality().equals(other.feelCues, _feelCues)&&const DeepCollectionEquality().equals(other.avoidCues, _avoidCues)&&const DeepCollectionEquality().equals(other.alignmentCues, _alignmentCues));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nameFr,equipment,barWeightKg,const DeepCollectionEquality().hash(_primaryMuscles),const DeepCollectionEquality().hash(_secondaryMuscles),const DeepCollectionEquality().hash(_alternatives),mediaUrl,gifAsset,gifUrl,const DeepCollectionEquality().hash(_searchAliases),const DeepCollectionEquality().hash(_phases),const DeepCollectionEquality().hash(_feelCues),const DeepCollectionEquality().hash(_avoidCues),const DeepCollectionEquality().hash(_alignmentCues));
}

@override
String toString() {
    return 'ExerciseDefinition(id: $id, nameFr: $nameFr, equipment: $equipment, barWeightKg: $barWeightKg, primaryMuscles: $primaryMuscles, secondaryMuscles: $secondaryMuscles, alternatives: $alternatives, mediaUrl: $mediaUrl, gifAsset: $gifAsset, gifUrl: $gifUrl, searchAliases: $searchAliases, phases: $phases, feelCues: $feelCues, avoidCues: $avoidCues, alignmentCues: $alignmentCues)';
}


}

/// @nodoc
abstract mixin class _$ExerciseDefinitionCopyWith<$Res> implements $ExerciseDefinitionCopyWith<$Res> {
  factory _$ExerciseDefinitionCopyWith(_ExerciseDefinition value, $Res Function(_ExerciseDefinition) _then) = __$ExerciseDefinitionCopyWithImpl;
@override @useResult
$Res call({
 String id, String nameFr, String equipment, double barWeightKg, List<String> primaryMuscles, List<String> secondaryMuscles, List<String> alternatives, String? mediaUrl, String? gifAsset, String? gifUrl, List<String> searchAliases, List<ExercisePhase> phases, List<String> feelCues, List<String> avoidCues, List<String> alignmentCues
});




}
/// @nodoc
class __$ExerciseDefinitionCopyWithImpl<$Res>
    implements _$ExerciseDefinitionCopyWith<$Res> {
  __$ExerciseDefinitionCopyWithImpl(this._self, this._then);

  final _ExerciseDefinition _self;
  final $Res Function(_ExerciseDefinition) _then;

/// Create a copy of ExerciseDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameFr = null,Object? equipment = null,Object? barWeightKg = null,Object? primaryMuscles = null,Object? secondaryMuscles = null,Object? alternatives = null,Object? mediaUrl = freezed,Object? gifAsset = freezed,Object? gifUrl = freezed,Object? searchAliases = null,Object? phases = null,Object? feelCues = null,Object? avoidCues = null,Object? alignmentCues = null,}) {
  return _then(_ExerciseDefinition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as String,barWeightKg: null == barWeightKg ? _self.barWeightKg : barWeightKg // ignore: cast_nullable_to_non_nullable
as double,primaryMuscles: null == primaryMuscles ? _self._primaryMuscles : primaryMuscles // ignore: cast_nullable_to_non_nullable
as List<String>,secondaryMuscles: null == secondaryMuscles ? _self._secondaryMuscles : secondaryMuscles // ignore: cast_nullable_to_non_nullable
as List<String>,alternatives: null == alternatives ? _self._alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<String>,mediaUrl: freezed == mediaUrl ? _self.mediaUrl : mediaUrl // ignore: cast_nullable_to_non_nullable
as String?,gifAsset: freezed == gifAsset ? _self.gifAsset : gifAsset // ignore: cast_nullable_to_non_nullable
as String?,gifUrl: freezed == gifUrl ? _self.gifUrl : gifUrl // ignore: cast_nullable_to_non_nullable
as String?,searchAliases: null == searchAliases ? _self._searchAliases : searchAliases // ignore: cast_nullable_to_non_nullable
as List<String>,phases: null == phases ? _self._phases : phases // ignore: cast_nullable_to_non_nullable
as List<ExercisePhase>,feelCues: null == feelCues ? _self._feelCues : feelCues // ignore: cast_nullable_to_non_nullable
as List<String>,avoidCues: null == avoidCues ? _self._avoidCues : avoidCues // ignore: cast_nullable_to_non_nullable
as List<String>,alignmentCues: null == alignmentCues ? _self._alignmentCues : alignmentCues // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
