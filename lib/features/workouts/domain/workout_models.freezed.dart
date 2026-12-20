// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgramExerciseTemplate {

 String get exerciseId; String get exerciseName; int get targetSets; int get targetReps; int get restSeconds; double get defaultWeightKg;
/// Create a copy of ProgramExerciseTemplate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgramExerciseTemplateCopyWith<ProgramExerciseTemplate> get copyWith => _$ProgramExerciseTemplateCopyWithImpl<ProgramExerciseTemplate>(this as ProgramExerciseTemplate, _$identity);

  /// Serializes this ProgramExerciseTemplate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProgramExerciseTemplate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgramExerciseTemplate&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&(identical(other.exerciseName, _this.exerciseName) || other.exerciseName == _this.exerciseName)&&(identical(other.targetSets, _this.targetSets) || other.targetSets == _this.targetSets)&&(identical(other.targetReps, _this.targetReps) || other.targetReps == _this.targetReps)&&(identical(other.restSeconds, _this.restSeconds) || other.restSeconds == _this.restSeconds)&&(identical(other.defaultWeightKg, _this.defaultWeightKg) || other.defaultWeightKg == _this.defaultWeightKg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProgramExerciseTemplate;
  return Object.hash(runtimeType,_this.exerciseId,_this.exerciseName,_this.targetSets,_this.targetReps,_this.restSeconds,_this.defaultWeightKg);
}

@override
String toString() {
  final _this = this as ProgramExerciseTemplate;
  return 'ProgramExerciseTemplate(exerciseId: ${_this.exerciseId}, exerciseName: ${_this.exerciseName}, targetSets: ${_this.targetSets}, targetReps: ${_this.targetReps}, restSeconds: ${_this.restSeconds}, defaultWeightKg: ${_this.defaultWeightKg})';
}


}

/// @nodoc
abstract mixin class $ProgramExerciseTemplateCopyWith<$Res>  {
  factory $ProgramExerciseTemplateCopyWith(ProgramExerciseTemplate value, $Res Function(ProgramExerciseTemplate) _then) = _$ProgramExerciseTemplateCopyWithImpl;
@useResult
$Res call({
 String exerciseId, String exerciseName, int targetSets, int targetReps, int restSeconds, double defaultWeightKg
});




}
/// @nodoc
class _$ProgramExerciseTemplateCopyWithImpl<$Res>
    implements $ProgramExerciseTemplateCopyWith<$Res> {
  _$ProgramExerciseTemplateCopyWithImpl(this._self, this._then);

  final ProgramExerciseTemplate _self;
  final $Res Function(ProgramExerciseTemplate) _then;

/// Create a copy of ProgramExerciseTemplate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exerciseId = null,Object? exerciseName = null,Object? targetSets = null,Object? targetReps = null,Object? restSeconds = null,Object? defaultWeightKg = null,}) {
  return _then(ProgramExerciseTemplate(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,exerciseName: null == exerciseName ? _self.exerciseName : exerciseName // ignore: cast_nullable_to_non_nullable
as String,targetSets: null == targetSets ? _self.targetSets : targetSets // ignore: cast_nullable_to_non_nullable
as int,targetReps: null == targetReps ? _self.targetReps : targetReps // ignore: cast_nullable_to_non_nullable
as int,restSeconds: null == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int,defaultWeightKg: null == defaultWeightKg ? _self.defaultWeightKg : defaultWeightKg // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ProgramExerciseTemplate].
extension ProgramExerciseTemplatePatterns on ProgramExerciseTemplate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgramExerciseTemplate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgramExerciseTemplate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgramExerciseTemplate value)  $default,){
final _that = this;
switch (_that) {
case _ProgramExerciseTemplate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgramExerciseTemplate value)?  $default,){
final _that = this;
switch (_that) {
case _ProgramExerciseTemplate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String exerciseId,  String exerciseName,  int targetSets,  int targetReps,  int restSeconds,  double defaultWeightKg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgramExerciseTemplate() when $default != null:
return $default(_that.exerciseId,_that.exerciseName,_that.targetSets,_that.targetReps,_that.restSeconds,_that.defaultWeightKg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String exerciseId,  String exerciseName,  int targetSets,  int targetReps,  int restSeconds,  double defaultWeightKg)  $default,) {final _that = this;
switch (_that) {
case _ProgramExerciseTemplate():
return $default(_that.exerciseId,_that.exerciseName,_that.targetSets,_that.targetReps,_that.restSeconds,_that.defaultWeightKg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String exerciseId,  String exerciseName,  int targetSets,  int targetReps,  int restSeconds,  double defaultWeightKg)?  $default,) {final _that = this;
switch (_that) {
case _ProgramExerciseTemplate() when $default != null:
return $default(_that.exerciseId,_that.exerciseName,_that.targetSets,_that.targetReps,_that.restSeconds,_that.defaultWeightKg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProgramExerciseTemplate implements ProgramExerciseTemplate {
  const _ProgramExerciseTemplate({required this.exerciseId, required this.exerciseName, this.targetSets = 3, this.targetReps = 10, this.restSeconds = 90, this.defaultWeightKg = 0.0});
  factory _ProgramExerciseTemplate.fromJson(Map<String, dynamic> json) => _$ProgramExerciseTemplateFromJson(json);

@override final  String exerciseId;
@override final  String exerciseName;
@override@JsonKey() final  int targetSets;
@override@JsonKey() final  int targetReps;
@override@JsonKey() final  int restSeconds;
@override@JsonKey() final  double defaultWeightKg;

/// Create a copy of ProgramExerciseTemplate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgramExerciseTemplateCopyWith<_ProgramExerciseTemplate> get copyWith => __$ProgramExerciseTemplateCopyWithImpl<_ProgramExerciseTemplate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProgramExerciseTemplateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgramExerciseTemplate&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.exerciseName, exerciseName) || other.exerciseName == exerciseName)&&(identical(other.targetSets, targetSets) || other.targetSets == targetSets)&&(identical(other.targetReps, targetReps) || other.targetReps == targetReps)&&(identical(other.restSeconds, restSeconds) || other.restSeconds == restSeconds)&&(identical(other.defaultWeightKg, defaultWeightKg) || other.defaultWeightKg == defaultWeightKg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,exerciseId,exerciseName,targetSets,targetReps,restSeconds,defaultWeightKg);
}

@override
String toString() {
    return 'ProgramExerciseTemplate(exerciseId: $exerciseId, exerciseName: $exerciseName, targetSets: $targetSets, targetReps: $targetReps, restSeconds: $restSeconds, defaultWeightKg: $defaultWeightKg)';
}


}

/// @nodoc
abstract mixin class _$ProgramExerciseTemplateCopyWith<$Res> implements $ProgramExerciseTemplateCopyWith<$Res> {
  factory _$ProgramExerciseTemplateCopyWith(_ProgramExerciseTemplate value, $Res Function(_ProgramExerciseTemplate) _then) = __$ProgramExerciseTemplateCopyWithImpl;
@override @useResult
$Res call({
 String exerciseId, String exerciseName, int targetSets, int targetReps, int restSeconds, double defaultWeightKg
});




}
/// @nodoc
class __$ProgramExerciseTemplateCopyWithImpl<$Res>
    implements _$ProgramExerciseTemplateCopyWith<$Res> {
  __$ProgramExerciseTemplateCopyWithImpl(this._self, this._then);

  final _ProgramExerciseTemplate _self;
  final $Res Function(_ProgramExerciseTemplate) _then;

/// Create a copy of ProgramExerciseTemplate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exerciseId = null,Object? exerciseName = null,Object? targetSets = null,Object? targetReps = null,Object? restSeconds = null,Object? defaultWeightKg = null,}) {
  return _then(_ProgramExerciseTemplate(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,exerciseName: null == exerciseName ? _self.exerciseName : exerciseName // ignore: cast_nullable_to_non_nullable
as String,targetSets: null == targetSets ? _self.targetSets : targetSets // ignore: cast_nullable_to_non_nullable
as int,targetReps: null == targetReps ? _self.targetReps : targetReps // ignore: cast_nullable_to_non_nullable
as int,restSeconds: null == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int,defaultWeightKg: null == defaultWeightKg ? _self.defaultWeightKg : defaultWeightKg // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$ProgramDay {

 String get id; String get name; String get focusLabel; int get estimatedMinutes; List<int> get scheduledWeekdays; List<ProgramExerciseTemplate> get exercises;
/// Create a copy of ProgramDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgramDayCopyWith<ProgramDay> get copyWith => _$ProgramDayCopyWithImpl<ProgramDay>(this as ProgramDay, _$identity);

  /// Serializes this ProgramDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProgramDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgramDay&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.focusLabel, _this.focusLabel) || other.focusLabel == _this.focusLabel)&&(identical(other.estimatedMinutes, _this.estimatedMinutes) || other.estimatedMinutes == _this.estimatedMinutes)&&const DeepCollectionEquality().equals(other.scheduledWeekdays, _this.scheduledWeekdays)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProgramDay;
  return Object.hash(runtimeType,_this.id,_this.name,_this.focusLabel,_this.estimatedMinutes,const DeepCollectionEquality().hash(_this.scheduledWeekdays),const DeepCollectionEquality().hash(_this.exercises));
}

@override
String toString() {
  final _this = this as ProgramDay;
  return 'ProgramDay(id: ${_this.id}, name: ${_this.name}, focusLabel: ${_this.focusLabel}, estimatedMinutes: ${_this.estimatedMinutes}, scheduledWeekdays: ${_this.scheduledWeekdays}, exercises: ${_this.exercises})';
}


}

/// @nodoc
abstract mixin class $ProgramDayCopyWith<$Res>  {
  factory $ProgramDayCopyWith(ProgramDay value, $Res Function(ProgramDay) _then) = _$ProgramDayCopyWithImpl;
@useResult
$Res call({
 String id, String name, String focusLabel, int estimatedMinutes, List<int> scheduledWeekdays, List<ProgramExerciseTemplate> exercises
});




}
/// @nodoc
class _$ProgramDayCopyWithImpl<$Res>
    implements $ProgramDayCopyWith<$Res> {
  _$ProgramDayCopyWithImpl(this._self, this._then);

  final ProgramDay _self;
  final $Res Function(ProgramDay) _then;

/// Create a copy of ProgramDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? focusLabel = null,Object? estimatedMinutes = null,Object? scheduledWeekdays = null,Object? exercises = null,}) {
  return _then(ProgramDay(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,focusLabel: null == focusLabel ? _self.focusLabel : focusLabel // ignore: cast_nullable_to_non_nullable
as String,estimatedMinutes: null == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int,scheduledWeekdays: null == scheduledWeekdays ? _self.scheduledWeekdays : scheduledWeekdays // ignore: cast_nullable_to_non_nullable
as List<int>,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<ProgramExerciseTemplate>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProgramDay].
extension ProgramDayPatterns on ProgramDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgramDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgramDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgramDay value)  $default,){
final _that = this;
switch (_that) {
case _ProgramDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgramDay value)?  $default,){
final _that = this;
switch (_that) {
case _ProgramDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String focusLabel,  int estimatedMinutes,  List<int> scheduledWeekdays,  List<ProgramExerciseTemplate> exercises)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgramDay() when $default != null:
return $default(_that.id,_that.name,_that.focusLabel,_that.estimatedMinutes,_that.scheduledWeekdays,_that.exercises);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String focusLabel,  int estimatedMinutes,  List<int> scheduledWeekdays,  List<ProgramExerciseTemplate> exercises)  $default,) {final _that = this;
switch (_that) {
case _ProgramDay():
return $default(_that.id,_that.name,_that.focusLabel,_that.estimatedMinutes,_that.scheduledWeekdays,_that.exercises);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String focusLabel,  int estimatedMinutes,  List<int> scheduledWeekdays,  List<ProgramExerciseTemplate> exercises)?  $default,) {final _that = this;
switch (_that) {
case _ProgramDay() when $default != null:
return $default(_that.id,_that.name,_that.focusLabel,_that.estimatedMinutes,_that.scheduledWeekdays,_that.exercises);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProgramDay implements ProgramDay {
  const _ProgramDay({required this.id, required this.name, required this.focusLabel, this.estimatedMinutes = 55,  List<int> scheduledWeekdays = const <int>[],  List<ProgramExerciseTemplate> exercises = const <ProgramExerciseTemplate>[]}): _scheduledWeekdays = scheduledWeekdays,_exercises = exercises;
  factory _ProgramDay.fromJson(Map<String, dynamic> json) => _$ProgramDayFromJson(json);

@override final  String id;
@override final  String name;
@override final  String focusLabel;
@override@JsonKey() final  int estimatedMinutes;
 final  List<int> _scheduledWeekdays;
@override@JsonKey() List<int> get scheduledWeekdays {
  if (_scheduledWeekdays is EqualUnmodifiableListView) return _scheduledWeekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scheduledWeekdays);
}

 final  List<ProgramExerciseTemplate> _exercises;
@override@JsonKey() List<ProgramExerciseTemplate> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}


/// Create a copy of ProgramDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgramDayCopyWith<_ProgramDay> get copyWith => __$ProgramDayCopyWithImpl<_ProgramDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProgramDayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgramDay&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.focusLabel, focusLabel) || other.focusLabel == focusLabel)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&const DeepCollectionEquality().equals(other.scheduledWeekdays, _scheduledWeekdays)&&const DeepCollectionEquality().equals(other.exercises, _exercises));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,focusLabel,estimatedMinutes,const DeepCollectionEquality().hash(_scheduledWeekdays),const DeepCollectionEquality().hash(_exercises));
}

@override
String toString() {
    return 'ProgramDay(id: $id, name: $name, focusLabel: $focusLabel, estimatedMinutes: $estimatedMinutes, scheduledWeekdays: $scheduledWeekdays, exercises: $exercises)';
}


}

/// @nodoc
abstract mixin class _$ProgramDayCopyWith<$Res> implements $ProgramDayCopyWith<$Res> {
  factory _$ProgramDayCopyWith(_ProgramDay value, $Res Function(_ProgramDay) _then) = __$ProgramDayCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String focusLabel, int estimatedMinutes, List<int> scheduledWeekdays, List<ProgramExerciseTemplate> exercises
});




}
/// @nodoc
class __$ProgramDayCopyWithImpl<$Res>
    implements _$ProgramDayCopyWith<$Res> {
  __$ProgramDayCopyWithImpl(this._self, this._then);

  final _ProgramDay _self;
  final $Res Function(_ProgramDay) _then;

/// Create a copy of ProgramDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? focusLabel = null,Object? estimatedMinutes = null,Object? scheduledWeekdays = null,Object? exercises = null,}) {
  return _then(_ProgramDay(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,focusLabel: null == focusLabel ? _self.focusLabel : focusLabel // ignore: cast_nullable_to_non_nullable
as String,estimatedMinutes: null == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int,scheduledWeekdays: null == scheduledWeekdays ? _self._scheduledWeekdays : scheduledWeekdays // ignore: cast_nullable_to_non_nullable
as List<int>,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<ProgramExerciseTemplate>,
  ));
}


}


/// @nodoc
mixin _$WorkoutProgram {

 String get id; String get name; String get description; bool get isActive; List<ProgramDay> get days; String get createdAt; String get updatedAt;
/// Create a copy of WorkoutProgram
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutProgramCopyWith<WorkoutProgram> get copyWith => _$WorkoutProgramCopyWithImpl<WorkoutProgram>(this as WorkoutProgram, _$identity);

  /// Serializes this WorkoutProgram to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutProgram;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutProgram&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&const DeepCollectionEquality().equals(other.days, _this.days)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutProgram;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.isActive,const DeepCollectionEquality().hash(_this.days),_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as WorkoutProgram;
  return 'WorkoutProgram(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, isActive: ${_this.isActive}, days: ${_this.days}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $WorkoutProgramCopyWith<$Res>  {
  factory $WorkoutProgramCopyWith(WorkoutProgram value, $Res Function(WorkoutProgram) _then) = _$WorkoutProgramCopyWithImpl;
@useResult
$Res call({
 String id, String name, String description, bool isActive, List<ProgramDay> days, String createdAt, String updatedAt
});




}
/// @nodoc
class _$WorkoutProgramCopyWithImpl<$Res>
    implements $WorkoutProgramCopyWith<$Res> {
  _$WorkoutProgramCopyWithImpl(this._self, this._then);

  final WorkoutProgram _self;
  final $Res Function(WorkoutProgram) _then;

/// Create a copy of WorkoutProgram
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? isActive = null,Object? days = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(WorkoutProgram(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<ProgramDay>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutProgram].
extension WorkoutProgramPatterns on WorkoutProgram {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutProgram value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutProgram() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutProgram value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutProgram():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutProgram value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutProgram() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String description,  bool isActive,  List<ProgramDay> days,  String createdAt,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutProgram() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.isActive,_that.days,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String description,  bool isActive,  List<ProgramDay> days,  String createdAt,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _WorkoutProgram():
return $default(_that.id,_that.name,_that.description,_that.isActive,_that.days,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String description,  bool isActive,  List<ProgramDay> days,  String createdAt,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutProgram() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.isActive,_that.days,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutProgram implements WorkoutProgram {
  const _WorkoutProgram({required this.id, required this.name, this.description = '', this.isActive = true,  List<ProgramDay> days = const <ProgramDay>[], required this.createdAt, required this.updatedAt}): _days = days;
  factory _WorkoutProgram.fromJson(Map<String, dynamic> json) => _$WorkoutProgramFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String description;
@override@JsonKey() final  bool isActive;
 final  List<ProgramDay> _days;
@override@JsonKey() List<ProgramDay> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

@override final  String createdAt;
@override final  String updatedAt;

/// Create a copy of WorkoutProgram
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutProgramCopyWith<_WorkoutProgram> get copyWith => __$WorkoutProgramCopyWithImpl<_WorkoutProgram>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutProgramToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutProgram&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.days, _days)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,isActive,const DeepCollectionEquality().hash(_days),createdAt,updatedAt);
}

@override
String toString() {
    return 'WorkoutProgram(id: $id, name: $name, description: $description, isActive: $isActive, days: $days, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$WorkoutProgramCopyWith<$Res> implements $WorkoutProgramCopyWith<$Res> {
  factory _$WorkoutProgramCopyWith(_WorkoutProgram value, $Res Function(_WorkoutProgram) _then) = __$WorkoutProgramCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String description, bool isActive, List<ProgramDay> days, String createdAt, String updatedAt
});




}
/// @nodoc
class __$WorkoutProgramCopyWithImpl<$Res>
    implements _$WorkoutProgramCopyWith<$Res> {
  __$WorkoutProgramCopyWithImpl(this._self, this._then);

  final _WorkoutProgram _self;
  final $Res Function(_WorkoutProgram) _then;

/// Create a copy of WorkoutProgram
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? isActive = null,Object? days = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_WorkoutProgram(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<ProgramDay>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$WorkoutSetLog {

 int get setNumber; double get weightKg; int get reps; bool get isWarmup; bool get isCompleted; String? get supersetGroup; double? get rpe; int? get rir; String? get notes;
/// Create a copy of WorkoutSetLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSetLogCopyWith<WorkoutSetLog> get copyWith => _$WorkoutSetLogCopyWithImpl<WorkoutSetLog>(this as WorkoutSetLog, _$identity);

  /// Serializes this WorkoutSetLog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutSetLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSetLog&&(identical(other.setNumber, _this.setNumber) || other.setNumber == _this.setNumber)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.isWarmup, _this.isWarmup) || other.isWarmup == _this.isWarmup)&&(identical(other.isCompleted, _this.isCompleted) || other.isCompleted == _this.isCompleted)&&(identical(other.supersetGroup, _this.supersetGroup) || other.supersetGroup == _this.supersetGroup)&&(identical(other.rpe, _this.rpe) || other.rpe == _this.rpe)&&(identical(other.rir, _this.rir) || other.rir == _this.rir)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutSetLog;
  return Object.hash(runtimeType,_this.setNumber,_this.weightKg,_this.reps,_this.isWarmup,_this.isCompleted,_this.supersetGroup,_this.rpe,_this.rir,_this.notes);
}

@override
String toString() {
  final _this = this as WorkoutSetLog;
  return 'WorkoutSetLog(setNumber: ${_this.setNumber}, weightKg: ${_this.weightKg}, reps: ${_this.reps}, isWarmup: ${_this.isWarmup}, isCompleted: ${_this.isCompleted}, supersetGroup: ${_this.supersetGroup}, rpe: ${_this.rpe}, rir: ${_this.rir}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $WorkoutSetLogCopyWith<$Res>  {
  factory $WorkoutSetLogCopyWith(WorkoutSetLog value, $Res Function(WorkoutSetLog) _then) = _$WorkoutSetLogCopyWithImpl;
@useResult
$Res call({
 int setNumber, double weightKg, int reps, bool isWarmup, bool isCompleted, String? supersetGroup, double? rpe, int? rir, String? notes
});




}
/// @nodoc
class _$WorkoutSetLogCopyWithImpl<$Res>
    implements $WorkoutSetLogCopyWith<$Res> {
  _$WorkoutSetLogCopyWithImpl(this._self, this._then);

  final WorkoutSetLog _self;
  final $Res Function(WorkoutSetLog) _then;

/// Create a copy of WorkoutSetLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? setNumber = null,Object? weightKg = null,Object? reps = null,Object? isWarmup = null,Object? isCompleted = null,Object? supersetGroup = freezed,Object? rpe = freezed,Object? rir = freezed,Object? notes = freezed,}) {
  return _then(WorkoutSetLog(
setNumber: null == setNumber ? _self.setNumber : setNumber // ignore: cast_nullable_to_non_nullable
as int,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,isWarmup: null == isWarmup ? _self.isWarmup : isWarmup // ignore: cast_nullable_to_non_nullable
as bool,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,supersetGroup: freezed == supersetGroup ? _self.supersetGroup : supersetGroup // ignore: cast_nullable_to_non_nullable
as String?,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as double?,rir: freezed == rir ? _self.rir : rir // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutSetLog].
extension WorkoutSetLogPatterns on WorkoutSetLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSetLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSetLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSetLog value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSetLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSetLog value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSetLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int setNumber,  double weightKg,  int reps,  bool isWarmup,  bool isCompleted,  String? supersetGroup,  double? rpe,  int? rir,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSetLog() when $default != null:
return $default(_that.setNumber,_that.weightKg,_that.reps,_that.isWarmup,_that.isCompleted,_that.supersetGroup,_that.rpe,_that.rir,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int setNumber,  double weightKg,  int reps,  bool isWarmup,  bool isCompleted,  String? supersetGroup,  double? rpe,  int? rir,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSetLog():
return $default(_that.setNumber,_that.weightKg,_that.reps,_that.isWarmup,_that.isCompleted,_that.supersetGroup,_that.rpe,_that.rir,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int setNumber,  double weightKg,  int reps,  bool isWarmup,  bool isCompleted,  String? supersetGroup,  double? rpe,  int? rir,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSetLog() when $default != null:
return $default(_that.setNumber,_that.weightKg,_that.reps,_that.isWarmup,_that.isCompleted,_that.supersetGroup,_that.rpe,_that.rir,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutSetLog implements WorkoutSetLog {
  const _WorkoutSetLog({required this.setNumber, required this.weightKg, required this.reps, this.isWarmup = false, this.isCompleted = false, this.supersetGroup, this.rpe, this.rir, this.notes});
  factory _WorkoutSetLog.fromJson(Map<String, dynamic> json) => _$WorkoutSetLogFromJson(json);

@override final  int setNumber;
@override final  double weightKg;
@override final  int reps;
@override@JsonKey() final  bool isWarmup;
@override@JsonKey() final  bool isCompleted;
@override final  String? supersetGroup;
@override final  double? rpe;
@override final  int? rir;
@override final  String? notes;

/// Create a copy of WorkoutSetLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSetLogCopyWith<_WorkoutSetLog> get copyWith => __$WorkoutSetLogCopyWithImpl<_WorkoutSetLog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutSetLogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSetLog&&(identical(other.setNumber, setNumber) || other.setNumber == setNumber)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.isWarmup, isWarmup) || other.isWarmup == isWarmup)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.supersetGroup, supersetGroup) || other.supersetGroup == supersetGroup)&&(identical(other.rpe, rpe) || other.rpe == rpe)&&(identical(other.rir, rir) || other.rir == rir)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,setNumber,weightKg,reps,isWarmup,isCompleted,supersetGroup,rpe,rir,notes);
}

@override
String toString() {
    return 'WorkoutSetLog(setNumber: $setNumber, weightKg: $weightKg, reps: $reps, isWarmup: $isWarmup, isCompleted: $isCompleted, supersetGroup: $supersetGroup, rpe: $rpe, rir: $rir, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSetLogCopyWith<$Res> implements $WorkoutSetLogCopyWith<$Res> {
  factory _$WorkoutSetLogCopyWith(_WorkoutSetLog value, $Res Function(_WorkoutSetLog) _then) = __$WorkoutSetLogCopyWithImpl;
@override @useResult
$Res call({
 int setNumber, double weightKg, int reps, bool isWarmup, bool isCompleted, String? supersetGroup, double? rpe, int? rir, String? notes
});




}
/// @nodoc
class __$WorkoutSetLogCopyWithImpl<$Res>
    implements _$WorkoutSetLogCopyWith<$Res> {
  __$WorkoutSetLogCopyWithImpl(this._self, this._then);

  final _WorkoutSetLog _self;
  final $Res Function(_WorkoutSetLog) _then;

/// Create a copy of WorkoutSetLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? setNumber = null,Object? weightKg = null,Object? reps = null,Object? isWarmup = null,Object? isCompleted = null,Object? supersetGroup = freezed,Object? rpe = freezed,Object? rir = freezed,Object? notes = freezed,}) {
  return _then(_WorkoutSetLog(
setNumber: null == setNumber ? _self.setNumber : setNumber // ignore: cast_nullable_to_non_nullable
as int,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,isWarmup: null == isWarmup ? _self.isWarmup : isWarmup // ignore: cast_nullable_to_non_nullable
as bool,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,supersetGroup: freezed == supersetGroup ? _self.supersetGroup : supersetGroup // ignore: cast_nullable_to_non_nullable
as String?,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as double?,rir: freezed == rir ? _self.rir : rir // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WorkoutExerciseLog {

 String get exerciseId; String get exerciseName; int get targetSets; int get targetReps; int get restSeconds; double? get previousWeightKg; int? get previousReps; String? get notes; List<WorkoutSetLog> get sets;
/// Create a copy of WorkoutExerciseLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutExerciseLogCopyWith<WorkoutExerciseLog> get copyWith => _$WorkoutExerciseLogCopyWithImpl<WorkoutExerciseLog>(this as WorkoutExerciseLog, _$identity);

  /// Serializes this WorkoutExerciseLog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutExerciseLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutExerciseLog&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&(identical(other.exerciseName, _this.exerciseName) || other.exerciseName == _this.exerciseName)&&(identical(other.targetSets, _this.targetSets) || other.targetSets == _this.targetSets)&&(identical(other.targetReps, _this.targetReps) || other.targetReps == _this.targetReps)&&(identical(other.restSeconds, _this.restSeconds) || other.restSeconds == _this.restSeconds)&&(identical(other.previousWeightKg, _this.previousWeightKg) || other.previousWeightKg == _this.previousWeightKg)&&(identical(other.previousReps, _this.previousReps) || other.previousReps == _this.previousReps)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.sets, _this.sets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutExerciseLog;
  return Object.hash(runtimeType,_this.exerciseId,_this.exerciseName,_this.targetSets,_this.targetReps,_this.restSeconds,_this.previousWeightKg,_this.previousReps,_this.notes,const DeepCollectionEquality().hash(_this.sets));
}

@override
String toString() {
  final _this = this as WorkoutExerciseLog;
  return 'WorkoutExerciseLog(exerciseId: ${_this.exerciseId}, exerciseName: ${_this.exerciseName}, targetSets: ${_this.targetSets}, targetReps: ${_this.targetReps}, restSeconds: ${_this.restSeconds}, previousWeightKg: ${_this.previousWeightKg}, previousReps: ${_this.previousReps}, notes: ${_this.notes}, sets: ${_this.sets})';
}


}

/// @nodoc
abstract mixin class $WorkoutExerciseLogCopyWith<$Res>  {
  factory $WorkoutExerciseLogCopyWith(WorkoutExerciseLog value, $Res Function(WorkoutExerciseLog) _then) = _$WorkoutExerciseLogCopyWithImpl;
@useResult
$Res call({
 String exerciseId, String exerciseName, int targetSets, int targetReps, int restSeconds, double? previousWeightKg, int? previousReps, String? notes, List<WorkoutSetLog> sets
});




}
/// @nodoc
class _$WorkoutExerciseLogCopyWithImpl<$Res>
    implements $WorkoutExerciseLogCopyWith<$Res> {
  _$WorkoutExerciseLogCopyWithImpl(this._self, this._then);

  final WorkoutExerciseLog _self;
  final $Res Function(WorkoutExerciseLog) _then;

/// Create a copy of WorkoutExerciseLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exerciseId = null,Object? exerciseName = null,Object? targetSets = null,Object? targetReps = null,Object? restSeconds = null,Object? previousWeightKg = freezed,Object? previousReps = freezed,Object? notes = freezed,Object? sets = null,}) {
  return _then(WorkoutExerciseLog(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,exerciseName: null == exerciseName ? _self.exerciseName : exerciseName // ignore: cast_nullable_to_non_nullable
as String,targetSets: null == targetSets ? _self.targetSets : targetSets // ignore: cast_nullable_to_non_nullable
as int,targetReps: null == targetReps ? _self.targetReps : targetReps // ignore: cast_nullable_to_non_nullable
as int,restSeconds: null == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int,previousWeightKg: freezed == previousWeightKg ? _self.previousWeightKg : previousWeightKg // ignore: cast_nullable_to_non_nullable
as double?,previousReps: freezed == previousReps ? _self.previousReps : previousReps // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as List<WorkoutSetLog>,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutExerciseLog].
extension WorkoutExerciseLogPatterns on WorkoutExerciseLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutExerciseLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutExerciseLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutExerciseLog value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutExerciseLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutExerciseLog value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutExerciseLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String exerciseId,  String exerciseName,  int targetSets,  int targetReps,  int restSeconds,  double? previousWeightKg,  int? previousReps,  String? notes,  List<WorkoutSetLog> sets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutExerciseLog() when $default != null:
return $default(_that.exerciseId,_that.exerciseName,_that.targetSets,_that.targetReps,_that.restSeconds,_that.previousWeightKg,_that.previousReps,_that.notes,_that.sets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String exerciseId,  String exerciseName,  int targetSets,  int targetReps,  int restSeconds,  double? previousWeightKg,  int? previousReps,  String? notes,  List<WorkoutSetLog> sets)  $default,) {final _that = this;
switch (_that) {
case _WorkoutExerciseLog():
return $default(_that.exerciseId,_that.exerciseName,_that.targetSets,_that.targetReps,_that.restSeconds,_that.previousWeightKg,_that.previousReps,_that.notes,_that.sets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String exerciseId,  String exerciseName,  int targetSets,  int targetReps,  int restSeconds,  double? previousWeightKg,  int? previousReps,  String? notes,  List<WorkoutSetLog> sets)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutExerciseLog() when $default != null:
return $default(_that.exerciseId,_that.exerciseName,_that.targetSets,_that.targetReps,_that.restSeconds,_that.previousWeightKg,_that.previousReps,_that.notes,_that.sets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutExerciseLog implements WorkoutExerciseLog {
  const _WorkoutExerciseLog({required this.exerciseId, required this.exerciseName, this.targetSets = 3, this.targetReps = 10, this.restSeconds = 90, this.previousWeightKg, this.previousReps, this.notes,  List<WorkoutSetLog> sets = const <WorkoutSetLog>[]}): _sets = sets;
  factory _WorkoutExerciseLog.fromJson(Map<String, dynamic> json) => _$WorkoutExerciseLogFromJson(json);

@override final  String exerciseId;
@override final  String exerciseName;
@override@JsonKey() final  int targetSets;
@override@JsonKey() final  int targetReps;
@override@JsonKey() final  int restSeconds;
@override final  double? previousWeightKg;
@override final  int? previousReps;
@override final  String? notes;
 final  List<WorkoutSetLog> _sets;
@override@JsonKey() List<WorkoutSetLog> get sets {
  if (_sets is EqualUnmodifiableListView) return _sets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sets);
}


/// Create a copy of WorkoutExerciseLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutExerciseLogCopyWith<_WorkoutExerciseLog> get copyWith => __$WorkoutExerciseLogCopyWithImpl<_WorkoutExerciseLog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutExerciseLogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutExerciseLog&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.exerciseName, exerciseName) || other.exerciseName == exerciseName)&&(identical(other.targetSets, targetSets) || other.targetSets == targetSets)&&(identical(other.targetReps, targetReps) || other.targetReps == targetReps)&&(identical(other.restSeconds, restSeconds) || other.restSeconds == restSeconds)&&(identical(other.previousWeightKg, previousWeightKg) || other.previousWeightKg == previousWeightKg)&&(identical(other.previousReps, previousReps) || other.previousReps == previousReps)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.sets, _sets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,exerciseId,exerciseName,targetSets,targetReps,restSeconds,previousWeightKg,previousReps,notes,const DeepCollectionEquality().hash(_sets));
}

@override
String toString() {
    return 'WorkoutExerciseLog(exerciseId: $exerciseId, exerciseName: $exerciseName, targetSets: $targetSets, targetReps: $targetReps, restSeconds: $restSeconds, previousWeightKg: $previousWeightKg, previousReps: $previousReps, notes: $notes, sets: $sets)';
}


}

/// @nodoc
abstract mixin class _$WorkoutExerciseLogCopyWith<$Res> implements $WorkoutExerciseLogCopyWith<$Res> {
  factory _$WorkoutExerciseLogCopyWith(_WorkoutExerciseLog value, $Res Function(_WorkoutExerciseLog) _then) = __$WorkoutExerciseLogCopyWithImpl;
@override @useResult
$Res call({
 String exerciseId, String exerciseName, int targetSets, int targetReps, int restSeconds, double? previousWeightKg, int? previousReps, String? notes, List<WorkoutSetLog> sets
});




}
/// @nodoc
class __$WorkoutExerciseLogCopyWithImpl<$Res>
    implements _$WorkoutExerciseLogCopyWith<$Res> {
  __$WorkoutExerciseLogCopyWithImpl(this._self, this._then);

  final _WorkoutExerciseLog _self;
  final $Res Function(_WorkoutExerciseLog) _then;

/// Create a copy of WorkoutExerciseLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exerciseId = null,Object? exerciseName = null,Object? targetSets = null,Object? targetReps = null,Object? restSeconds = null,Object? previousWeightKg = freezed,Object? previousReps = freezed,Object? notes = freezed,Object? sets = null,}) {
  return _then(_WorkoutExerciseLog(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,exerciseName: null == exerciseName ? _self.exerciseName : exerciseName // ignore: cast_nullable_to_non_nullable
as String,targetSets: null == targetSets ? _self.targetSets : targetSets // ignore: cast_nullable_to_non_nullable
as int,targetReps: null == targetReps ? _self.targetReps : targetReps // ignore: cast_nullable_to_non_nullable
as int,restSeconds: null == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int,previousWeightKg: freezed == previousWeightKg ? _self.previousWeightKg : previousWeightKg // ignore: cast_nullable_to_non_nullable
as double?,previousReps: freezed == previousReps ? _self.previousReps : previousReps // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,sets: null == sets ? _self._sets : sets // ignore: cast_nullable_to_non_nullable
as List<WorkoutSetLog>,
  ));
}


}


/// @nodoc
mixin _$WorkoutSession {

 String get id; String get uid; String? get programId; String get programDayName; String get startedAt; String? get completedAt; int get durationSeconds; double get totalVolumeKg; String? get notes; List<WorkoutExerciseLog> get exercises; bool get isDraft; int get currentExerciseIndex;
/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSessionCopyWith<WorkoutSession> get copyWith => _$WorkoutSessionCopyWithImpl<WorkoutSession>(this as WorkoutSession, _$identity);

  /// Serializes this WorkoutSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSession&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.programId, _this.programId) || other.programId == _this.programId)&&(identical(other.programDayName, _this.programDayName) || other.programDayName == _this.programDayName)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.totalVolumeKg, _this.totalVolumeKg) || other.totalVolumeKg == _this.totalVolumeKg)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises)&&(identical(other.isDraft, _this.isDraft) || other.isDraft == _this.isDraft)&&(identical(other.currentExerciseIndex, _this.currentExerciseIndex) || other.currentExerciseIndex == _this.currentExerciseIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutSession;
  return Object.hash(runtimeType,_this.id,_this.uid,_this.programId,_this.programDayName,_this.startedAt,_this.completedAt,_this.durationSeconds,_this.totalVolumeKg,_this.notes,const DeepCollectionEquality().hash(_this.exercises),_this.isDraft,_this.currentExerciseIndex);
}

@override
String toString() {
  final _this = this as WorkoutSession;
  return 'WorkoutSession(id: ${_this.id}, uid: ${_this.uid}, programId: ${_this.programId}, programDayName: ${_this.programDayName}, startedAt: ${_this.startedAt}, completedAt: ${_this.completedAt}, durationSeconds: ${_this.durationSeconds}, totalVolumeKg: ${_this.totalVolumeKg}, notes: ${_this.notes}, exercises: ${_this.exercises}, isDraft: ${_this.isDraft}, currentExerciseIndex: ${_this.currentExerciseIndex})';
}


}

/// @nodoc
abstract mixin class $WorkoutSessionCopyWith<$Res>  {
  factory $WorkoutSessionCopyWith(WorkoutSession value, $Res Function(WorkoutSession) _then) = _$WorkoutSessionCopyWithImpl;
@useResult
$Res call({
 String id, String uid, String? programId, String programDayName, String startedAt, String? completedAt, int durationSeconds, double totalVolumeKg, String? notes, List<WorkoutExerciseLog> exercises, bool isDraft, int currentExerciseIndex
});




}
/// @nodoc
class _$WorkoutSessionCopyWithImpl<$Res>
    implements $WorkoutSessionCopyWith<$Res> {
  _$WorkoutSessionCopyWithImpl(this._self, this._then);

  final WorkoutSession _self;
  final $Res Function(WorkoutSession) _then;

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? uid = null,Object? programId = freezed,Object? programDayName = null,Object? startedAt = null,Object? completedAt = freezed,Object? durationSeconds = null,Object? totalVolumeKg = null,Object? notes = freezed,Object? exercises = null,Object? isDraft = null,Object? currentExerciseIndex = null,}) {
  return _then(WorkoutSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,programId: freezed == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as String?,programDayName: null == programDayName ? _self.programDayName : programDayName // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as String,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,totalVolumeKg: null == totalVolumeKg ? _self.totalVolumeKg : totalVolumeKg // ignore: cast_nullable_to_non_nullable
as double,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExerciseLog>,isDraft: null == isDraft ? _self.isDraft : isDraft // ignore: cast_nullable_to_non_nullable
as bool,currentExerciseIndex: null == currentExerciseIndex ? _self.currentExerciseIndex : currentExerciseIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutSession].
extension WorkoutSessionPatterns on WorkoutSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSession value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSession value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String uid,  String? programId,  String programDayName,  String startedAt,  String? completedAt,  int durationSeconds,  double totalVolumeKg,  String? notes,  List<WorkoutExerciseLog> exercises,  bool isDraft,  int currentExerciseIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
return $default(_that.id,_that.uid,_that.programId,_that.programDayName,_that.startedAt,_that.completedAt,_that.durationSeconds,_that.totalVolumeKg,_that.notes,_that.exercises,_that.isDraft,_that.currentExerciseIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String uid,  String? programId,  String programDayName,  String startedAt,  String? completedAt,  int durationSeconds,  double totalVolumeKg,  String? notes,  List<WorkoutExerciseLog> exercises,  bool isDraft,  int currentExerciseIndex)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSession():
return $default(_that.id,_that.uid,_that.programId,_that.programDayName,_that.startedAt,_that.completedAt,_that.durationSeconds,_that.totalVolumeKg,_that.notes,_that.exercises,_that.isDraft,_that.currentExerciseIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String uid,  String? programId,  String programDayName,  String startedAt,  String? completedAt,  int durationSeconds,  double totalVolumeKg,  String? notes,  List<WorkoutExerciseLog> exercises,  bool isDraft,  int currentExerciseIndex)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
return $default(_that.id,_that.uid,_that.programId,_that.programDayName,_that.startedAt,_that.completedAt,_that.durationSeconds,_that.totalVolumeKg,_that.notes,_that.exercises,_that.isDraft,_that.currentExerciseIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutSession implements WorkoutSession {
  const _WorkoutSession({required this.id, required this.uid, this.programId, required this.programDayName, required this.startedAt, this.completedAt, this.durationSeconds = 0, this.totalVolumeKg = 0.0, this.notes,  List<WorkoutExerciseLog> exercises = const <WorkoutExerciseLog>[], this.isDraft = true, this.currentExerciseIndex = 0}): _exercises = exercises;
  factory _WorkoutSession.fromJson(Map<String, dynamic> json) => _$WorkoutSessionFromJson(json);

@override final  String id;
@override final  String uid;
@override final  String? programId;
@override final  String programDayName;
@override final  String startedAt;
@override final  String? completedAt;
@override@JsonKey() final  int durationSeconds;
@override@JsonKey() final  double totalVolumeKg;
@override final  String? notes;
 final  List<WorkoutExerciseLog> _exercises;
@override@JsonKey() List<WorkoutExerciseLog> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}

@override@JsonKey() final  bool isDraft;
@override@JsonKey() final  int currentExerciseIndex;

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSessionCopyWith<_WorkoutSession> get copyWith => __$WorkoutSessionCopyWithImpl<_WorkoutSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutSessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSession&&(identical(other.id, id) || other.id == id)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.programDayName, programDayName) || other.programDayName == programDayName)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.totalVolumeKg, totalVolumeKg) || other.totalVolumeKg == totalVolumeKg)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.exercises, _exercises)&&(identical(other.isDraft, isDraft) || other.isDraft == isDraft)&&(identical(other.currentExerciseIndex, currentExerciseIndex) || other.currentExerciseIndex == currentExerciseIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,uid,programId,programDayName,startedAt,completedAt,durationSeconds,totalVolumeKg,notes,const DeepCollectionEquality().hash(_exercises),isDraft,currentExerciseIndex);
}

@override
String toString() {
    return 'WorkoutSession(id: $id, uid: $uid, programId: $programId, programDayName: $programDayName, startedAt: $startedAt, completedAt: $completedAt, durationSeconds: $durationSeconds, totalVolumeKg: $totalVolumeKg, notes: $notes, exercises: $exercises, isDraft: $isDraft, currentExerciseIndex: $currentExerciseIndex)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSessionCopyWith<$Res> implements $WorkoutSessionCopyWith<$Res> {
  factory _$WorkoutSessionCopyWith(_WorkoutSession value, $Res Function(_WorkoutSession) _then) = __$WorkoutSessionCopyWithImpl;
@override @useResult
$Res call({
 String id, String uid, String? programId, String programDayName, String startedAt, String? completedAt, int durationSeconds, double totalVolumeKg, String? notes, List<WorkoutExerciseLog> exercises, bool isDraft, int currentExerciseIndex
});




}
/// @nodoc
class __$WorkoutSessionCopyWithImpl<$Res>
    implements _$WorkoutSessionCopyWith<$Res> {
  __$WorkoutSessionCopyWithImpl(this._self, this._then);

  final _WorkoutSession _self;
  final $Res Function(_WorkoutSession) _then;

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? uid = null,Object? programId = freezed,Object? programDayName = null,Object? startedAt = null,Object? completedAt = freezed,Object? durationSeconds = null,Object? totalVolumeKg = null,Object? notes = freezed,Object? exercises = null,Object? isDraft = null,Object? currentExerciseIndex = null,}) {
  return _then(_WorkoutSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,programId: freezed == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as String?,programDayName: null == programDayName ? _self.programDayName : programDayName // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as String,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,totalVolumeKg: null == totalVolumeKg ? _self.totalVolumeKg : totalVolumeKg // ignore: cast_nullable_to_non_nullable
as double,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExerciseLog>,isDraft: null == isDraft ? _self.isDraft : isDraft // ignore: cast_nullable_to_non_nullable
as bool,currentExerciseIndex: null == currentExerciseIndex ? _self.currentExerciseIndex : currentExerciseIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$WorkoutStatsSummary {

 int get totalWorkouts; double get totalVolumeKg; double get weeklyVolumeKg; int get currentStreakDays; String? get lastWorkoutAt; int get totalPrs;
/// Create a copy of WorkoutStatsSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutStatsSummaryCopyWith<WorkoutStatsSummary> get copyWith => _$WorkoutStatsSummaryCopyWithImpl<WorkoutStatsSummary>(this as WorkoutStatsSummary, _$identity);

  /// Serializes this WorkoutStatsSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutStatsSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutStatsSummary&&(identical(other.totalWorkouts, _this.totalWorkouts) || other.totalWorkouts == _this.totalWorkouts)&&(identical(other.totalVolumeKg, _this.totalVolumeKg) || other.totalVolumeKg == _this.totalVolumeKg)&&(identical(other.weeklyVolumeKg, _this.weeklyVolumeKg) || other.weeklyVolumeKg == _this.weeklyVolumeKg)&&(identical(other.currentStreakDays, _this.currentStreakDays) || other.currentStreakDays == _this.currentStreakDays)&&(identical(other.lastWorkoutAt, _this.lastWorkoutAt) || other.lastWorkoutAt == _this.lastWorkoutAt)&&(identical(other.totalPrs, _this.totalPrs) || other.totalPrs == _this.totalPrs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutStatsSummary;
  return Object.hash(runtimeType,_this.totalWorkouts,_this.totalVolumeKg,_this.weeklyVolumeKg,_this.currentStreakDays,_this.lastWorkoutAt,_this.totalPrs);
}

@override
String toString() {
  final _this = this as WorkoutStatsSummary;
  return 'WorkoutStatsSummary(totalWorkouts: ${_this.totalWorkouts}, totalVolumeKg: ${_this.totalVolumeKg}, weeklyVolumeKg: ${_this.weeklyVolumeKg}, currentStreakDays: ${_this.currentStreakDays}, lastWorkoutAt: ${_this.lastWorkoutAt}, totalPrs: ${_this.totalPrs})';
}


}

/// @nodoc
abstract mixin class $WorkoutStatsSummaryCopyWith<$Res>  {
  factory $WorkoutStatsSummaryCopyWith(WorkoutStatsSummary value, $Res Function(WorkoutStatsSummary) _then) = _$WorkoutStatsSummaryCopyWithImpl;
@useResult
$Res call({
 int totalWorkouts, double totalVolumeKg, double weeklyVolumeKg, int currentStreakDays, String? lastWorkoutAt, int totalPrs
});




}
/// @nodoc
class _$WorkoutStatsSummaryCopyWithImpl<$Res>
    implements $WorkoutStatsSummaryCopyWith<$Res> {
  _$WorkoutStatsSummaryCopyWithImpl(this._self, this._then);

  final WorkoutStatsSummary _self;
  final $Res Function(WorkoutStatsSummary) _then;

/// Create a copy of WorkoutStatsSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalWorkouts = null,Object? totalVolumeKg = null,Object? weeklyVolumeKg = null,Object? currentStreakDays = null,Object? lastWorkoutAt = freezed,Object? totalPrs = null,}) {
  return _then(WorkoutStatsSummary(
totalWorkouts: null == totalWorkouts ? _self.totalWorkouts : totalWorkouts // ignore: cast_nullable_to_non_nullable
as int,totalVolumeKg: null == totalVolumeKg ? _self.totalVolumeKg : totalVolumeKg // ignore: cast_nullable_to_non_nullable
as double,weeklyVolumeKg: null == weeklyVolumeKg ? _self.weeklyVolumeKg : weeklyVolumeKg // ignore: cast_nullable_to_non_nullable
as double,currentStreakDays: null == currentStreakDays ? _self.currentStreakDays : currentStreakDays // ignore: cast_nullable_to_non_nullable
as int,lastWorkoutAt: freezed == lastWorkoutAt ? _self.lastWorkoutAt : lastWorkoutAt // ignore: cast_nullable_to_non_nullable
as String?,totalPrs: null == totalPrs ? _self.totalPrs : totalPrs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutStatsSummary].
extension WorkoutStatsSummaryPatterns on WorkoutStatsSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutStatsSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutStatsSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutStatsSummary value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutStatsSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutStatsSummary value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutStatsSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalWorkouts,  double totalVolumeKg,  double weeklyVolumeKg,  int currentStreakDays,  String? lastWorkoutAt,  int totalPrs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutStatsSummary() when $default != null:
return $default(_that.totalWorkouts,_that.totalVolumeKg,_that.weeklyVolumeKg,_that.currentStreakDays,_that.lastWorkoutAt,_that.totalPrs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalWorkouts,  double totalVolumeKg,  double weeklyVolumeKg,  int currentStreakDays,  String? lastWorkoutAt,  int totalPrs)  $default,) {final _that = this;
switch (_that) {
case _WorkoutStatsSummary():
return $default(_that.totalWorkouts,_that.totalVolumeKg,_that.weeklyVolumeKg,_that.currentStreakDays,_that.lastWorkoutAt,_that.totalPrs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalWorkouts,  double totalVolumeKg,  double weeklyVolumeKg,  int currentStreakDays,  String? lastWorkoutAt,  int totalPrs)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutStatsSummary() when $default != null:
return $default(_that.totalWorkouts,_that.totalVolumeKg,_that.weeklyVolumeKg,_that.currentStreakDays,_that.lastWorkoutAt,_that.totalPrs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutStatsSummary implements WorkoutStatsSummary {
  const _WorkoutStatsSummary({this.totalWorkouts = 0, this.totalVolumeKg = 0.0, this.weeklyVolumeKg = 0.0, this.currentStreakDays = 0, this.lastWorkoutAt, this.totalPrs = 0});
  factory _WorkoutStatsSummary.fromJson(Map<String, dynamic> json) => _$WorkoutStatsSummaryFromJson(json);

@override@JsonKey() final  int totalWorkouts;
@override@JsonKey() final  double totalVolumeKg;
@override@JsonKey() final  double weeklyVolumeKg;
@override@JsonKey() final  int currentStreakDays;
@override final  String? lastWorkoutAt;
@override@JsonKey() final  int totalPrs;

/// Create a copy of WorkoutStatsSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutStatsSummaryCopyWith<_WorkoutStatsSummary> get copyWith => __$WorkoutStatsSummaryCopyWithImpl<_WorkoutStatsSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutStatsSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutStatsSummary&&(identical(other.totalWorkouts, totalWorkouts) || other.totalWorkouts == totalWorkouts)&&(identical(other.totalVolumeKg, totalVolumeKg) || other.totalVolumeKg == totalVolumeKg)&&(identical(other.weeklyVolumeKg, weeklyVolumeKg) || other.weeklyVolumeKg == weeklyVolumeKg)&&(identical(other.currentStreakDays, currentStreakDays) || other.currentStreakDays == currentStreakDays)&&(identical(other.lastWorkoutAt, lastWorkoutAt) || other.lastWorkoutAt == lastWorkoutAt)&&(identical(other.totalPrs, totalPrs) || other.totalPrs == totalPrs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalWorkouts,totalVolumeKg,weeklyVolumeKg,currentStreakDays,lastWorkoutAt,totalPrs);
}

@override
String toString() {
    return 'WorkoutStatsSummary(totalWorkouts: $totalWorkouts, totalVolumeKg: $totalVolumeKg, weeklyVolumeKg: $weeklyVolumeKg, currentStreakDays: $currentStreakDays, lastWorkoutAt: $lastWorkoutAt, totalPrs: $totalPrs)';
}


}

/// @nodoc
abstract mixin class _$WorkoutStatsSummaryCopyWith<$Res> implements $WorkoutStatsSummaryCopyWith<$Res> {
  factory _$WorkoutStatsSummaryCopyWith(_WorkoutStatsSummary value, $Res Function(_WorkoutStatsSummary) _then) = __$WorkoutStatsSummaryCopyWithImpl;
@override @useResult
$Res call({
 int totalWorkouts, double totalVolumeKg, double weeklyVolumeKg, int currentStreakDays, String? lastWorkoutAt, int totalPrs
});




}
/// @nodoc
class __$WorkoutStatsSummaryCopyWithImpl<$Res>
    implements _$WorkoutStatsSummaryCopyWith<$Res> {
  __$WorkoutStatsSummaryCopyWithImpl(this._self, this._then);

  final _WorkoutStatsSummary _self;
  final $Res Function(_WorkoutStatsSummary) _then;

/// Create a copy of WorkoutStatsSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalWorkouts = null,Object? totalVolumeKg = null,Object? weeklyVolumeKg = null,Object? currentStreakDays = null,Object? lastWorkoutAt = freezed,Object? totalPrs = null,}) {
  return _then(_WorkoutStatsSummary(
totalWorkouts: null == totalWorkouts ? _self.totalWorkouts : totalWorkouts // ignore: cast_nullable_to_non_nullable
as int,totalVolumeKg: null == totalVolumeKg ? _self.totalVolumeKg : totalVolumeKg // ignore: cast_nullable_to_non_nullable
as double,weeklyVolumeKg: null == weeklyVolumeKg ? _self.weeklyVolumeKg : weeklyVolumeKg // ignore: cast_nullable_to_non_nullable
as double,currentStreakDays: null == currentStreakDays ? _self.currentStreakDays : currentStreakDays // ignore: cast_nullable_to_non_nullable
as int,lastWorkoutAt: freezed == lastWorkoutAt ? _self.lastWorkoutAt : lastWorkoutAt // ignore: cast_nullable_to_non_nullable
as String?,totalPrs: null == totalPrs ? _self.totalPrs : totalPrs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
