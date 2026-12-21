// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserProfile {

 String get uid; String get email; String get displayName; double get weightKg; double get heightCm; int get age; BiologicalSex get sex; double? get bodyFatPercent; FitnessGoal get goal; ActivityLevel get activityLevel; int get streakDays; int get basicFitVisits; Map<String, double> get muscleFatigue; String? get muscleFatigueUpdatedAt; int get muscleFatigueVersion; int get xp; int get level; double get dotsScore; int get overallRating; double get bestSquatKg; double get bestBenchKg; double get bestDeadliftKg; Map<String, int> get muscleXp; Map<String, int> get muscleLevels; bool get isAtGym; String? get gymStatusUpdatedAt; int get basicFitStreakDays; int get basicFitTotalMinutes; String? get basicFitLastVisitAt; String? get activeGuildId; String get createdAt; String get updatedAt;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);

  /// Serializes this UserProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.bodyFatPercent, _this.bodyFatPercent) || other.bodyFatPercent == _this.bodyFatPercent)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.activityLevel, _this.activityLevel) || other.activityLevel == _this.activityLevel)&&(identical(other.streakDays, _this.streakDays) || other.streakDays == _this.streakDays)&&(identical(other.basicFitVisits, _this.basicFitVisits) || other.basicFitVisits == _this.basicFitVisits)&&const DeepCollectionEquality().equals(other.muscleFatigue, _this.muscleFatigue)&&(identical(other.muscleFatigueUpdatedAt, _this.muscleFatigueUpdatedAt) || other.muscleFatigueUpdatedAt == _this.muscleFatigueUpdatedAt)&&(identical(other.muscleFatigueVersion, _this.muscleFatigueVersion) || other.muscleFatigueVersion == _this.muscleFatigueVersion)&&(identical(other.xp, _this.xp) || other.xp == _this.xp)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.dotsScore, _this.dotsScore) || other.dotsScore == _this.dotsScore)&&(identical(other.overallRating, _this.overallRating) || other.overallRating == _this.overallRating)&&(identical(other.bestSquatKg, _this.bestSquatKg) || other.bestSquatKg == _this.bestSquatKg)&&(identical(other.bestBenchKg, _this.bestBenchKg) || other.bestBenchKg == _this.bestBenchKg)&&(identical(other.bestDeadliftKg, _this.bestDeadliftKg) || other.bestDeadliftKg == _this.bestDeadliftKg)&&const DeepCollectionEquality().equals(other.muscleXp, _this.muscleXp)&&const DeepCollectionEquality().equals(other.muscleLevels, _this.muscleLevels)&&(identical(other.isAtGym, _this.isAtGym) || other.isAtGym == _this.isAtGym)&&(identical(other.gymStatusUpdatedAt, _this.gymStatusUpdatedAt) || other.gymStatusUpdatedAt == _this.gymStatusUpdatedAt)&&(identical(other.basicFitStreakDays, _this.basicFitStreakDays) || other.basicFitStreakDays == _this.basicFitStreakDays)&&(identical(other.basicFitTotalMinutes, _this.basicFitTotalMinutes) || other.basicFitTotalMinutes == _this.basicFitTotalMinutes)&&(identical(other.basicFitLastVisitAt, _this.basicFitLastVisitAt) || other.basicFitLastVisitAt == _this.basicFitLastVisitAt)&&(identical(other.activeGuildId, _this.activeGuildId) || other.activeGuildId == _this.activeGuildId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserProfile;
  return Object.hashAll([runtimeType,_this.uid,_this.email,_this.displayName,_this.weightKg,_this.heightCm,_this.age,_this.sex,_this.bodyFatPercent,_this.goal,_this.activityLevel,_this.streakDays,_this.basicFitVisits,const DeepCollectionEquality().hash(_this.muscleFatigue),_this.muscleFatigueUpdatedAt,_this.muscleFatigueVersion,_this.xp,_this.level,_this.dotsScore,_this.overallRating,_this.bestSquatKg,_this.bestBenchKg,_this.bestDeadliftKg,const DeepCollectionEquality().hash(_this.muscleXp),const DeepCollectionEquality().hash(_this.muscleLevels),_this.isAtGym,_this.gymStatusUpdatedAt,_this.basicFitStreakDays,_this.basicFitTotalMinutes,_this.basicFitLastVisitAt,_this.activeGuildId,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as UserProfile;
  return 'UserProfile(uid: ${_this.uid}, email: ${_this.email}, displayName: ${_this.displayName}, weightKg: ${_this.weightKg}, heightCm: ${_this.heightCm}, age: ${_this.age}, sex: ${_this.sex}, bodyFatPercent: ${_this.bodyFatPercent}, goal: ${_this.goal}, activityLevel: ${_this.activityLevel}, streakDays: ${_this.streakDays}, basicFitVisits: ${_this.basicFitVisits}, muscleFatigue: ${_this.muscleFatigue}, muscleFatigueUpdatedAt: ${_this.muscleFatigueUpdatedAt}, muscleFatigueVersion: ${_this.muscleFatigueVersion}, xp: ${_this.xp}, level: ${_this.level}, dotsScore: ${_this.dotsScore}, overallRating: ${_this.overallRating}, bestSquatKg: ${_this.bestSquatKg}, bestBenchKg: ${_this.bestBenchKg}, bestDeadliftKg: ${_this.bestDeadliftKg}, muscleXp: ${_this.muscleXp}, muscleLevels: ${_this.muscleLevels}, isAtGym: ${_this.isAtGym}, gymStatusUpdatedAt: ${_this.gymStatusUpdatedAt}, basicFitStreakDays: ${_this.basicFitStreakDays}, basicFitTotalMinutes: ${_this.basicFitTotalMinutes}, basicFitLastVisitAt: ${_this.basicFitLastVisitAt}, activeGuildId: ${_this.activeGuildId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
 String uid, String email, String displayName, double weightKg, double heightCm, int age, BiologicalSex sex, double? bodyFatPercent, FitnessGoal goal, ActivityLevel activityLevel, int streakDays, int basicFitVisits, Map<String, double> muscleFatigue, String? muscleFatigueUpdatedAt, int muscleFatigueVersion, int xp, int level, double dotsScore, int overallRating, double bestSquatKg, double bestBenchKg, double bestDeadliftKg, Map<String, int> muscleXp, Map<String, int> muscleLevels, bool isAtGym, String? gymStatusUpdatedAt, int basicFitStreakDays, int basicFitTotalMinutes, String? basicFitLastVisitAt, String? activeGuildId, String createdAt, String updatedAt
});




}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? email = null,Object? displayName = null,Object? weightKg = null,Object? heightCm = null,Object? age = null,Object? sex = null,Object? bodyFatPercent = freezed,Object? goal = null,Object? activityLevel = null,Object? streakDays = null,Object? basicFitVisits = null,Object? muscleFatigue = null,Object? muscleFatigueUpdatedAt = freezed,Object? muscleFatigueVersion = null,Object? xp = null,Object? level = null,Object? dotsScore = null,Object? overallRating = null,Object? bestSquatKg = null,Object? bestBenchKg = null,Object? bestDeadliftKg = null,Object? muscleXp = null,Object? muscleLevels = null,Object? isAtGym = null,Object? gymStatusUpdatedAt = freezed,Object? basicFitStreakDays = null,Object? basicFitTotalMinutes = null,Object? basicFitLastVisitAt = freezed,Object? activeGuildId = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(UserProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,heightCm: null == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as BiologicalSex,bodyFatPercent: freezed == bodyFatPercent ? _self.bodyFatPercent : bodyFatPercent // ignore: cast_nullable_to_non_nullable
as double?,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as FitnessGoal,activityLevel: null == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as ActivityLevel,streakDays: null == streakDays ? _self.streakDays : streakDays // ignore: cast_nullable_to_non_nullable
as int,basicFitVisits: null == basicFitVisits ? _self.basicFitVisits : basicFitVisits // ignore: cast_nullable_to_non_nullable
as int,muscleFatigue: null == muscleFatigue ? _self.muscleFatigue : muscleFatigue // ignore: cast_nullable_to_non_nullable
as Map<String, double>,muscleFatigueUpdatedAt: freezed == muscleFatigueUpdatedAt ? _self.muscleFatigueUpdatedAt : muscleFatigueUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,muscleFatigueVersion: null == muscleFatigueVersion ? _self.muscleFatigueVersion : muscleFatigueVersion // ignore: cast_nullable_to_non_nullable
as int,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,dotsScore: null == dotsScore ? _self.dotsScore : dotsScore // ignore: cast_nullable_to_non_nullable
as double,overallRating: null == overallRating ? _self.overallRating : overallRating // ignore: cast_nullable_to_non_nullable
as int,bestSquatKg: null == bestSquatKg ? _self.bestSquatKg : bestSquatKg // ignore: cast_nullable_to_non_nullable
as double,bestBenchKg: null == bestBenchKg ? _self.bestBenchKg : bestBenchKg // ignore: cast_nullable_to_non_nullable
as double,bestDeadliftKg: null == bestDeadliftKg ? _self.bestDeadliftKg : bestDeadliftKg // ignore: cast_nullable_to_non_nullable
as double,muscleXp: null == muscleXp ? _self.muscleXp : muscleXp // ignore: cast_nullable_to_non_nullable
as Map<String, int>,muscleLevels: null == muscleLevels ? _self.muscleLevels : muscleLevels // ignore: cast_nullable_to_non_nullable
as Map<String, int>,isAtGym: null == isAtGym ? _self.isAtGym : isAtGym // ignore: cast_nullable_to_non_nullable
as bool,gymStatusUpdatedAt: freezed == gymStatusUpdatedAt ? _self.gymStatusUpdatedAt : gymStatusUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,basicFitStreakDays: null == basicFitStreakDays ? _self.basicFitStreakDays : basicFitStreakDays // ignore: cast_nullable_to_non_nullable
as int,basicFitTotalMinutes: null == basicFitTotalMinutes ? _self.basicFitTotalMinutes : basicFitTotalMinutes // ignore: cast_nullable_to_non_nullable
as int,basicFitLastVisitAt: freezed == basicFitLastVisitAt ? _self.basicFitLastVisitAt : basicFitLastVisitAt // ignore: cast_nullable_to_non_nullable
as String?,activeGuildId: freezed == activeGuildId ? _self.activeGuildId : activeGuildId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String email,  String displayName,  double weightKg,  double heightCm,  int age,  BiologicalSex sex,  double? bodyFatPercent,  FitnessGoal goal,  ActivityLevel activityLevel,  int streakDays,  int basicFitVisits,  Map<String, double> muscleFatigue,  String? muscleFatigueUpdatedAt,  int muscleFatigueVersion,  int xp,  int level,  double dotsScore,  int overallRating,  double bestSquatKg,  double bestBenchKg,  double bestDeadliftKg,  Map<String, int> muscleXp,  Map<String, int> muscleLevels,  bool isAtGym,  String? gymStatusUpdatedAt,  int basicFitStreakDays,  int basicFitTotalMinutes,  String? basicFitLastVisitAt,  String? activeGuildId,  String createdAt,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.uid,_that.email,_that.displayName,_that.weightKg,_that.heightCm,_that.age,_that.sex,_that.bodyFatPercent,_that.goal,_that.activityLevel,_that.streakDays,_that.basicFitVisits,_that.muscleFatigue,_that.muscleFatigueUpdatedAt,_that.muscleFatigueVersion,_that.xp,_that.level,_that.dotsScore,_that.overallRating,_that.bestSquatKg,_that.bestBenchKg,_that.bestDeadliftKg,_that.muscleXp,_that.muscleLevels,_that.isAtGym,_that.gymStatusUpdatedAt,_that.basicFitStreakDays,_that.basicFitTotalMinutes,_that.basicFitLastVisitAt,_that.activeGuildId,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String email,  String displayName,  double weightKg,  double heightCm,  int age,  BiologicalSex sex,  double? bodyFatPercent,  FitnessGoal goal,  ActivityLevel activityLevel,  int streakDays,  int basicFitVisits,  Map<String, double> muscleFatigue,  String? muscleFatigueUpdatedAt,  int muscleFatigueVersion,  int xp,  int level,  double dotsScore,  int overallRating,  double bestSquatKg,  double bestBenchKg,  double bestDeadliftKg,  Map<String, int> muscleXp,  Map<String, int> muscleLevels,  bool isAtGym,  String? gymStatusUpdatedAt,  int basicFitStreakDays,  int basicFitTotalMinutes,  String? basicFitLastVisitAt,  String? activeGuildId,  String createdAt,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.uid,_that.email,_that.displayName,_that.weightKg,_that.heightCm,_that.age,_that.sex,_that.bodyFatPercent,_that.goal,_that.activityLevel,_that.streakDays,_that.basicFitVisits,_that.muscleFatigue,_that.muscleFatigueUpdatedAt,_that.muscleFatigueVersion,_that.xp,_that.level,_that.dotsScore,_that.overallRating,_that.bestSquatKg,_that.bestBenchKg,_that.bestDeadliftKg,_that.muscleXp,_that.muscleLevels,_that.isAtGym,_that.gymStatusUpdatedAt,_that.basicFitStreakDays,_that.basicFitTotalMinutes,_that.basicFitLastVisitAt,_that.activeGuildId,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String email,  String displayName,  double weightKg,  double heightCm,  int age,  BiologicalSex sex,  double? bodyFatPercent,  FitnessGoal goal,  ActivityLevel activityLevel,  int streakDays,  int basicFitVisits,  Map<String, double> muscleFatigue,  String? muscleFatigueUpdatedAt,  int muscleFatigueVersion,  int xp,  int level,  double dotsScore,  int overallRating,  double bestSquatKg,  double bestBenchKg,  double bestDeadliftKg,  Map<String, int> muscleXp,  Map<String, int> muscleLevels,  bool isAtGym,  String? gymStatusUpdatedAt,  int basicFitStreakDays,  int basicFitTotalMinutes,  String? basicFitLastVisitAt,  String? activeGuildId,  String createdAt,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.uid,_that.email,_that.displayName,_that.weightKg,_that.heightCm,_that.age,_that.sex,_that.bodyFatPercent,_that.goal,_that.activityLevel,_that.streakDays,_that.basicFitVisits,_that.muscleFatigue,_that.muscleFatigueUpdatedAt,_that.muscleFatigueVersion,_that.xp,_that.level,_that.dotsScore,_that.overallRating,_that.bestSquatKg,_that.bestBenchKg,_that.bestDeadliftKg,_that.muscleXp,_that.muscleLevels,_that.isAtGym,_that.gymStatusUpdatedAt,_that.basicFitStreakDays,_that.basicFitTotalMinutes,_that.basicFitLastVisitAt,_that.activeGuildId,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserProfile implements UserProfile {
  const _UserProfile({required this.uid, required this.email, required this.displayName, required this.weightKg, required this.heightCm, required this.age, required this.sex, this.bodyFatPercent, required this.goal, required this.activityLevel, this.streakDays = 0, this.basicFitVisits = 0,  Map<String, double> muscleFatigue = const <String, double>{}, this.muscleFatigueUpdatedAt, this.muscleFatigueVersion = 1, this.xp = 0, this.level = 1, this.dotsScore = 0.0, this.overallRating = 1, this.bestSquatKg = 0.0, this.bestBenchKg = 0.0, this.bestDeadliftKg = 0.0,  Map<String, int> muscleXp = const <String, int>{},  Map<String, int> muscleLevels = const <String, int>{}, this.isAtGym = false, this.gymStatusUpdatedAt, this.basicFitStreakDays = 0, this.basicFitTotalMinutes = 0, this.basicFitLastVisitAt, this.activeGuildId, required this.createdAt, required this.updatedAt}): _muscleFatigue = muscleFatigue,_muscleXp = muscleXp,_muscleLevels = muscleLevels;
  factory _UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);

@override final  String uid;
@override final  String email;
@override final  String displayName;
@override final  double weightKg;
@override final  double heightCm;
@override final  int age;
@override final  BiologicalSex sex;
@override final  double? bodyFatPercent;
@override final  FitnessGoal goal;
@override final  ActivityLevel activityLevel;
@override@JsonKey() final  int streakDays;
@override@JsonKey() final  int basicFitVisits;
 final  Map<String, double> _muscleFatigue;
@override@JsonKey() Map<String, double> get muscleFatigue {
  if (_muscleFatigue is EqualUnmodifiableMapView) return _muscleFatigue;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_muscleFatigue);
}

@override final  String? muscleFatigueUpdatedAt;
@override@JsonKey() final  int muscleFatigueVersion;
@override@JsonKey() final  int xp;
@override@JsonKey() final  int level;
@override@JsonKey() final  double dotsScore;
@override@JsonKey() final  int overallRating;
@override@JsonKey() final  double bestSquatKg;
@override@JsonKey() final  double bestBenchKg;
@override@JsonKey() final  double bestDeadliftKg;
 final  Map<String, int> _muscleXp;
@override@JsonKey() Map<String, int> get muscleXp {
  if (_muscleXp is EqualUnmodifiableMapView) return _muscleXp;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_muscleXp);
}

 final  Map<String, int> _muscleLevels;
@override@JsonKey() Map<String, int> get muscleLevels {
  if (_muscleLevels is EqualUnmodifiableMapView) return _muscleLevels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_muscleLevels);
}

@override@JsonKey() final  bool isAtGym;
@override final  String? gymStatusUpdatedAt;
@override@JsonKey() final  int basicFitStreakDays;
@override@JsonKey() final  int basicFitTotalMinutes;
@override final  String? basicFitLastVisitAt;
@override final  String? activeGuildId;
@override final  String createdAt;
@override final  String updatedAt;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.email, email) || other.email == email)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.age, age) || other.age == age)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.bodyFatPercent, bodyFatPercent) || other.bodyFatPercent == bodyFatPercent)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.activityLevel, activityLevel) || other.activityLevel == activityLevel)&&(identical(other.streakDays, streakDays) || other.streakDays == streakDays)&&(identical(other.basicFitVisits, basicFitVisits) || other.basicFitVisits == basicFitVisits)&&const DeepCollectionEquality().equals(other.muscleFatigue, _muscleFatigue)&&(identical(other.muscleFatigueUpdatedAt, muscleFatigueUpdatedAt) || other.muscleFatigueUpdatedAt == muscleFatigueUpdatedAt)&&(identical(other.muscleFatigueVersion, muscleFatigueVersion) || other.muscleFatigueVersion == muscleFatigueVersion)&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.level, level) || other.level == level)&&(identical(other.dotsScore, dotsScore) || other.dotsScore == dotsScore)&&(identical(other.overallRating, overallRating) || other.overallRating == overallRating)&&(identical(other.bestSquatKg, bestSquatKg) || other.bestSquatKg == bestSquatKg)&&(identical(other.bestBenchKg, bestBenchKg) || other.bestBenchKg == bestBenchKg)&&(identical(other.bestDeadliftKg, bestDeadliftKg) || other.bestDeadliftKg == bestDeadliftKg)&&const DeepCollectionEquality().equals(other.muscleXp, _muscleXp)&&const DeepCollectionEquality().equals(other.muscleLevels, _muscleLevels)&&(identical(other.isAtGym, isAtGym) || other.isAtGym == isAtGym)&&(identical(other.gymStatusUpdatedAt, gymStatusUpdatedAt) || other.gymStatusUpdatedAt == gymStatusUpdatedAt)&&(identical(other.basicFitStreakDays, basicFitStreakDays) || other.basicFitStreakDays == basicFitStreakDays)&&(identical(other.basicFitTotalMinutes, basicFitTotalMinutes) || other.basicFitTotalMinutes == basicFitTotalMinutes)&&(identical(other.basicFitLastVisitAt, basicFitLastVisitAt) || other.basicFitLastVisitAt == basicFitLastVisitAt)&&(identical(other.activeGuildId, activeGuildId) || other.activeGuildId == activeGuildId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,uid,email,displayName,weightKg,heightCm,age,sex,bodyFatPercent,goal,activityLevel,streakDays,basicFitVisits,const DeepCollectionEquality().hash(_muscleFatigue),muscleFatigueUpdatedAt,muscleFatigueVersion,xp,level,dotsScore,overallRating,bestSquatKg,bestBenchKg,bestDeadliftKg,const DeepCollectionEquality().hash(_muscleXp),const DeepCollectionEquality().hash(_muscleLevels),isAtGym,gymStatusUpdatedAt,basicFitStreakDays,basicFitTotalMinutes,basicFitLastVisitAt,activeGuildId,createdAt,updatedAt]);
}

@override
String toString() {
    return 'UserProfile(uid: $uid, email: $email, displayName: $displayName, weightKg: $weightKg, heightCm: $heightCm, age: $age, sex: $sex, bodyFatPercent: $bodyFatPercent, goal: $goal, activityLevel: $activityLevel, streakDays: $streakDays, basicFitVisits: $basicFitVisits, muscleFatigue: $muscleFatigue, muscleFatigueUpdatedAt: $muscleFatigueUpdatedAt, muscleFatigueVersion: $muscleFatigueVersion, xp: $xp, level: $level, dotsScore: $dotsScore, overallRating: $overallRating, bestSquatKg: $bestSquatKg, bestBenchKg: $bestBenchKg, bestDeadliftKg: $bestDeadliftKg, muscleXp: $muscleXp, muscleLevels: $muscleLevels, isAtGym: $isAtGym, gymStatusUpdatedAt: $gymStatusUpdatedAt, basicFitStreakDays: $basicFitStreakDays, basicFitTotalMinutes: $basicFitTotalMinutes, basicFitLastVisitAt: $basicFitLastVisitAt, activeGuildId: $activeGuildId, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
 String uid, String email, String displayName, double weightKg, double heightCm, int age, BiologicalSex sex, double? bodyFatPercent, FitnessGoal goal, ActivityLevel activityLevel, int streakDays, int basicFitVisits, Map<String, double> muscleFatigue, String? muscleFatigueUpdatedAt, int muscleFatigueVersion, int xp, int level, double dotsScore, int overallRating, double bestSquatKg, double bestBenchKg, double bestDeadliftKg, Map<String, int> muscleXp, Map<String, int> muscleLevels, bool isAtGym, String? gymStatusUpdatedAt, int basicFitStreakDays, int basicFitTotalMinutes, String? basicFitLastVisitAt, String? activeGuildId, String createdAt, String updatedAt
});




}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? email = null,Object? displayName = null,Object? weightKg = null,Object? heightCm = null,Object? age = null,Object? sex = null,Object? bodyFatPercent = freezed,Object? goal = null,Object? activityLevel = null,Object? streakDays = null,Object? basicFitVisits = null,Object? muscleFatigue = null,Object? muscleFatigueUpdatedAt = freezed,Object? muscleFatigueVersion = null,Object? xp = null,Object? level = null,Object? dotsScore = null,Object? overallRating = null,Object? bestSquatKg = null,Object? bestBenchKg = null,Object? bestDeadliftKg = null,Object? muscleXp = null,Object? muscleLevels = null,Object? isAtGym = null,Object? gymStatusUpdatedAt = freezed,Object? basicFitStreakDays = null,Object? basicFitTotalMinutes = null,Object? basicFitLastVisitAt = freezed,Object? activeGuildId = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_UserProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,heightCm: null == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as BiologicalSex,bodyFatPercent: freezed == bodyFatPercent ? _self.bodyFatPercent : bodyFatPercent // ignore: cast_nullable_to_non_nullable
as double?,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as FitnessGoal,activityLevel: null == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as ActivityLevel,streakDays: null == streakDays ? _self.streakDays : streakDays // ignore: cast_nullable_to_non_nullable
as int,basicFitVisits: null == basicFitVisits ? _self.basicFitVisits : basicFitVisits // ignore: cast_nullable_to_non_nullable
as int,muscleFatigue: null == muscleFatigue ? _self._muscleFatigue : muscleFatigue // ignore: cast_nullable_to_non_nullable
as Map<String, double>,muscleFatigueUpdatedAt: freezed == muscleFatigueUpdatedAt ? _self.muscleFatigueUpdatedAt : muscleFatigueUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,muscleFatigueVersion: null == muscleFatigueVersion ? _self.muscleFatigueVersion : muscleFatigueVersion // ignore: cast_nullable_to_non_nullable
as int,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,dotsScore: null == dotsScore ? _self.dotsScore : dotsScore // ignore: cast_nullable_to_non_nullable
as double,overallRating: null == overallRating ? _self.overallRating : overallRating // ignore: cast_nullable_to_non_nullable
as int,bestSquatKg: null == bestSquatKg ? _self.bestSquatKg : bestSquatKg // ignore: cast_nullable_to_non_nullable
as double,bestBenchKg: null == bestBenchKg ? _self.bestBenchKg : bestBenchKg // ignore: cast_nullable_to_non_nullable
as double,bestDeadliftKg: null == bestDeadliftKg ? _self.bestDeadliftKg : bestDeadliftKg // ignore: cast_nullable_to_non_nullable
as double,muscleXp: null == muscleXp ? _self._muscleXp : muscleXp // ignore: cast_nullable_to_non_nullable
as Map<String, int>,muscleLevels: null == muscleLevels ? _self._muscleLevels : muscleLevels // ignore: cast_nullable_to_non_nullable
as Map<String, int>,isAtGym: null == isAtGym ? _self.isAtGym : isAtGym // ignore: cast_nullable_to_non_nullable
as bool,gymStatusUpdatedAt: freezed == gymStatusUpdatedAt ? _self.gymStatusUpdatedAt : gymStatusUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,basicFitStreakDays: null == basicFitStreakDays ? _self.basicFitStreakDays : basicFitStreakDays // ignore: cast_nullable_to_non_nullable
as int,basicFitTotalMinutes: null == basicFitTotalMinutes ? _self.basicFitTotalMinutes : basicFitTotalMinutes // ignore: cast_nullable_to_non_nullable
as int,basicFitLastVisitAt: freezed == basicFitLastVisitAt ? _self.basicFitLastVisitAt : basicFitLastVisitAt // ignore: cast_nullable_to_non_nullable
as String?,activeGuildId: freezed == activeGuildId ? _self.activeGuildId : activeGuildId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
