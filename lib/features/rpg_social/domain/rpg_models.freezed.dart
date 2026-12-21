// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rpg_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RpgProfileSnapshot {

 int get xp; int get level; int get currentLevelStartXp; int get nextLevelXp; double get levelProgress; String get tierKey; String get tierLabelFr; String get athleteTitle; String get archetypeTag; int get overallRating; int get frcStat; int get endStat; int get volStat; int get regStat; int get hypStat; int get dotStat; double get bestSquatKg; double get bestBenchKg; double get bestDeadliftKg; double get dotsScore; bool get isEstimatedDots; Map<String, int> get muscleXp; Map<String, int> get muscleLevels; List<MuscleSkillNode> get skillTree; List<RpgQuest> get quests;
/// Create a copy of RpgProfileSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RpgProfileSnapshotCopyWith<RpgProfileSnapshot> get copyWith => _$RpgProfileSnapshotCopyWithImpl<RpgProfileSnapshot>(this as RpgProfileSnapshot, _$identity);

  /// Serializes this RpgProfileSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RpgProfileSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RpgProfileSnapshot&&(identical(other.xp, _this.xp) || other.xp == _this.xp)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.currentLevelStartXp, _this.currentLevelStartXp) || other.currentLevelStartXp == _this.currentLevelStartXp)&&(identical(other.nextLevelXp, _this.nextLevelXp) || other.nextLevelXp == _this.nextLevelXp)&&(identical(other.levelProgress, _this.levelProgress) || other.levelProgress == _this.levelProgress)&&(identical(other.tierKey, _this.tierKey) || other.tierKey == _this.tierKey)&&(identical(other.tierLabelFr, _this.tierLabelFr) || other.tierLabelFr == _this.tierLabelFr)&&(identical(other.athleteTitle, _this.athleteTitle) || other.athleteTitle == _this.athleteTitle)&&(identical(other.archetypeTag, _this.archetypeTag) || other.archetypeTag == _this.archetypeTag)&&(identical(other.overallRating, _this.overallRating) || other.overallRating == _this.overallRating)&&(identical(other.frcStat, _this.frcStat) || other.frcStat == _this.frcStat)&&(identical(other.endStat, _this.endStat) || other.endStat == _this.endStat)&&(identical(other.volStat, _this.volStat) || other.volStat == _this.volStat)&&(identical(other.regStat, _this.regStat) || other.regStat == _this.regStat)&&(identical(other.hypStat, _this.hypStat) || other.hypStat == _this.hypStat)&&(identical(other.dotStat, _this.dotStat) || other.dotStat == _this.dotStat)&&(identical(other.bestSquatKg, _this.bestSquatKg) || other.bestSquatKg == _this.bestSquatKg)&&(identical(other.bestBenchKg, _this.bestBenchKg) || other.bestBenchKg == _this.bestBenchKg)&&(identical(other.bestDeadliftKg, _this.bestDeadliftKg) || other.bestDeadliftKg == _this.bestDeadliftKg)&&(identical(other.dotsScore, _this.dotsScore) || other.dotsScore == _this.dotsScore)&&(identical(other.isEstimatedDots, _this.isEstimatedDots) || other.isEstimatedDots == _this.isEstimatedDots)&&const DeepCollectionEquality().equals(other.muscleXp, _this.muscleXp)&&const DeepCollectionEquality().equals(other.muscleLevels, _this.muscleLevels)&&const DeepCollectionEquality().equals(other.skillTree, _this.skillTree)&&const DeepCollectionEquality().equals(other.quests, _this.quests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RpgProfileSnapshot;
  return Object.hashAll([runtimeType,_this.xp,_this.level,_this.currentLevelStartXp,_this.nextLevelXp,_this.levelProgress,_this.tierKey,_this.tierLabelFr,_this.athleteTitle,_this.archetypeTag,_this.overallRating,_this.frcStat,_this.endStat,_this.volStat,_this.regStat,_this.hypStat,_this.dotStat,_this.bestSquatKg,_this.bestBenchKg,_this.bestDeadliftKg,_this.dotsScore,_this.isEstimatedDots,const DeepCollectionEquality().hash(_this.muscleXp),const DeepCollectionEquality().hash(_this.muscleLevels),const DeepCollectionEquality().hash(_this.skillTree),const DeepCollectionEquality().hash(_this.quests)]);
}

@override
String toString() {
  final _this = this as RpgProfileSnapshot;
  return 'RpgProfileSnapshot(xp: ${_this.xp}, level: ${_this.level}, currentLevelStartXp: ${_this.currentLevelStartXp}, nextLevelXp: ${_this.nextLevelXp}, levelProgress: ${_this.levelProgress}, tierKey: ${_this.tierKey}, tierLabelFr: ${_this.tierLabelFr}, athleteTitle: ${_this.athleteTitle}, archetypeTag: ${_this.archetypeTag}, overallRating: ${_this.overallRating}, frcStat: ${_this.frcStat}, endStat: ${_this.endStat}, volStat: ${_this.volStat}, regStat: ${_this.regStat}, hypStat: ${_this.hypStat}, dotStat: ${_this.dotStat}, bestSquatKg: ${_this.bestSquatKg}, bestBenchKg: ${_this.bestBenchKg}, bestDeadliftKg: ${_this.bestDeadliftKg}, dotsScore: ${_this.dotsScore}, isEstimatedDots: ${_this.isEstimatedDots}, muscleXp: ${_this.muscleXp}, muscleLevels: ${_this.muscleLevels}, skillTree: ${_this.skillTree}, quests: ${_this.quests})';
}


}

/// @nodoc
abstract mixin class $RpgProfileSnapshotCopyWith<$Res>  {
  factory $RpgProfileSnapshotCopyWith(RpgProfileSnapshot value, $Res Function(RpgProfileSnapshot) _then) = _$RpgProfileSnapshotCopyWithImpl;
@useResult
$Res call({
 int xp, int level, int currentLevelStartXp, int nextLevelXp, double levelProgress, String tierKey, String tierLabelFr, String athleteTitle, String archetypeTag, int overallRating, int frcStat, int endStat, int volStat, int regStat, int hypStat, int dotStat, double bestSquatKg, double bestBenchKg, double bestDeadliftKg, double dotsScore, bool isEstimatedDots, Map<String, int> muscleXp, Map<String, int> muscleLevels, List<MuscleSkillNode> skillTree, List<RpgQuest> quests
});




}
/// @nodoc
class _$RpgProfileSnapshotCopyWithImpl<$Res>
    implements $RpgProfileSnapshotCopyWith<$Res> {
  _$RpgProfileSnapshotCopyWithImpl(this._self, this._then);

  final RpgProfileSnapshot _self;
  final $Res Function(RpgProfileSnapshot) _then;

/// Create a copy of RpgProfileSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? xp = null,Object? level = null,Object? currentLevelStartXp = null,Object? nextLevelXp = null,Object? levelProgress = null,Object? tierKey = null,Object? tierLabelFr = null,Object? athleteTitle = null,Object? archetypeTag = null,Object? overallRating = null,Object? frcStat = null,Object? endStat = null,Object? volStat = null,Object? regStat = null,Object? hypStat = null,Object? dotStat = null,Object? bestSquatKg = null,Object? bestBenchKg = null,Object? bestDeadliftKg = null,Object? dotsScore = null,Object? isEstimatedDots = null,Object? muscleXp = null,Object? muscleLevels = null,Object? skillTree = null,Object? quests = null,}) {
  return _then(RpgProfileSnapshot(
xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,currentLevelStartXp: null == currentLevelStartXp ? _self.currentLevelStartXp : currentLevelStartXp // ignore: cast_nullable_to_non_nullable
as int,nextLevelXp: null == nextLevelXp ? _self.nextLevelXp : nextLevelXp // ignore: cast_nullable_to_non_nullable
as int,levelProgress: null == levelProgress ? _self.levelProgress : levelProgress // ignore: cast_nullable_to_non_nullable
as double,tierKey: null == tierKey ? _self.tierKey : tierKey // ignore: cast_nullable_to_non_nullable
as String,tierLabelFr: null == tierLabelFr ? _self.tierLabelFr : tierLabelFr // ignore: cast_nullable_to_non_nullable
as String,athleteTitle: null == athleteTitle ? _self.athleteTitle : athleteTitle // ignore: cast_nullable_to_non_nullable
as String,archetypeTag: null == archetypeTag ? _self.archetypeTag : archetypeTag // ignore: cast_nullable_to_non_nullable
as String,overallRating: null == overallRating ? _self.overallRating : overallRating // ignore: cast_nullable_to_non_nullable
as int,frcStat: null == frcStat ? _self.frcStat : frcStat // ignore: cast_nullable_to_non_nullable
as int,endStat: null == endStat ? _self.endStat : endStat // ignore: cast_nullable_to_non_nullable
as int,volStat: null == volStat ? _self.volStat : volStat // ignore: cast_nullable_to_non_nullable
as int,regStat: null == regStat ? _self.regStat : regStat // ignore: cast_nullable_to_non_nullable
as int,hypStat: null == hypStat ? _self.hypStat : hypStat // ignore: cast_nullable_to_non_nullable
as int,dotStat: null == dotStat ? _self.dotStat : dotStat // ignore: cast_nullable_to_non_nullable
as int,bestSquatKg: null == bestSquatKg ? _self.bestSquatKg : bestSquatKg // ignore: cast_nullable_to_non_nullable
as double,bestBenchKg: null == bestBenchKg ? _self.bestBenchKg : bestBenchKg // ignore: cast_nullable_to_non_nullable
as double,bestDeadliftKg: null == bestDeadliftKg ? _self.bestDeadliftKg : bestDeadliftKg // ignore: cast_nullable_to_non_nullable
as double,dotsScore: null == dotsScore ? _self.dotsScore : dotsScore // ignore: cast_nullable_to_non_nullable
as double,isEstimatedDots: null == isEstimatedDots ? _self.isEstimatedDots : isEstimatedDots // ignore: cast_nullable_to_non_nullable
as bool,muscleXp: null == muscleXp ? _self.muscleXp : muscleXp // ignore: cast_nullable_to_non_nullable
as Map<String, int>,muscleLevels: null == muscleLevels ? _self.muscleLevels : muscleLevels // ignore: cast_nullable_to_non_nullable
as Map<String, int>,skillTree: null == skillTree ? _self.skillTree : skillTree // ignore: cast_nullable_to_non_nullable
as List<MuscleSkillNode>,quests: null == quests ? _self.quests : quests // ignore: cast_nullable_to_non_nullable
as List<RpgQuest>,
  ));
}

}


/// Adds pattern-matching-related methods to [RpgProfileSnapshot].
extension RpgProfileSnapshotPatterns on RpgProfileSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RpgProfileSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RpgProfileSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RpgProfileSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _RpgProfileSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RpgProfileSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _RpgProfileSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int xp,  int level,  int currentLevelStartXp,  int nextLevelXp,  double levelProgress,  String tierKey,  String tierLabelFr,  String athleteTitle,  String archetypeTag,  int overallRating,  int frcStat,  int endStat,  int volStat,  int regStat,  int hypStat,  int dotStat,  double bestSquatKg,  double bestBenchKg,  double bestDeadliftKg,  double dotsScore,  bool isEstimatedDots,  Map<String, int> muscleXp,  Map<String, int> muscleLevels,  List<MuscleSkillNode> skillTree,  List<RpgQuest> quests)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RpgProfileSnapshot() when $default != null:
return $default(_that.xp,_that.level,_that.currentLevelStartXp,_that.nextLevelXp,_that.levelProgress,_that.tierKey,_that.tierLabelFr,_that.athleteTitle,_that.archetypeTag,_that.overallRating,_that.frcStat,_that.endStat,_that.volStat,_that.regStat,_that.hypStat,_that.dotStat,_that.bestSquatKg,_that.bestBenchKg,_that.bestDeadliftKg,_that.dotsScore,_that.isEstimatedDots,_that.muscleXp,_that.muscleLevels,_that.skillTree,_that.quests);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int xp,  int level,  int currentLevelStartXp,  int nextLevelXp,  double levelProgress,  String tierKey,  String tierLabelFr,  String athleteTitle,  String archetypeTag,  int overallRating,  int frcStat,  int endStat,  int volStat,  int regStat,  int hypStat,  int dotStat,  double bestSquatKg,  double bestBenchKg,  double bestDeadliftKg,  double dotsScore,  bool isEstimatedDots,  Map<String, int> muscleXp,  Map<String, int> muscleLevels,  List<MuscleSkillNode> skillTree,  List<RpgQuest> quests)  $default,) {final _that = this;
switch (_that) {
case _RpgProfileSnapshot():
return $default(_that.xp,_that.level,_that.currentLevelStartXp,_that.nextLevelXp,_that.levelProgress,_that.tierKey,_that.tierLabelFr,_that.athleteTitle,_that.archetypeTag,_that.overallRating,_that.frcStat,_that.endStat,_that.volStat,_that.regStat,_that.hypStat,_that.dotStat,_that.bestSquatKg,_that.bestBenchKg,_that.bestDeadliftKg,_that.dotsScore,_that.isEstimatedDots,_that.muscleXp,_that.muscleLevels,_that.skillTree,_that.quests);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int xp,  int level,  int currentLevelStartXp,  int nextLevelXp,  double levelProgress,  String tierKey,  String tierLabelFr,  String athleteTitle,  String archetypeTag,  int overallRating,  int frcStat,  int endStat,  int volStat,  int regStat,  int hypStat,  int dotStat,  double bestSquatKg,  double bestBenchKg,  double bestDeadliftKg,  double dotsScore,  bool isEstimatedDots,  Map<String, int> muscleXp,  Map<String, int> muscleLevels,  List<MuscleSkillNode> skillTree,  List<RpgQuest> quests)?  $default,) {final _that = this;
switch (_that) {
case _RpgProfileSnapshot() when $default != null:
return $default(_that.xp,_that.level,_that.currentLevelStartXp,_that.nextLevelXp,_that.levelProgress,_that.tierKey,_that.tierLabelFr,_that.athleteTitle,_that.archetypeTag,_that.overallRating,_that.frcStat,_that.endStat,_that.volStat,_that.regStat,_that.hypStat,_that.dotStat,_that.bestSquatKg,_that.bestBenchKg,_that.bestDeadliftKg,_that.dotsScore,_that.isEstimatedDots,_that.muscleXp,_that.muscleLevels,_that.skillTree,_that.quests);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RpgProfileSnapshot implements RpgProfileSnapshot {
  const _RpgProfileSnapshot({this.xp = 0, this.level = 1, this.currentLevelStartXp = 0, this.nextLevelXp = 104, this.levelProgress = 0.0, this.tierKey = 'bronze', this.tierLabelFr = 'Bronze', this.athleteTitle = 'Recrue I', this.archetypeTag = 'PWR', this.overallRating = 1, this.frcStat = 1, this.endStat = 1, this.volStat = 1, this.regStat = 1, this.hypStat = 1, this.dotStat = 1, this.bestSquatKg = 0.0, this.bestBenchKg = 0.0, this.bestDeadliftKg = 0.0, this.dotsScore = 0.0, this.isEstimatedDots = true,  Map<String, int> muscleXp = const <String, int>{},  Map<String, int> muscleLevels = const <String, int>{},  List<MuscleSkillNode> skillTree = const <MuscleSkillNode>[],  List<RpgQuest> quests = const <RpgQuest>[]}): _muscleXp = muscleXp,_muscleLevels = muscleLevels,_skillTree = skillTree,_quests = quests;
  factory _RpgProfileSnapshot.fromJson(Map<String, dynamic> json) => _$RpgProfileSnapshotFromJson(json);

@override@JsonKey() final  int xp;
@override@JsonKey() final  int level;
@override@JsonKey() final  int currentLevelStartXp;
@override@JsonKey() final  int nextLevelXp;
@override@JsonKey() final  double levelProgress;
@override@JsonKey() final  String tierKey;
@override@JsonKey() final  String tierLabelFr;
@override@JsonKey() final  String athleteTitle;
@override@JsonKey() final  String archetypeTag;
@override@JsonKey() final  int overallRating;
@override@JsonKey() final  int frcStat;
@override@JsonKey() final  int endStat;
@override@JsonKey() final  int volStat;
@override@JsonKey() final  int regStat;
@override@JsonKey() final  int hypStat;
@override@JsonKey() final  int dotStat;
@override@JsonKey() final  double bestSquatKg;
@override@JsonKey() final  double bestBenchKg;
@override@JsonKey() final  double bestDeadliftKg;
@override@JsonKey() final  double dotsScore;
@override@JsonKey() final  bool isEstimatedDots;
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

 final  List<MuscleSkillNode> _skillTree;
@override@JsonKey() List<MuscleSkillNode> get skillTree {
  if (_skillTree is EqualUnmodifiableListView) return _skillTree;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skillTree);
}

 final  List<RpgQuest> _quests;
@override@JsonKey() List<RpgQuest> get quests {
  if (_quests is EqualUnmodifiableListView) return _quests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quests);
}


/// Create a copy of RpgProfileSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RpgProfileSnapshotCopyWith<_RpgProfileSnapshot> get copyWith => __$RpgProfileSnapshotCopyWithImpl<_RpgProfileSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RpgProfileSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RpgProfileSnapshot&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.level, level) || other.level == level)&&(identical(other.currentLevelStartXp, currentLevelStartXp) || other.currentLevelStartXp == currentLevelStartXp)&&(identical(other.nextLevelXp, nextLevelXp) || other.nextLevelXp == nextLevelXp)&&(identical(other.levelProgress, levelProgress) || other.levelProgress == levelProgress)&&(identical(other.tierKey, tierKey) || other.tierKey == tierKey)&&(identical(other.tierLabelFr, tierLabelFr) || other.tierLabelFr == tierLabelFr)&&(identical(other.athleteTitle, athleteTitle) || other.athleteTitle == athleteTitle)&&(identical(other.archetypeTag, archetypeTag) || other.archetypeTag == archetypeTag)&&(identical(other.overallRating, overallRating) || other.overallRating == overallRating)&&(identical(other.frcStat, frcStat) || other.frcStat == frcStat)&&(identical(other.endStat, endStat) || other.endStat == endStat)&&(identical(other.volStat, volStat) || other.volStat == volStat)&&(identical(other.regStat, regStat) || other.regStat == regStat)&&(identical(other.hypStat, hypStat) || other.hypStat == hypStat)&&(identical(other.dotStat, dotStat) || other.dotStat == dotStat)&&(identical(other.bestSquatKg, bestSquatKg) || other.bestSquatKg == bestSquatKg)&&(identical(other.bestBenchKg, bestBenchKg) || other.bestBenchKg == bestBenchKg)&&(identical(other.bestDeadliftKg, bestDeadliftKg) || other.bestDeadliftKg == bestDeadliftKg)&&(identical(other.dotsScore, dotsScore) || other.dotsScore == dotsScore)&&(identical(other.isEstimatedDots, isEstimatedDots) || other.isEstimatedDots == isEstimatedDots)&&const DeepCollectionEquality().equals(other.muscleXp, _muscleXp)&&const DeepCollectionEquality().equals(other.muscleLevels, _muscleLevels)&&const DeepCollectionEquality().equals(other.skillTree, _skillTree)&&const DeepCollectionEquality().equals(other.quests, _quests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,xp,level,currentLevelStartXp,nextLevelXp,levelProgress,tierKey,tierLabelFr,athleteTitle,archetypeTag,overallRating,frcStat,endStat,volStat,regStat,hypStat,dotStat,bestSquatKg,bestBenchKg,bestDeadliftKg,dotsScore,isEstimatedDots,const DeepCollectionEquality().hash(_muscleXp),const DeepCollectionEquality().hash(_muscleLevels),const DeepCollectionEquality().hash(_skillTree),const DeepCollectionEquality().hash(_quests)]);
}

@override
String toString() {
    return 'RpgProfileSnapshot(xp: $xp, level: $level, currentLevelStartXp: $currentLevelStartXp, nextLevelXp: $nextLevelXp, levelProgress: $levelProgress, tierKey: $tierKey, tierLabelFr: $tierLabelFr, athleteTitle: $athleteTitle, archetypeTag: $archetypeTag, overallRating: $overallRating, frcStat: $frcStat, endStat: $endStat, volStat: $volStat, regStat: $regStat, hypStat: $hypStat, dotStat: $dotStat, bestSquatKg: $bestSquatKg, bestBenchKg: $bestBenchKg, bestDeadliftKg: $bestDeadliftKg, dotsScore: $dotsScore, isEstimatedDots: $isEstimatedDots, muscleXp: $muscleXp, muscleLevels: $muscleLevels, skillTree: $skillTree, quests: $quests)';
}


}

/// @nodoc
abstract mixin class _$RpgProfileSnapshotCopyWith<$Res> implements $RpgProfileSnapshotCopyWith<$Res> {
  factory _$RpgProfileSnapshotCopyWith(_RpgProfileSnapshot value, $Res Function(_RpgProfileSnapshot) _then) = __$RpgProfileSnapshotCopyWithImpl;
@override @useResult
$Res call({
 int xp, int level, int currentLevelStartXp, int nextLevelXp, double levelProgress, String tierKey, String tierLabelFr, String athleteTitle, String archetypeTag, int overallRating, int frcStat, int endStat, int volStat, int regStat, int hypStat, int dotStat, double bestSquatKg, double bestBenchKg, double bestDeadliftKg, double dotsScore, bool isEstimatedDots, Map<String, int> muscleXp, Map<String, int> muscleLevels, List<MuscleSkillNode> skillTree, List<RpgQuest> quests
});




}
/// @nodoc
class __$RpgProfileSnapshotCopyWithImpl<$Res>
    implements _$RpgProfileSnapshotCopyWith<$Res> {
  __$RpgProfileSnapshotCopyWithImpl(this._self, this._then);

  final _RpgProfileSnapshot _self;
  final $Res Function(_RpgProfileSnapshot) _then;

/// Create a copy of RpgProfileSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? xp = null,Object? level = null,Object? currentLevelStartXp = null,Object? nextLevelXp = null,Object? levelProgress = null,Object? tierKey = null,Object? tierLabelFr = null,Object? athleteTitle = null,Object? archetypeTag = null,Object? overallRating = null,Object? frcStat = null,Object? endStat = null,Object? volStat = null,Object? regStat = null,Object? hypStat = null,Object? dotStat = null,Object? bestSquatKg = null,Object? bestBenchKg = null,Object? bestDeadliftKg = null,Object? dotsScore = null,Object? isEstimatedDots = null,Object? muscleXp = null,Object? muscleLevels = null,Object? skillTree = null,Object? quests = null,}) {
  return _then(_RpgProfileSnapshot(
xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,currentLevelStartXp: null == currentLevelStartXp ? _self.currentLevelStartXp : currentLevelStartXp // ignore: cast_nullable_to_non_nullable
as int,nextLevelXp: null == nextLevelXp ? _self.nextLevelXp : nextLevelXp // ignore: cast_nullable_to_non_nullable
as int,levelProgress: null == levelProgress ? _self.levelProgress : levelProgress // ignore: cast_nullable_to_non_nullable
as double,tierKey: null == tierKey ? _self.tierKey : tierKey // ignore: cast_nullable_to_non_nullable
as String,tierLabelFr: null == tierLabelFr ? _self.tierLabelFr : tierLabelFr // ignore: cast_nullable_to_non_nullable
as String,athleteTitle: null == athleteTitle ? _self.athleteTitle : athleteTitle // ignore: cast_nullable_to_non_nullable
as String,archetypeTag: null == archetypeTag ? _self.archetypeTag : archetypeTag // ignore: cast_nullable_to_non_nullable
as String,overallRating: null == overallRating ? _self.overallRating : overallRating // ignore: cast_nullable_to_non_nullable
as int,frcStat: null == frcStat ? _self.frcStat : frcStat // ignore: cast_nullable_to_non_nullable
as int,endStat: null == endStat ? _self.endStat : endStat // ignore: cast_nullable_to_non_nullable
as int,volStat: null == volStat ? _self.volStat : volStat // ignore: cast_nullable_to_non_nullable
as int,regStat: null == regStat ? _self.regStat : regStat // ignore: cast_nullable_to_non_nullable
as int,hypStat: null == hypStat ? _self.hypStat : hypStat // ignore: cast_nullable_to_non_nullable
as int,dotStat: null == dotStat ? _self.dotStat : dotStat // ignore: cast_nullable_to_non_nullable
as int,bestSquatKg: null == bestSquatKg ? _self.bestSquatKg : bestSquatKg // ignore: cast_nullable_to_non_nullable
as double,bestBenchKg: null == bestBenchKg ? _self.bestBenchKg : bestBenchKg // ignore: cast_nullable_to_non_nullable
as double,bestDeadliftKg: null == bestDeadliftKg ? _self.bestDeadliftKg : bestDeadliftKg // ignore: cast_nullable_to_non_nullable
as double,dotsScore: null == dotsScore ? _self.dotsScore : dotsScore // ignore: cast_nullable_to_non_nullable
as double,isEstimatedDots: null == isEstimatedDots ? _self.isEstimatedDots : isEstimatedDots // ignore: cast_nullable_to_non_nullable
as bool,muscleXp: null == muscleXp ? _self._muscleXp : muscleXp // ignore: cast_nullable_to_non_nullable
as Map<String, int>,muscleLevels: null == muscleLevels ? _self._muscleLevels : muscleLevels // ignore: cast_nullable_to_non_nullable
as Map<String, int>,skillTree: null == skillTree ? _self._skillTree : skillTree // ignore: cast_nullable_to_non_nullable
as List<MuscleSkillNode>,quests: null == quests ? _self._quests : quests // ignore: cast_nullable_to_non_nullable
as List<RpgQuest>,
  ));
}


}


/// @nodoc
mixin _$MuscleSkillNode {

 String get materialKey; String get labelFr; int get level; int get xp; String get tierKey; String get tierLabelFr; double get progress; String get nextMilestoneLabel;
/// Create a copy of MuscleSkillNode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MuscleSkillNodeCopyWith<MuscleSkillNode> get copyWith => _$MuscleSkillNodeCopyWithImpl<MuscleSkillNode>(this as MuscleSkillNode, _$identity);

  /// Serializes this MuscleSkillNode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MuscleSkillNode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MuscleSkillNode&&(identical(other.materialKey, _this.materialKey) || other.materialKey == _this.materialKey)&&(identical(other.labelFr, _this.labelFr) || other.labelFr == _this.labelFr)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.xp, _this.xp) || other.xp == _this.xp)&&(identical(other.tierKey, _this.tierKey) || other.tierKey == _this.tierKey)&&(identical(other.tierLabelFr, _this.tierLabelFr) || other.tierLabelFr == _this.tierLabelFr)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.nextMilestoneLabel, _this.nextMilestoneLabel) || other.nextMilestoneLabel == _this.nextMilestoneLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MuscleSkillNode;
  return Object.hash(runtimeType,_this.materialKey,_this.labelFr,_this.level,_this.xp,_this.tierKey,_this.tierLabelFr,_this.progress,_this.nextMilestoneLabel);
}

@override
String toString() {
  final _this = this as MuscleSkillNode;
  return 'MuscleSkillNode(materialKey: ${_this.materialKey}, labelFr: ${_this.labelFr}, level: ${_this.level}, xp: ${_this.xp}, tierKey: ${_this.tierKey}, tierLabelFr: ${_this.tierLabelFr}, progress: ${_this.progress}, nextMilestoneLabel: ${_this.nextMilestoneLabel})';
}


}

/// @nodoc
abstract mixin class $MuscleSkillNodeCopyWith<$Res>  {
  factory $MuscleSkillNodeCopyWith(MuscleSkillNode value, $Res Function(MuscleSkillNode) _then) = _$MuscleSkillNodeCopyWithImpl;
@useResult
$Res call({
 String materialKey, String labelFr, int level, int xp, String tierKey, String tierLabelFr, double progress, String nextMilestoneLabel
});




}
/// @nodoc
class _$MuscleSkillNodeCopyWithImpl<$Res>
    implements $MuscleSkillNodeCopyWith<$Res> {
  _$MuscleSkillNodeCopyWithImpl(this._self, this._then);

  final MuscleSkillNode _self;
  final $Res Function(MuscleSkillNode) _then;

/// Create a copy of MuscleSkillNode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? materialKey = null,Object? labelFr = null,Object? level = null,Object? xp = null,Object? tierKey = null,Object? tierLabelFr = null,Object? progress = null,Object? nextMilestoneLabel = null,}) {
  return _then(MuscleSkillNode(
materialKey: null == materialKey ? _self.materialKey : materialKey // ignore: cast_nullable_to_non_nullable
as String,labelFr: null == labelFr ? _self.labelFr : labelFr // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,tierKey: null == tierKey ? _self.tierKey : tierKey // ignore: cast_nullable_to_non_nullable
as String,tierLabelFr: null == tierLabelFr ? _self.tierLabelFr : tierLabelFr // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,nextMilestoneLabel: null == nextMilestoneLabel ? _self.nextMilestoneLabel : nextMilestoneLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MuscleSkillNode].
extension MuscleSkillNodePatterns on MuscleSkillNode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MuscleSkillNode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MuscleSkillNode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MuscleSkillNode value)  $default,){
final _that = this;
switch (_that) {
case _MuscleSkillNode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MuscleSkillNode value)?  $default,){
final _that = this;
switch (_that) {
case _MuscleSkillNode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String materialKey,  String labelFr,  int level,  int xp,  String tierKey,  String tierLabelFr,  double progress,  String nextMilestoneLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MuscleSkillNode() when $default != null:
return $default(_that.materialKey,_that.labelFr,_that.level,_that.xp,_that.tierKey,_that.tierLabelFr,_that.progress,_that.nextMilestoneLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String materialKey,  String labelFr,  int level,  int xp,  String tierKey,  String tierLabelFr,  double progress,  String nextMilestoneLabel)  $default,) {final _that = this;
switch (_that) {
case _MuscleSkillNode():
return $default(_that.materialKey,_that.labelFr,_that.level,_that.xp,_that.tierKey,_that.tierLabelFr,_that.progress,_that.nextMilestoneLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String materialKey,  String labelFr,  int level,  int xp,  String tierKey,  String tierLabelFr,  double progress,  String nextMilestoneLabel)?  $default,) {final _that = this;
switch (_that) {
case _MuscleSkillNode() when $default != null:
return $default(_that.materialKey,_that.labelFr,_that.level,_that.xp,_that.tierKey,_that.tierLabelFr,_that.progress,_that.nextMilestoneLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MuscleSkillNode implements MuscleSkillNode {
  const _MuscleSkillNode({required this.materialKey, required this.labelFr, required this.level, required this.xp, required this.tierKey, required this.tierLabelFr, required this.progress, required this.nextMilestoneLabel});
  factory _MuscleSkillNode.fromJson(Map<String, dynamic> json) => _$MuscleSkillNodeFromJson(json);

@override final  String materialKey;
@override final  String labelFr;
@override final  int level;
@override final  int xp;
@override final  String tierKey;
@override final  String tierLabelFr;
@override final  double progress;
@override final  String nextMilestoneLabel;

/// Create a copy of MuscleSkillNode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MuscleSkillNodeCopyWith<_MuscleSkillNode> get copyWith => __$MuscleSkillNodeCopyWithImpl<_MuscleSkillNode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MuscleSkillNodeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MuscleSkillNode&&(identical(other.materialKey, materialKey) || other.materialKey == materialKey)&&(identical(other.labelFr, labelFr) || other.labelFr == labelFr)&&(identical(other.level, level) || other.level == level)&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.tierKey, tierKey) || other.tierKey == tierKey)&&(identical(other.tierLabelFr, tierLabelFr) || other.tierLabelFr == tierLabelFr)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.nextMilestoneLabel, nextMilestoneLabel) || other.nextMilestoneLabel == nextMilestoneLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,materialKey,labelFr,level,xp,tierKey,tierLabelFr,progress,nextMilestoneLabel);
}

@override
String toString() {
    return 'MuscleSkillNode(materialKey: $materialKey, labelFr: $labelFr, level: $level, xp: $xp, tierKey: $tierKey, tierLabelFr: $tierLabelFr, progress: $progress, nextMilestoneLabel: $nextMilestoneLabel)';
}


}

/// @nodoc
abstract mixin class _$MuscleSkillNodeCopyWith<$Res> implements $MuscleSkillNodeCopyWith<$Res> {
  factory _$MuscleSkillNodeCopyWith(_MuscleSkillNode value, $Res Function(_MuscleSkillNode) _then) = __$MuscleSkillNodeCopyWithImpl;
@override @useResult
$Res call({
 String materialKey, String labelFr, int level, int xp, String tierKey, String tierLabelFr, double progress, String nextMilestoneLabel
});




}
/// @nodoc
class __$MuscleSkillNodeCopyWithImpl<$Res>
    implements _$MuscleSkillNodeCopyWith<$Res> {
  __$MuscleSkillNodeCopyWithImpl(this._self, this._then);

  final _MuscleSkillNode _self;
  final $Res Function(_MuscleSkillNode) _then;

/// Create a copy of MuscleSkillNode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? materialKey = null,Object? labelFr = null,Object? level = null,Object? xp = null,Object? tierKey = null,Object? tierLabelFr = null,Object? progress = null,Object? nextMilestoneLabel = null,}) {
  return _then(_MuscleSkillNode(
materialKey: null == materialKey ? _self.materialKey : materialKey // ignore: cast_nullable_to_non_nullable
as String,labelFr: null == labelFr ? _self.labelFr : labelFr // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,tierKey: null == tierKey ? _self.tierKey : tierKey // ignore: cast_nullable_to_non_nullable
as String,tierLabelFr: null == tierLabelFr ? _self.tierLabelFr : tierLabelFr // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,nextMilestoneLabel: null == nextMilestoneLabel ? _self.nextMilestoneLabel : nextMilestoneLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DetectedPr {

 String get exerciseId; String get exerciseName; double get weightKg; int get reps; double get previousE1RmKg; double get newE1RmKg; String? get big3Category;
/// Create a copy of DetectedPr
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DetectedPrCopyWith<DetectedPr> get copyWith => _$DetectedPrCopyWithImpl<DetectedPr>(this as DetectedPr, _$identity);

  /// Serializes this DetectedPr to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DetectedPr;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DetectedPr&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&(identical(other.exerciseName, _this.exerciseName) || other.exerciseName == _this.exerciseName)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.previousE1RmKg, _this.previousE1RmKg) || other.previousE1RmKg == _this.previousE1RmKg)&&(identical(other.newE1RmKg, _this.newE1RmKg) || other.newE1RmKg == _this.newE1RmKg)&&(identical(other.big3Category, _this.big3Category) || other.big3Category == _this.big3Category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DetectedPr;
  return Object.hash(runtimeType,_this.exerciseId,_this.exerciseName,_this.weightKg,_this.reps,_this.previousE1RmKg,_this.newE1RmKg,_this.big3Category);
}

@override
String toString() {
  final _this = this as DetectedPr;
  return 'DetectedPr(exerciseId: ${_this.exerciseId}, exerciseName: ${_this.exerciseName}, weightKg: ${_this.weightKg}, reps: ${_this.reps}, previousE1RmKg: ${_this.previousE1RmKg}, newE1RmKg: ${_this.newE1RmKg}, big3Category: ${_this.big3Category})';
}


}

/// @nodoc
abstract mixin class $DetectedPrCopyWith<$Res>  {
  factory $DetectedPrCopyWith(DetectedPr value, $Res Function(DetectedPr) _then) = _$DetectedPrCopyWithImpl;
@useResult
$Res call({
 String exerciseId, String exerciseName, double weightKg, int reps, double previousE1RmKg, double newE1RmKg, String? big3Category
});




}
/// @nodoc
class _$DetectedPrCopyWithImpl<$Res>
    implements $DetectedPrCopyWith<$Res> {
  _$DetectedPrCopyWithImpl(this._self, this._then);

  final DetectedPr _self;
  final $Res Function(DetectedPr) _then;

/// Create a copy of DetectedPr
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exerciseId = null,Object? exerciseName = null,Object? weightKg = null,Object? reps = null,Object? previousE1RmKg = null,Object? newE1RmKg = null,Object? big3Category = freezed,}) {
  return _then(DetectedPr(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,exerciseName: null == exerciseName ? _self.exerciseName : exerciseName // ignore: cast_nullable_to_non_nullable
as String,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,previousE1RmKg: null == previousE1RmKg ? _self.previousE1RmKg : previousE1RmKg // ignore: cast_nullable_to_non_nullable
as double,newE1RmKg: null == newE1RmKg ? _self.newE1RmKg : newE1RmKg // ignore: cast_nullable_to_non_nullable
as double,big3Category: freezed == big3Category ? _self.big3Category : big3Category // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DetectedPr].
extension DetectedPrPatterns on DetectedPr {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DetectedPr value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DetectedPr() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DetectedPr value)  $default,){
final _that = this;
switch (_that) {
case _DetectedPr():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DetectedPr value)?  $default,){
final _that = this;
switch (_that) {
case _DetectedPr() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String exerciseId,  String exerciseName,  double weightKg,  int reps,  double previousE1RmKg,  double newE1RmKg,  String? big3Category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DetectedPr() when $default != null:
return $default(_that.exerciseId,_that.exerciseName,_that.weightKg,_that.reps,_that.previousE1RmKg,_that.newE1RmKg,_that.big3Category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String exerciseId,  String exerciseName,  double weightKg,  int reps,  double previousE1RmKg,  double newE1RmKg,  String? big3Category)  $default,) {final _that = this;
switch (_that) {
case _DetectedPr():
return $default(_that.exerciseId,_that.exerciseName,_that.weightKg,_that.reps,_that.previousE1RmKg,_that.newE1RmKg,_that.big3Category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String exerciseId,  String exerciseName,  double weightKg,  int reps,  double previousE1RmKg,  double newE1RmKg,  String? big3Category)?  $default,) {final _that = this;
switch (_that) {
case _DetectedPr() when $default != null:
return $default(_that.exerciseId,_that.exerciseName,_that.weightKg,_that.reps,_that.previousE1RmKg,_that.newE1RmKg,_that.big3Category);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DetectedPr implements DetectedPr {
  const _DetectedPr({required this.exerciseId, required this.exerciseName, required this.weightKg, required this.reps, required this.previousE1RmKg, required this.newE1RmKg, this.big3Category});
  factory _DetectedPr.fromJson(Map<String, dynamic> json) => _$DetectedPrFromJson(json);

@override final  String exerciseId;
@override final  String exerciseName;
@override final  double weightKg;
@override final  int reps;
@override final  double previousE1RmKg;
@override final  double newE1RmKg;
@override final  String? big3Category;

/// Create a copy of DetectedPr
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DetectedPrCopyWith<_DetectedPr> get copyWith => __$DetectedPrCopyWithImpl<_DetectedPr>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DetectedPrToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DetectedPr&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.exerciseName, exerciseName) || other.exerciseName == exerciseName)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.previousE1RmKg, previousE1RmKg) || other.previousE1RmKg == previousE1RmKg)&&(identical(other.newE1RmKg, newE1RmKg) || other.newE1RmKg == newE1RmKg)&&(identical(other.big3Category, big3Category) || other.big3Category == big3Category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,exerciseId,exerciseName,weightKg,reps,previousE1RmKg,newE1RmKg,big3Category);
}

@override
String toString() {
    return 'DetectedPr(exerciseId: $exerciseId, exerciseName: $exerciseName, weightKg: $weightKg, reps: $reps, previousE1RmKg: $previousE1RmKg, newE1RmKg: $newE1RmKg, big3Category: $big3Category)';
}


}

/// @nodoc
abstract mixin class _$DetectedPrCopyWith<$Res> implements $DetectedPrCopyWith<$Res> {
  factory _$DetectedPrCopyWith(_DetectedPr value, $Res Function(_DetectedPr) _then) = __$DetectedPrCopyWithImpl;
@override @useResult
$Res call({
 String exerciseId, String exerciseName, double weightKg, int reps, double previousE1RmKg, double newE1RmKg, String? big3Category
});




}
/// @nodoc
class __$DetectedPrCopyWithImpl<$Res>
    implements _$DetectedPrCopyWith<$Res> {
  __$DetectedPrCopyWithImpl(this._self, this._then);

  final _DetectedPr _self;
  final $Res Function(_DetectedPr) _then;

/// Create a copy of DetectedPr
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exerciseId = null,Object? exerciseName = null,Object? weightKg = null,Object? reps = null,Object? previousE1RmKg = null,Object? newE1RmKg = null,Object? big3Category = freezed,}) {
  return _then(_DetectedPr(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,exerciseName: null == exerciseName ? _self.exerciseName : exerciseName // ignore: cast_nullable_to_non_nullable
as String,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,previousE1RmKg: null == previousE1RmKg ? _self.previousE1RmKg : previousE1RmKg // ignore: cast_nullable_to_non_nullable
as double,newE1RmKg: null == newE1RmKg ? _self.newE1RmKg : newE1RmKg // ignore: cast_nullable_to_non_nullable
as double,big3Category: freezed == big3Category ? _self.big3Category : big3Category // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RpgQuest {

 String get id; String get title; String get description; String get scope; double get currentValue; double get targetValue; String get unitLabel; int get xpReward; bool get completed;
/// Create a copy of RpgQuest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RpgQuestCopyWith<RpgQuest> get copyWith => _$RpgQuestCopyWithImpl<RpgQuest>(this as RpgQuest, _$identity);

  /// Serializes this RpgQuest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RpgQuest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RpgQuest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.currentValue, _this.currentValue) || other.currentValue == _this.currentValue)&&(identical(other.targetValue, _this.targetValue) || other.targetValue == _this.targetValue)&&(identical(other.unitLabel, _this.unitLabel) || other.unitLabel == _this.unitLabel)&&(identical(other.xpReward, _this.xpReward) || other.xpReward == _this.xpReward)&&(identical(other.completed, _this.completed) || other.completed == _this.completed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RpgQuest;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.scope,_this.currentValue,_this.targetValue,_this.unitLabel,_this.xpReward,_this.completed);
}

@override
String toString() {
  final _this = this as RpgQuest;
  return 'RpgQuest(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, scope: ${_this.scope}, currentValue: ${_this.currentValue}, targetValue: ${_this.targetValue}, unitLabel: ${_this.unitLabel}, xpReward: ${_this.xpReward}, completed: ${_this.completed})';
}


}

/// @nodoc
abstract mixin class $RpgQuestCopyWith<$Res>  {
  factory $RpgQuestCopyWith(RpgQuest value, $Res Function(RpgQuest) _then) = _$RpgQuestCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, String scope, double currentValue, double targetValue, String unitLabel, int xpReward, bool completed
});




}
/// @nodoc
class _$RpgQuestCopyWithImpl<$Res>
    implements $RpgQuestCopyWith<$Res> {
  _$RpgQuestCopyWithImpl(this._self, this._then);

  final RpgQuest _self;
  final $Res Function(RpgQuest) _then;

/// Create a copy of RpgQuest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? scope = null,Object? currentValue = null,Object? targetValue = null,Object? unitLabel = null,Object? xpReward = null,Object? completed = null,}) {
  return _then(RpgQuest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String,currentValue: null == currentValue ? _self.currentValue : currentValue // ignore: cast_nullable_to_non_nullable
as double,targetValue: null == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as double,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,xpReward: null == xpReward ? _self.xpReward : xpReward // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RpgQuest].
extension RpgQuestPatterns on RpgQuest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RpgQuest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RpgQuest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RpgQuest value)  $default,){
final _that = this;
switch (_that) {
case _RpgQuest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RpgQuest value)?  $default,){
final _that = this;
switch (_that) {
case _RpgQuest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String scope,  double currentValue,  double targetValue,  String unitLabel,  int xpReward,  bool completed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RpgQuest() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.scope,_that.currentValue,_that.targetValue,_that.unitLabel,_that.xpReward,_that.completed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String scope,  double currentValue,  double targetValue,  String unitLabel,  int xpReward,  bool completed)  $default,) {final _that = this;
switch (_that) {
case _RpgQuest():
return $default(_that.id,_that.title,_that.description,_that.scope,_that.currentValue,_that.targetValue,_that.unitLabel,_that.xpReward,_that.completed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  String scope,  double currentValue,  double targetValue,  String unitLabel,  int xpReward,  bool completed)?  $default,) {final _that = this;
switch (_that) {
case _RpgQuest() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.scope,_that.currentValue,_that.targetValue,_that.unitLabel,_that.xpReward,_that.completed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RpgQuest implements RpgQuest {
  const _RpgQuest({required this.id, required this.title, required this.description, required this.scope, required this.currentValue, required this.targetValue, required this.unitLabel, required this.xpReward, this.completed = false});
  factory _RpgQuest.fromJson(Map<String, dynamic> json) => _$RpgQuestFromJson(json);

@override final  String id;
@override final  String title;
@override final  String description;
@override final  String scope;
@override final  double currentValue;
@override final  double targetValue;
@override final  String unitLabel;
@override final  int xpReward;
@override@JsonKey() final  bool completed;

/// Create a copy of RpgQuest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RpgQuestCopyWith<_RpgQuest> get copyWith => __$RpgQuestCopyWithImpl<_RpgQuest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RpgQuestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RpgQuest&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.currentValue, currentValue) || other.currentValue == currentValue)&&(identical(other.targetValue, targetValue) || other.targetValue == targetValue)&&(identical(other.unitLabel, unitLabel) || other.unitLabel == unitLabel)&&(identical(other.xpReward, xpReward) || other.xpReward == xpReward)&&(identical(other.completed, completed) || other.completed == completed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,scope,currentValue,targetValue,unitLabel,xpReward,completed);
}

@override
String toString() {
    return 'RpgQuest(id: $id, title: $title, description: $description, scope: $scope, currentValue: $currentValue, targetValue: $targetValue, unitLabel: $unitLabel, xpReward: $xpReward, completed: $completed)';
}


}

/// @nodoc
abstract mixin class _$RpgQuestCopyWith<$Res> implements $RpgQuestCopyWith<$Res> {
  factory _$RpgQuestCopyWith(_RpgQuest value, $Res Function(_RpgQuest) _then) = __$RpgQuestCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, String scope, double currentValue, double targetValue, String unitLabel, int xpReward, bool completed
});




}
/// @nodoc
class __$RpgQuestCopyWithImpl<$Res>
    implements _$RpgQuestCopyWith<$Res> {
  __$RpgQuestCopyWithImpl(this._self, this._then);

  final _RpgQuest _self;
  final $Res Function(_RpgQuest) _then;

/// Create a copy of RpgQuest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? scope = null,Object? currentValue = null,Object? targetValue = null,Object? unitLabel = null,Object? xpReward = null,Object? completed = null,}) {
  return _then(_RpgQuest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String,currentValue: null == currentValue ? _self.currentValue : currentValue // ignore: cast_nullable_to_non_nullable
as double,targetValue: null == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as double,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,xpReward: null == xpReward ? _self.xpReward : xpReward // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Guild {

 String get id; String get name; String get ownerUid; double get weeklyTargetKg; String get createdAt;
/// Create a copy of Guild
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuildCopyWith<Guild> get copyWith => _$GuildCopyWithImpl<Guild>(this as Guild, _$identity);

  /// Serializes this Guild to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Guild;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Guild&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ownerUid, _this.ownerUid) || other.ownerUid == _this.ownerUid)&&(identical(other.weeklyTargetKg, _this.weeklyTargetKg) || other.weeklyTargetKg == _this.weeklyTargetKg)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Guild;
  return Object.hash(runtimeType,_this.id,_this.name,_this.ownerUid,_this.weeklyTargetKg,_this.createdAt);
}

@override
String toString() {
  final _this = this as Guild;
  return 'Guild(id: ${_this.id}, name: ${_this.name}, ownerUid: ${_this.ownerUid}, weeklyTargetKg: ${_this.weeklyTargetKg}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $GuildCopyWith<$Res>  {
  factory $GuildCopyWith(Guild value, $Res Function(Guild) _then) = _$GuildCopyWithImpl;
@useResult
$Res call({
 String id, String name, String ownerUid, double weeklyTargetKg, String createdAt
});




}
/// @nodoc
class _$GuildCopyWithImpl<$Res>
    implements $GuildCopyWith<$Res> {
  _$GuildCopyWithImpl(this._self, this._then);

  final Guild _self;
  final $Res Function(Guild) _then;

/// Create a copy of Guild
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? ownerUid = null,Object? weeklyTargetKg = null,Object? createdAt = null,}) {
  return _then(Guild(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ownerUid: null == ownerUid ? _self.ownerUid : ownerUid // ignore: cast_nullable_to_non_nullable
as String,weeklyTargetKg: null == weeklyTargetKg ? _self.weeklyTargetKg : weeklyTargetKg // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Guild].
extension GuildPatterns on Guild {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Guild value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Guild() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Guild value)  $default,){
final _that = this;
switch (_that) {
case _Guild():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Guild value)?  $default,){
final _that = this;
switch (_that) {
case _Guild() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String ownerUid,  double weeklyTargetKg,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Guild() when $default != null:
return $default(_that.id,_that.name,_that.ownerUid,_that.weeklyTargetKg,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String ownerUid,  double weeklyTargetKg,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _Guild():
return $default(_that.id,_that.name,_that.ownerUid,_that.weeklyTargetKg,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String ownerUid,  double weeklyTargetKg,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Guild() when $default != null:
return $default(_that.id,_that.name,_that.ownerUid,_that.weeklyTargetKg,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Guild implements Guild {
  const _Guild({required this.id, required this.name, required this.ownerUid, this.weeklyTargetKg = 50000.0, required this.createdAt});
  factory _Guild.fromJson(Map<String, dynamic> json) => _$GuildFromJson(json);

@override final  String id;
@override final  String name;
@override final  String ownerUid;
@override@JsonKey() final  double weeklyTargetKg;
@override final  String createdAt;

/// Create a copy of Guild
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuildCopyWith<_Guild> get copyWith => __$GuildCopyWithImpl<_Guild>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuildToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Guild&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ownerUid, ownerUid) || other.ownerUid == ownerUid)&&(identical(other.weeklyTargetKg, weeklyTargetKg) || other.weeklyTargetKg == weeklyTargetKg)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,ownerUid,weeklyTargetKg,createdAt);
}

@override
String toString() {
    return 'Guild(id: $id, name: $name, ownerUid: $ownerUid, weeklyTargetKg: $weeklyTargetKg, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$GuildCopyWith<$Res> implements $GuildCopyWith<$Res> {
  factory _$GuildCopyWith(_Guild value, $Res Function(_Guild) _then) = __$GuildCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String ownerUid, double weeklyTargetKg, String createdAt
});




}
/// @nodoc
class __$GuildCopyWithImpl<$Res>
    implements _$GuildCopyWith<$Res> {
  __$GuildCopyWithImpl(this._self, this._then);

  final _Guild _self;
  final $Res Function(_Guild) _then;

/// Create a copy of Guild
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? ownerUid = null,Object? weeklyTargetKg = null,Object? createdAt = null,}) {
  return _then(_Guild(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ownerUid: null == ownerUid ? _self.ownerUid : ownerUid // ignore: cast_nullable_to_non_nullable
as String,weeklyTargetKg: null == weeklyTargetKg ? _self.weeklyTargetKg : weeklyTargetKg // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$GuildMemberSnapshot {

 String get uid; String get displayName; int get overallRating; double get dotsScore; double get squatKg; double get benchKg; double get deadliftKg; double get weeklyVolumeKg; String get weeklyVolumeWeekKey; bool get isAtGym; String? get gymStatusUpdatedAt; String? get inviteId; String get updatedAt;
/// Create a copy of GuildMemberSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuildMemberSnapshotCopyWith<GuildMemberSnapshot> get copyWith => _$GuildMemberSnapshotCopyWithImpl<GuildMemberSnapshot>(this as GuildMemberSnapshot, _$identity);

  /// Serializes this GuildMemberSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GuildMemberSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuildMemberSnapshot&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.overallRating, _this.overallRating) || other.overallRating == _this.overallRating)&&(identical(other.dotsScore, _this.dotsScore) || other.dotsScore == _this.dotsScore)&&(identical(other.squatKg, _this.squatKg) || other.squatKg == _this.squatKg)&&(identical(other.benchKg, _this.benchKg) || other.benchKg == _this.benchKg)&&(identical(other.deadliftKg, _this.deadliftKg) || other.deadliftKg == _this.deadliftKg)&&(identical(other.weeklyVolumeKg, _this.weeklyVolumeKg) || other.weeklyVolumeKg == _this.weeklyVolumeKg)&&(identical(other.weeklyVolumeWeekKey, _this.weeklyVolumeWeekKey) || other.weeklyVolumeWeekKey == _this.weeklyVolumeWeekKey)&&(identical(other.isAtGym, _this.isAtGym) || other.isAtGym == _this.isAtGym)&&(identical(other.gymStatusUpdatedAt, _this.gymStatusUpdatedAt) || other.gymStatusUpdatedAt == _this.gymStatusUpdatedAt)&&(identical(other.inviteId, _this.inviteId) || other.inviteId == _this.inviteId)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GuildMemberSnapshot;
  return Object.hash(runtimeType,_this.uid,_this.displayName,_this.overallRating,_this.dotsScore,_this.squatKg,_this.benchKg,_this.deadliftKg,_this.weeklyVolumeKg,_this.weeklyVolumeWeekKey,_this.isAtGym,_this.gymStatusUpdatedAt,_this.inviteId,_this.updatedAt);
}

@override
String toString() {
  final _this = this as GuildMemberSnapshot;
  return 'GuildMemberSnapshot(uid: ${_this.uid}, displayName: ${_this.displayName}, overallRating: ${_this.overallRating}, dotsScore: ${_this.dotsScore}, squatKg: ${_this.squatKg}, benchKg: ${_this.benchKg}, deadliftKg: ${_this.deadliftKg}, weeklyVolumeKg: ${_this.weeklyVolumeKg}, weeklyVolumeWeekKey: ${_this.weeklyVolumeWeekKey}, isAtGym: ${_this.isAtGym}, gymStatusUpdatedAt: ${_this.gymStatusUpdatedAt}, inviteId: ${_this.inviteId}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $GuildMemberSnapshotCopyWith<$Res>  {
  factory $GuildMemberSnapshotCopyWith(GuildMemberSnapshot value, $Res Function(GuildMemberSnapshot) _then) = _$GuildMemberSnapshotCopyWithImpl;
@useResult
$Res call({
 String uid, String displayName, int overallRating, double dotsScore, double squatKg, double benchKg, double deadliftKg, double weeklyVolumeKg, String weeklyVolumeWeekKey, bool isAtGym, String? gymStatusUpdatedAt, String? inviteId, String updatedAt
});




}
/// @nodoc
class _$GuildMemberSnapshotCopyWithImpl<$Res>
    implements $GuildMemberSnapshotCopyWith<$Res> {
  _$GuildMemberSnapshotCopyWithImpl(this._self, this._then);

  final GuildMemberSnapshot _self;
  final $Res Function(GuildMemberSnapshot) _then;

/// Create a copy of GuildMemberSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? displayName = null,Object? overallRating = null,Object? dotsScore = null,Object? squatKg = null,Object? benchKg = null,Object? deadliftKg = null,Object? weeklyVolumeKg = null,Object? weeklyVolumeWeekKey = null,Object? isAtGym = null,Object? gymStatusUpdatedAt = freezed,Object? inviteId = freezed,Object? updatedAt = null,}) {
  return _then(GuildMemberSnapshot(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,overallRating: null == overallRating ? _self.overallRating : overallRating // ignore: cast_nullable_to_non_nullable
as int,dotsScore: null == dotsScore ? _self.dotsScore : dotsScore // ignore: cast_nullable_to_non_nullable
as double,squatKg: null == squatKg ? _self.squatKg : squatKg // ignore: cast_nullable_to_non_nullable
as double,benchKg: null == benchKg ? _self.benchKg : benchKg // ignore: cast_nullable_to_non_nullable
as double,deadliftKg: null == deadliftKg ? _self.deadliftKg : deadliftKg // ignore: cast_nullable_to_non_nullable
as double,weeklyVolumeKg: null == weeklyVolumeKg ? _self.weeklyVolumeKg : weeklyVolumeKg // ignore: cast_nullable_to_non_nullable
as double,weeklyVolumeWeekKey: null == weeklyVolumeWeekKey ? _self.weeklyVolumeWeekKey : weeklyVolumeWeekKey // ignore: cast_nullable_to_non_nullable
as String,isAtGym: null == isAtGym ? _self.isAtGym : isAtGym // ignore: cast_nullable_to_non_nullable
as bool,gymStatusUpdatedAt: freezed == gymStatusUpdatedAt ? _self.gymStatusUpdatedAt : gymStatusUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,inviteId: freezed == inviteId ? _self.inviteId : inviteId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GuildMemberSnapshot].
extension GuildMemberSnapshotPatterns on GuildMemberSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuildMemberSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuildMemberSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuildMemberSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _GuildMemberSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuildMemberSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _GuildMemberSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String displayName,  int overallRating,  double dotsScore,  double squatKg,  double benchKg,  double deadliftKg,  double weeklyVolumeKg,  String weeklyVolumeWeekKey,  bool isAtGym,  String? gymStatusUpdatedAt,  String? inviteId,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuildMemberSnapshot() when $default != null:
return $default(_that.uid,_that.displayName,_that.overallRating,_that.dotsScore,_that.squatKg,_that.benchKg,_that.deadliftKg,_that.weeklyVolumeKg,_that.weeklyVolumeWeekKey,_that.isAtGym,_that.gymStatusUpdatedAt,_that.inviteId,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String displayName,  int overallRating,  double dotsScore,  double squatKg,  double benchKg,  double deadliftKg,  double weeklyVolumeKg,  String weeklyVolumeWeekKey,  bool isAtGym,  String? gymStatusUpdatedAt,  String? inviteId,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _GuildMemberSnapshot():
return $default(_that.uid,_that.displayName,_that.overallRating,_that.dotsScore,_that.squatKg,_that.benchKg,_that.deadliftKg,_that.weeklyVolumeKg,_that.weeklyVolumeWeekKey,_that.isAtGym,_that.gymStatusUpdatedAt,_that.inviteId,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String displayName,  int overallRating,  double dotsScore,  double squatKg,  double benchKg,  double deadliftKg,  double weeklyVolumeKg,  String weeklyVolumeWeekKey,  bool isAtGym,  String? gymStatusUpdatedAt,  String? inviteId,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _GuildMemberSnapshot() when $default != null:
return $default(_that.uid,_that.displayName,_that.overallRating,_that.dotsScore,_that.squatKg,_that.benchKg,_that.deadliftKg,_that.weeklyVolumeKg,_that.weeklyVolumeWeekKey,_that.isAtGym,_that.gymStatusUpdatedAt,_that.inviteId,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GuildMemberSnapshot implements GuildMemberSnapshot {
  const _GuildMemberSnapshot({required this.uid, required this.displayName, this.overallRating = 1, this.dotsScore = 0.0, this.squatKg = 0.0, this.benchKg = 0.0, this.deadliftKg = 0.0, this.weeklyVolumeKg = 0.0, this.weeklyVolumeWeekKey = '', this.isAtGym = false, this.gymStatusUpdatedAt, this.inviteId, required this.updatedAt});
  factory _GuildMemberSnapshot.fromJson(Map<String, dynamic> json) => _$GuildMemberSnapshotFromJson(json);

@override final  String uid;
@override final  String displayName;
@override@JsonKey() final  int overallRating;
@override@JsonKey() final  double dotsScore;
@override@JsonKey() final  double squatKg;
@override@JsonKey() final  double benchKg;
@override@JsonKey() final  double deadliftKg;
@override@JsonKey() final  double weeklyVolumeKg;
@override@JsonKey() final  String weeklyVolumeWeekKey;
@override@JsonKey() final  bool isAtGym;
@override final  String? gymStatusUpdatedAt;
@override final  String? inviteId;
@override final  String updatedAt;

/// Create a copy of GuildMemberSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuildMemberSnapshotCopyWith<_GuildMemberSnapshot> get copyWith => __$GuildMemberSnapshotCopyWithImpl<_GuildMemberSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuildMemberSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuildMemberSnapshot&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.overallRating, overallRating) || other.overallRating == overallRating)&&(identical(other.dotsScore, dotsScore) || other.dotsScore == dotsScore)&&(identical(other.squatKg, squatKg) || other.squatKg == squatKg)&&(identical(other.benchKg, benchKg) || other.benchKg == benchKg)&&(identical(other.deadliftKg, deadliftKg) || other.deadliftKg == deadliftKg)&&(identical(other.weeklyVolumeKg, weeklyVolumeKg) || other.weeklyVolumeKg == weeklyVolumeKg)&&(identical(other.weeklyVolumeWeekKey, weeklyVolumeWeekKey) || other.weeklyVolumeWeekKey == weeklyVolumeWeekKey)&&(identical(other.isAtGym, isAtGym) || other.isAtGym == isAtGym)&&(identical(other.gymStatusUpdatedAt, gymStatusUpdatedAt) || other.gymStatusUpdatedAt == gymStatusUpdatedAt)&&(identical(other.inviteId, inviteId) || other.inviteId == inviteId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,displayName,overallRating,dotsScore,squatKg,benchKg,deadliftKg,weeklyVolumeKg,weeklyVolumeWeekKey,isAtGym,gymStatusUpdatedAt,inviteId,updatedAt);
}

@override
String toString() {
    return 'GuildMemberSnapshot(uid: $uid, displayName: $displayName, overallRating: $overallRating, dotsScore: $dotsScore, squatKg: $squatKg, benchKg: $benchKg, deadliftKg: $deadliftKg, weeklyVolumeKg: $weeklyVolumeKg, weeklyVolumeWeekKey: $weeklyVolumeWeekKey, isAtGym: $isAtGym, gymStatusUpdatedAt: $gymStatusUpdatedAt, inviteId: $inviteId, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$GuildMemberSnapshotCopyWith<$Res> implements $GuildMemberSnapshotCopyWith<$Res> {
  factory _$GuildMemberSnapshotCopyWith(_GuildMemberSnapshot value, $Res Function(_GuildMemberSnapshot) _then) = __$GuildMemberSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String uid, String displayName, int overallRating, double dotsScore, double squatKg, double benchKg, double deadliftKg, double weeklyVolumeKg, String weeklyVolumeWeekKey, bool isAtGym, String? gymStatusUpdatedAt, String? inviteId, String updatedAt
});




}
/// @nodoc
class __$GuildMemberSnapshotCopyWithImpl<$Res>
    implements _$GuildMemberSnapshotCopyWith<$Res> {
  __$GuildMemberSnapshotCopyWithImpl(this._self, this._then);

  final _GuildMemberSnapshot _self;
  final $Res Function(_GuildMemberSnapshot) _then;

/// Create a copy of GuildMemberSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? displayName = null,Object? overallRating = null,Object? dotsScore = null,Object? squatKg = null,Object? benchKg = null,Object? deadliftKg = null,Object? weeklyVolumeKg = null,Object? weeklyVolumeWeekKey = null,Object? isAtGym = null,Object? gymStatusUpdatedAt = freezed,Object? inviteId = freezed,Object? updatedAt = null,}) {
  return _then(_GuildMemberSnapshot(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,overallRating: null == overallRating ? _self.overallRating : overallRating // ignore: cast_nullable_to_non_nullable
as int,dotsScore: null == dotsScore ? _self.dotsScore : dotsScore // ignore: cast_nullable_to_non_nullable
as double,squatKg: null == squatKg ? _self.squatKg : squatKg // ignore: cast_nullable_to_non_nullable
as double,benchKg: null == benchKg ? _self.benchKg : benchKg // ignore: cast_nullable_to_non_nullable
as double,deadliftKg: null == deadliftKg ? _self.deadliftKg : deadliftKg // ignore: cast_nullable_to_non_nullable
as double,weeklyVolumeKg: null == weeklyVolumeKg ? _self.weeklyVolumeKg : weeklyVolumeKg // ignore: cast_nullable_to_non_nullable
as double,weeklyVolumeWeekKey: null == weeklyVolumeWeekKey ? _self.weeklyVolumeWeekKey : weeklyVolumeWeekKey // ignore: cast_nullable_to_non_nullable
as String,isAtGym: null == isAtGym ? _self.isAtGym : isAtGym // ignore: cast_nullable_to_non_nullable
as bool,gymStatusUpdatedAt: freezed == gymStatusUpdatedAt ? _self.gymStatusUpdatedAt : gymStatusUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,inviteId: freezed == inviteId ? _self.inviteId : inviteId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$GuildInvite {

 String get token; String get guildId; String get expiresAt; String? get usedBy;
/// Create a copy of GuildInvite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuildInviteCopyWith<GuildInvite> get copyWith => _$GuildInviteCopyWithImpl<GuildInvite>(this as GuildInvite, _$identity);

  /// Serializes this GuildInvite to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GuildInvite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuildInvite&&(identical(other.token, _this.token) || other.token == _this.token)&&(identical(other.guildId, _this.guildId) || other.guildId == _this.guildId)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.usedBy, _this.usedBy) || other.usedBy == _this.usedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GuildInvite;
  return Object.hash(runtimeType,_this.token,_this.guildId,_this.expiresAt,_this.usedBy);
}

@override
String toString() {
  final _this = this as GuildInvite;
  return 'GuildInvite(token: ${_this.token}, guildId: ${_this.guildId}, expiresAt: ${_this.expiresAt}, usedBy: ${_this.usedBy})';
}


}

/// @nodoc
abstract mixin class $GuildInviteCopyWith<$Res>  {
  factory $GuildInviteCopyWith(GuildInvite value, $Res Function(GuildInvite) _then) = _$GuildInviteCopyWithImpl;
@useResult
$Res call({
 String token, String guildId, String expiresAt, String? usedBy
});




}
/// @nodoc
class _$GuildInviteCopyWithImpl<$Res>
    implements $GuildInviteCopyWith<$Res> {
  _$GuildInviteCopyWithImpl(this._self, this._then);

  final GuildInvite _self;
  final $Res Function(GuildInvite) _then;

/// Create a copy of GuildInvite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? token = null,Object? guildId = null,Object? expiresAt = null,Object? usedBy = freezed,}) {
  return _then(GuildInvite(
token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,guildId: null == guildId ? _self.guildId : guildId // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String,usedBy: freezed == usedBy ? _self.usedBy : usedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GuildInvite].
extension GuildInvitePatterns on GuildInvite {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuildInvite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuildInvite() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuildInvite value)  $default,){
final _that = this;
switch (_that) {
case _GuildInvite():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuildInvite value)?  $default,){
final _that = this;
switch (_that) {
case _GuildInvite() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String token,  String guildId,  String expiresAt,  String? usedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuildInvite() when $default != null:
return $default(_that.token,_that.guildId,_that.expiresAt,_that.usedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String token,  String guildId,  String expiresAt,  String? usedBy)  $default,) {final _that = this;
switch (_that) {
case _GuildInvite():
return $default(_that.token,_that.guildId,_that.expiresAt,_that.usedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String token,  String guildId,  String expiresAt,  String? usedBy)?  $default,) {final _that = this;
switch (_that) {
case _GuildInvite() when $default != null:
return $default(_that.token,_that.guildId,_that.expiresAt,_that.usedBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GuildInvite implements GuildInvite {
  const _GuildInvite({required this.token, required this.guildId, required this.expiresAt, this.usedBy});
  factory _GuildInvite.fromJson(Map<String, dynamic> json) => _$GuildInviteFromJson(json);

@override final  String token;
@override final  String guildId;
@override final  String expiresAt;
@override final  String? usedBy;

/// Create a copy of GuildInvite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuildInviteCopyWith<_GuildInvite> get copyWith => __$GuildInviteCopyWithImpl<_GuildInvite>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuildInviteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuildInvite&&(identical(other.token, token) || other.token == token)&&(identical(other.guildId, guildId) || other.guildId == guildId)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.usedBy, usedBy) || other.usedBy == usedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,token,guildId,expiresAt,usedBy);
}

@override
String toString() {
    return 'GuildInvite(token: $token, guildId: $guildId, expiresAt: $expiresAt, usedBy: $usedBy)';
}


}

/// @nodoc
abstract mixin class _$GuildInviteCopyWith<$Res> implements $GuildInviteCopyWith<$Res> {
  factory _$GuildInviteCopyWith(_GuildInvite value, $Res Function(_GuildInvite) _then) = __$GuildInviteCopyWithImpl;
@override @useResult
$Res call({
 String token, String guildId, String expiresAt, String? usedBy
});




}
/// @nodoc
class __$GuildInviteCopyWithImpl<$Res>
    implements _$GuildInviteCopyWith<$Res> {
  __$GuildInviteCopyWithImpl(this._self, this._then);

  final _GuildInvite _self;
  final $Res Function(_GuildInvite) _then;

/// Create a copy of GuildInvite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? token = null,Object? guildId = null,Object? expiresAt = null,Object? usedBy = freezed,}) {
  return _then(_GuildInvite(
token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,guildId: null == guildId ? _self.guildId : guildId // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String,usedBy: freezed == usedBy ? _self.usedBy : usedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ActivityFeedEvent {

 String get id; String get authorUid; String? get guildId; String get authorName; String get type; String get title; String get subtitle; String? get valueLabel; String get createdAt;
/// Create a copy of ActivityFeedEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityFeedEventCopyWith<ActivityFeedEvent> get copyWith => _$ActivityFeedEventCopyWithImpl<ActivityFeedEvent>(this as ActivityFeedEvent, _$identity);

  /// Serializes this ActivityFeedEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActivityFeedEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityFeedEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorUid, _this.authorUid) || other.authorUid == _this.authorUid)&&(identical(other.guildId, _this.guildId) || other.guildId == _this.guildId)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.valueLabel, _this.valueLabel) || other.valueLabel == _this.valueLabel)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActivityFeedEvent;
  return Object.hash(runtimeType,_this.id,_this.authorUid,_this.guildId,_this.authorName,_this.type,_this.title,_this.subtitle,_this.valueLabel,_this.createdAt);
}

@override
String toString() {
  final _this = this as ActivityFeedEvent;
  return 'ActivityFeedEvent(id: ${_this.id}, authorUid: ${_this.authorUid}, guildId: ${_this.guildId}, authorName: ${_this.authorName}, type: ${_this.type}, title: ${_this.title}, subtitle: ${_this.subtitle}, valueLabel: ${_this.valueLabel}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ActivityFeedEventCopyWith<$Res>  {
  factory $ActivityFeedEventCopyWith(ActivityFeedEvent value, $Res Function(ActivityFeedEvent) _then) = _$ActivityFeedEventCopyWithImpl;
@useResult
$Res call({
 String id, String authorUid, String? guildId, String authorName, String type, String title, String subtitle, String? valueLabel, String createdAt
});




}
/// @nodoc
class _$ActivityFeedEventCopyWithImpl<$Res>
    implements $ActivityFeedEventCopyWith<$Res> {
  _$ActivityFeedEventCopyWithImpl(this._self, this._then);

  final ActivityFeedEvent _self;
  final $Res Function(ActivityFeedEvent) _then;

/// Create a copy of ActivityFeedEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorUid = null,Object? guildId = freezed,Object? authorName = null,Object? type = null,Object? title = null,Object? subtitle = null,Object? valueLabel = freezed,Object? createdAt = null,}) {
  return _then(ActivityFeedEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorUid: null == authorUid ? _self.authorUid : authorUid // ignore: cast_nullable_to_non_nullable
as String,guildId: freezed == guildId ? _self.guildId : guildId // ignore: cast_nullable_to_non_nullable
as String?,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,valueLabel: freezed == valueLabel ? _self.valueLabel : valueLabel // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivityFeedEvent].
extension ActivityFeedEventPatterns on ActivityFeedEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityFeedEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityFeedEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityFeedEvent value)  $default,){
final _that = this;
switch (_that) {
case _ActivityFeedEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityFeedEvent value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityFeedEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorUid,  String? guildId,  String authorName,  String type,  String title,  String subtitle,  String? valueLabel,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityFeedEvent() when $default != null:
return $default(_that.id,_that.authorUid,_that.guildId,_that.authorName,_that.type,_that.title,_that.subtitle,_that.valueLabel,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorUid,  String? guildId,  String authorName,  String type,  String title,  String subtitle,  String? valueLabel,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _ActivityFeedEvent():
return $default(_that.id,_that.authorUid,_that.guildId,_that.authorName,_that.type,_that.title,_that.subtitle,_that.valueLabel,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorUid,  String? guildId,  String authorName,  String type,  String title,  String subtitle,  String? valueLabel,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ActivityFeedEvent() when $default != null:
return $default(_that.id,_that.authorUid,_that.guildId,_that.authorName,_that.type,_that.title,_that.subtitle,_that.valueLabel,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActivityFeedEvent implements ActivityFeedEvent {
  const _ActivityFeedEvent({required this.id, required this.authorUid, this.guildId, required this.authorName, required this.type, required this.title, required this.subtitle, this.valueLabel, required this.createdAt});
  factory _ActivityFeedEvent.fromJson(Map<String, dynamic> json) => _$ActivityFeedEventFromJson(json);

@override final  String id;
@override final  String authorUid;
@override final  String? guildId;
@override final  String authorName;
@override final  String type;
@override final  String title;
@override final  String subtitle;
@override final  String? valueLabel;
@override final  String createdAt;

/// Create a copy of ActivityFeedEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityFeedEventCopyWith<_ActivityFeedEvent> get copyWith => __$ActivityFeedEventCopyWithImpl<_ActivityFeedEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActivityFeedEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityFeedEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.authorUid, authorUid) || other.authorUid == authorUid)&&(identical(other.guildId, guildId) || other.guildId == guildId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.valueLabel, valueLabel) || other.valueLabel == valueLabel)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,authorUid,guildId,authorName,type,title,subtitle,valueLabel,createdAt);
}

@override
String toString() {
    return 'ActivityFeedEvent(id: $id, authorUid: $authorUid, guildId: $guildId, authorName: $authorName, type: $type, title: $title, subtitle: $subtitle, valueLabel: $valueLabel, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ActivityFeedEventCopyWith<$Res> implements $ActivityFeedEventCopyWith<$Res> {
  factory _$ActivityFeedEventCopyWith(_ActivityFeedEvent value, $Res Function(_ActivityFeedEvent) _then) = __$ActivityFeedEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorUid, String? guildId, String authorName, String type, String title, String subtitle, String? valueLabel, String createdAt
});




}
/// @nodoc
class __$ActivityFeedEventCopyWithImpl<$Res>
    implements _$ActivityFeedEventCopyWith<$Res> {
  __$ActivityFeedEventCopyWithImpl(this._self, this._then);

  final _ActivityFeedEvent _self;
  final $Res Function(_ActivityFeedEvent) _then;

/// Create a copy of ActivityFeedEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorUid = null,Object? guildId = freezed,Object? authorName = null,Object? type = null,Object? title = null,Object? subtitle = null,Object? valueLabel = freezed,Object? createdAt = null,}) {
  return _then(_ActivityFeedEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorUid: null == authorUid ? _self.authorUid : authorUid // ignore: cast_nullable_to_non_nullable
as String,guildId: freezed == guildId ? _self.guildId : guildId // ignore: cast_nullable_to_non_nullable
as String?,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,valueLabel: freezed == valueLabel ? _self.valueLabel : valueLabel // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$WorkoutCompletionResult {

 WorkoutSession get session; List<DetectedPr> get detectedPrs; int get xpGained; int get previousLevel; int get newLevel; bool get leveledUp; RpgProfileSnapshot? get updatedRpgSnapshot;
/// Create a copy of WorkoutCompletionResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutCompletionResultCopyWith<WorkoutCompletionResult> get copyWith => _$WorkoutCompletionResultCopyWithImpl<WorkoutCompletionResult>(this as WorkoutCompletionResult, _$identity);

  /// Serializes this WorkoutCompletionResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutCompletionResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutCompletionResult&&(identical(other.session, _this.session) || other.session == _this.session)&&const DeepCollectionEquality().equals(other.detectedPrs, _this.detectedPrs)&&(identical(other.xpGained, _this.xpGained) || other.xpGained == _this.xpGained)&&(identical(other.previousLevel, _this.previousLevel) || other.previousLevel == _this.previousLevel)&&(identical(other.newLevel, _this.newLevel) || other.newLevel == _this.newLevel)&&(identical(other.leveledUp, _this.leveledUp) || other.leveledUp == _this.leveledUp)&&(identical(other.updatedRpgSnapshot, _this.updatedRpgSnapshot) || other.updatedRpgSnapshot == _this.updatedRpgSnapshot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutCompletionResult;
  return Object.hash(runtimeType,_this.session,const DeepCollectionEquality().hash(_this.detectedPrs),_this.xpGained,_this.previousLevel,_this.newLevel,_this.leveledUp,_this.updatedRpgSnapshot);
}

@override
String toString() {
  final _this = this as WorkoutCompletionResult;
  return 'WorkoutCompletionResult(session: ${_this.session}, detectedPrs: ${_this.detectedPrs}, xpGained: ${_this.xpGained}, previousLevel: ${_this.previousLevel}, newLevel: ${_this.newLevel}, leveledUp: ${_this.leveledUp}, updatedRpgSnapshot: ${_this.updatedRpgSnapshot})';
}


}

/// @nodoc
abstract mixin class $WorkoutCompletionResultCopyWith<$Res>  {
  factory $WorkoutCompletionResultCopyWith(WorkoutCompletionResult value, $Res Function(WorkoutCompletionResult) _then) = _$WorkoutCompletionResultCopyWithImpl;
@useResult
$Res call({
 WorkoutSession session, List<DetectedPr> detectedPrs, int xpGained, int previousLevel, int newLevel, bool leveledUp, RpgProfileSnapshot? updatedRpgSnapshot
});


$WorkoutSessionCopyWith<$Res> get session;$RpgProfileSnapshotCopyWith<$Res>? get updatedRpgSnapshot;

}
/// @nodoc
class _$WorkoutCompletionResultCopyWithImpl<$Res>
    implements $WorkoutCompletionResultCopyWith<$Res> {
  _$WorkoutCompletionResultCopyWithImpl(this._self, this._then);

  final WorkoutCompletionResult _self;
  final $Res Function(WorkoutCompletionResult) _then;

/// Create a copy of WorkoutCompletionResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? session = null,Object? detectedPrs = null,Object? xpGained = null,Object? previousLevel = null,Object? newLevel = null,Object? leveledUp = null,Object? updatedRpgSnapshot = freezed,}) {
  return _then(WorkoutCompletionResult(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as WorkoutSession,detectedPrs: null == detectedPrs ? _self.detectedPrs : detectedPrs // ignore: cast_nullable_to_non_nullable
as List<DetectedPr>,xpGained: null == xpGained ? _self.xpGained : xpGained // ignore: cast_nullable_to_non_nullable
as int,previousLevel: null == previousLevel ? _self.previousLevel : previousLevel // ignore: cast_nullable_to_non_nullable
as int,newLevel: null == newLevel ? _self.newLevel : newLevel // ignore: cast_nullable_to_non_nullable
as int,leveledUp: null == leveledUp ? _self.leveledUp : leveledUp // ignore: cast_nullable_to_non_nullable
as bool,updatedRpgSnapshot: freezed == updatedRpgSnapshot ? _self.updatedRpgSnapshot : updatedRpgSnapshot // ignore: cast_nullable_to_non_nullable
as RpgProfileSnapshot?,
  ));
}
/// Create a copy of WorkoutCompletionResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkoutSessionCopyWith<$Res> get session {
  
  return $WorkoutSessionCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}/// Create a copy of WorkoutCompletionResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RpgProfileSnapshotCopyWith<$Res>? get updatedRpgSnapshot {
    if (_self.updatedRpgSnapshot == null) {
    return null;
  }

  return $RpgProfileSnapshotCopyWith<$Res>(_self.updatedRpgSnapshot!, (value) {
    return _then(_self.copyWith(updatedRpgSnapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorkoutCompletionResult].
extension WorkoutCompletionResultPatterns on WorkoutCompletionResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutCompletionResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutCompletionResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutCompletionResult value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutCompletionResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutCompletionResult value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutCompletionResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WorkoutSession session,  List<DetectedPr> detectedPrs,  int xpGained,  int previousLevel,  int newLevel,  bool leveledUp,  RpgProfileSnapshot? updatedRpgSnapshot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutCompletionResult() when $default != null:
return $default(_that.session,_that.detectedPrs,_that.xpGained,_that.previousLevel,_that.newLevel,_that.leveledUp,_that.updatedRpgSnapshot);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WorkoutSession session,  List<DetectedPr> detectedPrs,  int xpGained,  int previousLevel,  int newLevel,  bool leveledUp,  RpgProfileSnapshot? updatedRpgSnapshot)  $default,) {final _that = this;
switch (_that) {
case _WorkoutCompletionResult():
return $default(_that.session,_that.detectedPrs,_that.xpGained,_that.previousLevel,_that.newLevel,_that.leveledUp,_that.updatedRpgSnapshot);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WorkoutSession session,  List<DetectedPr> detectedPrs,  int xpGained,  int previousLevel,  int newLevel,  bool leveledUp,  RpgProfileSnapshot? updatedRpgSnapshot)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutCompletionResult() when $default != null:
return $default(_that.session,_that.detectedPrs,_that.xpGained,_that.previousLevel,_that.newLevel,_that.leveledUp,_that.updatedRpgSnapshot);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutCompletionResult implements WorkoutCompletionResult {
  const _WorkoutCompletionResult({required this.session,  List<DetectedPr> detectedPrs = const <DetectedPr>[], this.xpGained = 0, this.previousLevel = 1, this.newLevel = 1, this.leveledUp = false, this.updatedRpgSnapshot}): _detectedPrs = detectedPrs;
  factory _WorkoutCompletionResult.fromJson(Map<String, dynamic> json) => _$WorkoutCompletionResultFromJson(json);

@override final  WorkoutSession session;
 final  List<DetectedPr> _detectedPrs;
@override@JsonKey() List<DetectedPr> get detectedPrs {
  if (_detectedPrs is EqualUnmodifiableListView) return _detectedPrs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_detectedPrs);
}

@override@JsonKey() final  int xpGained;
@override@JsonKey() final  int previousLevel;
@override@JsonKey() final  int newLevel;
@override@JsonKey() final  bool leveledUp;
@override final  RpgProfileSnapshot? updatedRpgSnapshot;

/// Create a copy of WorkoutCompletionResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutCompletionResultCopyWith<_WorkoutCompletionResult> get copyWith => __$WorkoutCompletionResultCopyWithImpl<_WorkoutCompletionResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutCompletionResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutCompletionResult&&(identical(other.session, session) || other.session == session)&&const DeepCollectionEquality().equals(other.detectedPrs, _detectedPrs)&&(identical(other.xpGained, xpGained) || other.xpGained == xpGained)&&(identical(other.previousLevel, previousLevel) || other.previousLevel == previousLevel)&&(identical(other.newLevel, newLevel) || other.newLevel == newLevel)&&(identical(other.leveledUp, leveledUp) || other.leveledUp == leveledUp)&&(identical(other.updatedRpgSnapshot, updatedRpgSnapshot) || other.updatedRpgSnapshot == updatedRpgSnapshot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,session,const DeepCollectionEquality().hash(_detectedPrs),xpGained,previousLevel,newLevel,leveledUp,updatedRpgSnapshot);
}

@override
String toString() {
    return 'WorkoutCompletionResult(session: $session, detectedPrs: $detectedPrs, xpGained: $xpGained, previousLevel: $previousLevel, newLevel: $newLevel, leveledUp: $leveledUp, updatedRpgSnapshot: $updatedRpgSnapshot)';
}


}

/// @nodoc
abstract mixin class _$WorkoutCompletionResultCopyWith<$Res> implements $WorkoutCompletionResultCopyWith<$Res> {
  factory _$WorkoutCompletionResultCopyWith(_WorkoutCompletionResult value, $Res Function(_WorkoutCompletionResult) _then) = __$WorkoutCompletionResultCopyWithImpl;
@override @useResult
$Res call({
 WorkoutSession session, List<DetectedPr> detectedPrs, int xpGained, int previousLevel, int newLevel, bool leveledUp, RpgProfileSnapshot? updatedRpgSnapshot
});


@override $WorkoutSessionCopyWith<$Res> get session;@override $RpgProfileSnapshotCopyWith<$Res>? get updatedRpgSnapshot;

}
/// @nodoc
class __$WorkoutCompletionResultCopyWithImpl<$Res>
    implements _$WorkoutCompletionResultCopyWith<$Res> {
  __$WorkoutCompletionResultCopyWithImpl(this._self, this._then);

  final _WorkoutCompletionResult _self;
  final $Res Function(_WorkoutCompletionResult) _then;

/// Create a copy of WorkoutCompletionResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? session = null,Object? detectedPrs = null,Object? xpGained = null,Object? previousLevel = null,Object? newLevel = null,Object? leveledUp = null,Object? updatedRpgSnapshot = freezed,}) {
  return _then(_WorkoutCompletionResult(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as WorkoutSession,detectedPrs: null == detectedPrs ? _self._detectedPrs : detectedPrs // ignore: cast_nullable_to_non_nullable
as List<DetectedPr>,xpGained: null == xpGained ? _self.xpGained : xpGained // ignore: cast_nullable_to_non_nullable
as int,previousLevel: null == previousLevel ? _self.previousLevel : previousLevel // ignore: cast_nullable_to_non_nullable
as int,newLevel: null == newLevel ? _self.newLevel : newLevel // ignore: cast_nullable_to_non_nullable
as int,leveledUp: null == leveledUp ? _self.leveledUp : leveledUp // ignore: cast_nullable_to_non_nullable
as bool,updatedRpgSnapshot: freezed == updatedRpgSnapshot ? _self.updatedRpgSnapshot : updatedRpgSnapshot // ignore: cast_nullable_to_non_nullable
as RpgProfileSnapshot?,
  ));
}

/// Create a copy of WorkoutCompletionResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkoutSessionCopyWith<$Res> get session {
  
  return $WorkoutSessionCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}/// Create a copy of WorkoutCompletionResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RpgProfileSnapshotCopyWith<$Res>? get updatedRpgSnapshot {
    if (_self.updatedRpgSnapshot == null) {
    return null;
  }

  return $RpgProfileSnapshotCopyWith<$Res>(_self.updatedRpgSnapshot!, (value) {
    return _then(_self.copyWith(updatedRpgSnapshot: value));
  });
}
}

// dart format on
