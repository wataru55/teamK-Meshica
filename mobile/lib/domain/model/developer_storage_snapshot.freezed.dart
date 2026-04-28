// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'developer_storage_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeveloperStorageSnapshot {

 List<DeveloperPreferenceEntry> get preferences; List<DeveloperSecureStorageGroupStatus> get secureStorageGroups; bool get dummyToggleEnabled; String? get sessionUserId;
/// Create a copy of DeveloperStorageSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeveloperStorageSnapshotCopyWith<DeveloperStorageSnapshot> get copyWith => _$DeveloperStorageSnapshotCopyWithImpl<DeveloperStorageSnapshot>(this as DeveloperStorageSnapshot, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeveloperStorageSnapshot&&const DeepCollectionEquality().equals(other.preferences, preferences)&&const DeepCollectionEquality().equals(other.secureStorageGroups, secureStorageGroups)&&(identical(other.dummyToggleEnabled, dummyToggleEnabled) || other.dummyToggleEnabled == dummyToggleEnabled)&&(identical(other.sessionUserId, sessionUserId) || other.sessionUserId == sessionUserId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(preferences),const DeepCollectionEquality().hash(secureStorageGroups),dummyToggleEnabled,sessionUserId);

@override
String toString() {
  return 'DeveloperStorageSnapshot(preferences: $preferences, secureStorageGroups: $secureStorageGroups, dummyToggleEnabled: $dummyToggleEnabled, sessionUserId: $sessionUserId)';
}


}

/// @nodoc
abstract mixin class $DeveloperStorageSnapshotCopyWith<$Res>  {
  factory $DeveloperStorageSnapshotCopyWith(DeveloperStorageSnapshot value, $Res Function(DeveloperStorageSnapshot) _then) = _$DeveloperStorageSnapshotCopyWithImpl;
@useResult
$Res call({
 List<DeveloperPreferenceEntry> preferences, List<DeveloperSecureStorageGroupStatus> secureStorageGroups, bool dummyToggleEnabled, String? sessionUserId
});




}
/// @nodoc
class _$DeveloperStorageSnapshotCopyWithImpl<$Res>
    implements $DeveloperStorageSnapshotCopyWith<$Res> {
  _$DeveloperStorageSnapshotCopyWithImpl(this._self, this._then);

  final DeveloperStorageSnapshot _self;
  final $Res Function(DeveloperStorageSnapshot) _then;

/// Create a copy of DeveloperStorageSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? preferences = null,Object? secureStorageGroups = null,Object? dummyToggleEnabled = null,Object? sessionUserId = freezed,}) {
  return _then(_self.copyWith(
preferences: null == preferences ? _self.preferences : preferences // ignore: cast_nullable_to_non_nullable
as List<DeveloperPreferenceEntry>,secureStorageGroups: null == secureStorageGroups ? _self.secureStorageGroups : secureStorageGroups // ignore: cast_nullable_to_non_nullable
as List<DeveloperSecureStorageGroupStatus>,dummyToggleEnabled: null == dummyToggleEnabled ? _self.dummyToggleEnabled : dummyToggleEnabled // ignore: cast_nullable_to_non_nullable
as bool,sessionUserId: freezed == sessionUserId ? _self.sessionUserId : sessionUserId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeveloperStorageSnapshot].
extension DeveloperStorageSnapshotPatterns on DeveloperStorageSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeveloperStorageSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeveloperStorageSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeveloperStorageSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _DeveloperStorageSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeveloperStorageSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _DeveloperStorageSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DeveloperPreferenceEntry> preferences,  List<DeveloperSecureStorageGroupStatus> secureStorageGroups,  bool dummyToggleEnabled,  String? sessionUserId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeveloperStorageSnapshot() when $default != null:
return $default(_that.preferences,_that.secureStorageGroups,_that.dummyToggleEnabled,_that.sessionUserId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DeveloperPreferenceEntry> preferences,  List<DeveloperSecureStorageGroupStatus> secureStorageGroups,  bool dummyToggleEnabled,  String? sessionUserId)  $default,) {final _that = this;
switch (_that) {
case _DeveloperStorageSnapshot():
return $default(_that.preferences,_that.secureStorageGroups,_that.dummyToggleEnabled,_that.sessionUserId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DeveloperPreferenceEntry> preferences,  List<DeveloperSecureStorageGroupStatus> secureStorageGroups,  bool dummyToggleEnabled,  String? sessionUserId)?  $default,) {final _that = this;
switch (_that) {
case _DeveloperStorageSnapshot() when $default != null:
return $default(_that.preferences,_that.secureStorageGroups,_that.dummyToggleEnabled,_that.sessionUserId);case _:
  return null;

}
}

}

/// @nodoc


class _DeveloperStorageSnapshot extends DeveloperStorageSnapshot {
  const _DeveloperStorageSnapshot({required final  List<DeveloperPreferenceEntry> preferences, required final  List<DeveloperSecureStorageGroupStatus> secureStorageGroups, required this.dummyToggleEnabled, this.sessionUserId}): _preferences = preferences,_secureStorageGroups = secureStorageGroups,super._();
  

 final  List<DeveloperPreferenceEntry> _preferences;
@override List<DeveloperPreferenceEntry> get preferences {
  if (_preferences is EqualUnmodifiableListView) return _preferences;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_preferences);
}

 final  List<DeveloperSecureStorageGroupStatus> _secureStorageGroups;
@override List<DeveloperSecureStorageGroupStatus> get secureStorageGroups {
  if (_secureStorageGroups is EqualUnmodifiableListView) return _secureStorageGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_secureStorageGroups);
}

@override final  bool dummyToggleEnabled;
@override final  String? sessionUserId;

/// Create a copy of DeveloperStorageSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeveloperStorageSnapshotCopyWith<_DeveloperStorageSnapshot> get copyWith => __$DeveloperStorageSnapshotCopyWithImpl<_DeveloperStorageSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeveloperStorageSnapshot&&const DeepCollectionEquality().equals(other._preferences, _preferences)&&const DeepCollectionEquality().equals(other._secureStorageGroups, _secureStorageGroups)&&(identical(other.dummyToggleEnabled, dummyToggleEnabled) || other.dummyToggleEnabled == dummyToggleEnabled)&&(identical(other.sessionUserId, sessionUserId) || other.sessionUserId == sessionUserId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_preferences),const DeepCollectionEquality().hash(_secureStorageGroups),dummyToggleEnabled,sessionUserId);

@override
String toString() {
  return 'DeveloperStorageSnapshot(preferences: $preferences, secureStorageGroups: $secureStorageGroups, dummyToggleEnabled: $dummyToggleEnabled, sessionUserId: $sessionUserId)';
}


}

/// @nodoc
abstract mixin class _$DeveloperStorageSnapshotCopyWith<$Res> implements $DeveloperStorageSnapshotCopyWith<$Res> {
  factory _$DeveloperStorageSnapshotCopyWith(_DeveloperStorageSnapshot value, $Res Function(_DeveloperStorageSnapshot) _then) = __$DeveloperStorageSnapshotCopyWithImpl;
@override @useResult
$Res call({
 List<DeveloperPreferenceEntry> preferences, List<DeveloperSecureStorageGroupStatus> secureStorageGroups, bool dummyToggleEnabled, String? sessionUserId
});




}
/// @nodoc
class __$DeveloperStorageSnapshotCopyWithImpl<$Res>
    implements _$DeveloperStorageSnapshotCopyWith<$Res> {
  __$DeveloperStorageSnapshotCopyWithImpl(this._self, this._then);

  final _DeveloperStorageSnapshot _self;
  final $Res Function(_DeveloperStorageSnapshot) _then;

/// Create a copy of DeveloperStorageSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? preferences = null,Object? secureStorageGroups = null,Object? dummyToggleEnabled = null,Object? sessionUserId = freezed,}) {
  return _then(_DeveloperStorageSnapshot(
preferences: null == preferences ? _self._preferences : preferences // ignore: cast_nullable_to_non_nullable
as List<DeveloperPreferenceEntry>,secureStorageGroups: null == secureStorageGroups ? _self._secureStorageGroups : secureStorageGroups // ignore: cast_nullable_to_non_nullable
as List<DeveloperSecureStorageGroupStatus>,dummyToggleEnabled: null == dummyToggleEnabled ? _self.dummyToggleEnabled : dummyToggleEnabled // ignore: cast_nullable_to_non_nullable
as bool,sessionUserId: freezed == sessionUserId ? _self.sessionUserId : sessionUserId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$DeveloperPreferenceEntry {

 String get key; DeveloperPreferenceValueType get type; String get value;
/// Create a copy of DeveloperPreferenceEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeveloperPreferenceEntryCopyWith<DeveloperPreferenceEntry> get copyWith => _$DeveloperPreferenceEntryCopyWithImpl<DeveloperPreferenceEntry>(this as DeveloperPreferenceEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeveloperPreferenceEntry&&(identical(other.key, key) || other.key == key)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,key,type,value);

@override
String toString() {
  return 'DeveloperPreferenceEntry(key: $key, type: $type, value: $value)';
}


}

/// @nodoc
abstract mixin class $DeveloperPreferenceEntryCopyWith<$Res>  {
  factory $DeveloperPreferenceEntryCopyWith(DeveloperPreferenceEntry value, $Res Function(DeveloperPreferenceEntry) _then) = _$DeveloperPreferenceEntryCopyWithImpl;
@useResult
$Res call({
 String key, DeveloperPreferenceValueType type, String value
});




}
/// @nodoc
class _$DeveloperPreferenceEntryCopyWithImpl<$Res>
    implements $DeveloperPreferenceEntryCopyWith<$Res> {
  _$DeveloperPreferenceEntryCopyWithImpl(this._self, this._then);

  final DeveloperPreferenceEntry _self;
  final $Res Function(DeveloperPreferenceEntry) _then;

/// Create a copy of DeveloperPreferenceEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? type = null,Object? value = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DeveloperPreferenceValueType,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DeveloperPreferenceEntry].
extension DeveloperPreferenceEntryPatterns on DeveloperPreferenceEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeveloperPreferenceEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeveloperPreferenceEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeveloperPreferenceEntry value)  $default,){
final _that = this;
switch (_that) {
case _DeveloperPreferenceEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeveloperPreferenceEntry value)?  $default,){
final _that = this;
switch (_that) {
case _DeveloperPreferenceEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  DeveloperPreferenceValueType type,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeveloperPreferenceEntry() when $default != null:
return $default(_that.key,_that.type,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  DeveloperPreferenceValueType type,  String value)  $default,) {final _that = this;
switch (_that) {
case _DeveloperPreferenceEntry():
return $default(_that.key,_that.type,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  DeveloperPreferenceValueType type,  String value)?  $default,) {final _that = this;
switch (_that) {
case _DeveloperPreferenceEntry() when $default != null:
return $default(_that.key,_that.type,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _DeveloperPreferenceEntry implements DeveloperPreferenceEntry {
  const _DeveloperPreferenceEntry({required this.key, required this.type, required this.value});
  

@override final  String key;
@override final  DeveloperPreferenceValueType type;
@override final  String value;

/// Create a copy of DeveloperPreferenceEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeveloperPreferenceEntryCopyWith<_DeveloperPreferenceEntry> get copyWith => __$DeveloperPreferenceEntryCopyWithImpl<_DeveloperPreferenceEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeveloperPreferenceEntry&&(identical(other.key, key) || other.key == key)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,key,type,value);

@override
String toString() {
  return 'DeveloperPreferenceEntry(key: $key, type: $type, value: $value)';
}


}

/// @nodoc
abstract mixin class _$DeveloperPreferenceEntryCopyWith<$Res> implements $DeveloperPreferenceEntryCopyWith<$Res> {
  factory _$DeveloperPreferenceEntryCopyWith(_DeveloperPreferenceEntry value, $Res Function(_DeveloperPreferenceEntry) _then) = __$DeveloperPreferenceEntryCopyWithImpl;
@override @useResult
$Res call({
 String key, DeveloperPreferenceValueType type, String value
});




}
/// @nodoc
class __$DeveloperPreferenceEntryCopyWithImpl<$Res>
    implements _$DeveloperPreferenceEntryCopyWith<$Res> {
  __$DeveloperPreferenceEntryCopyWithImpl(this._self, this._then);

  final _DeveloperPreferenceEntry _self;
  final $Res Function(_DeveloperPreferenceEntry) _then;

/// Create a copy of DeveloperPreferenceEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? type = null,Object? value = null,}) {
  return _then(_DeveloperPreferenceEntry(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DeveloperPreferenceValueType,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$DeveloperSecureStorageGroupStatus {

 DeveloperSecureStorageGroup get group; DeveloperSecureStoragePresenceStatus get status; int get presentKeyCount; int get totalKeyCount;
/// Create a copy of DeveloperSecureStorageGroupStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeveloperSecureStorageGroupStatusCopyWith<DeveloperSecureStorageGroupStatus> get copyWith => _$DeveloperSecureStorageGroupStatusCopyWithImpl<DeveloperSecureStorageGroupStatus>(this as DeveloperSecureStorageGroupStatus, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeveloperSecureStorageGroupStatus&&(identical(other.group, group) || other.group == group)&&(identical(other.status, status) || other.status == status)&&(identical(other.presentKeyCount, presentKeyCount) || other.presentKeyCount == presentKeyCount)&&(identical(other.totalKeyCount, totalKeyCount) || other.totalKeyCount == totalKeyCount));
}


@override
int get hashCode => Object.hash(runtimeType,group,status,presentKeyCount,totalKeyCount);

@override
String toString() {
  return 'DeveloperSecureStorageGroupStatus(group: $group, status: $status, presentKeyCount: $presentKeyCount, totalKeyCount: $totalKeyCount)';
}


}

/// @nodoc
abstract mixin class $DeveloperSecureStorageGroupStatusCopyWith<$Res>  {
  factory $DeveloperSecureStorageGroupStatusCopyWith(DeveloperSecureStorageGroupStatus value, $Res Function(DeveloperSecureStorageGroupStatus) _then) = _$DeveloperSecureStorageGroupStatusCopyWithImpl;
@useResult
$Res call({
 DeveloperSecureStorageGroup group, DeveloperSecureStoragePresenceStatus status, int presentKeyCount, int totalKeyCount
});




}
/// @nodoc
class _$DeveloperSecureStorageGroupStatusCopyWithImpl<$Res>
    implements $DeveloperSecureStorageGroupStatusCopyWith<$Res> {
  _$DeveloperSecureStorageGroupStatusCopyWithImpl(this._self, this._then);

  final DeveloperSecureStorageGroupStatus _self;
  final $Res Function(DeveloperSecureStorageGroupStatus) _then;

/// Create a copy of DeveloperSecureStorageGroupStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? group = null,Object? status = null,Object? presentKeyCount = null,Object? totalKeyCount = null,}) {
  return _then(_self.copyWith(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as DeveloperSecureStorageGroup,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DeveloperSecureStoragePresenceStatus,presentKeyCount: null == presentKeyCount ? _self.presentKeyCount : presentKeyCount // ignore: cast_nullable_to_non_nullable
as int,totalKeyCount: null == totalKeyCount ? _self.totalKeyCount : totalKeyCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DeveloperSecureStorageGroupStatus].
extension DeveloperSecureStorageGroupStatusPatterns on DeveloperSecureStorageGroupStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeveloperSecureStorageGroupStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeveloperSecureStorageGroupStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeveloperSecureStorageGroupStatus value)  $default,){
final _that = this;
switch (_that) {
case _DeveloperSecureStorageGroupStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeveloperSecureStorageGroupStatus value)?  $default,){
final _that = this;
switch (_that) {
case _DeveloperSecureStorageGroupStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DeveloperSecureStorageGroup group,  DeveloperSecureStoragePresenceStatus status,  int presentKeyCount,  int totalKeyCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeveloperSecureStorageGroupStatus() when $default != null:
return $default(_that.group,_that.status,_that.presentKeyCount,_that.totalKeyCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DeveloperSecureStorageGroup group,  DeveloperSecureStoragePresenceStatus status,  int presentKeyCount,  int totalKeyCount)  $default,) {final _that = this;
switch (_that) {
case _DeveloperSecureStorageGroupStatus():
return $default(_that.group,_that.status,_that.presentKeyCount,_that.totalKeyCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DeveloperSecureStorageGroup group,  DeveloperSecureStoragePresenceStatus status,  int presentKeyCount,  int totalKeyCount)?  $default,) {final _that = this;
switch (_that) {
case _DeveloperSecureStorageGroupStatus() when $default != null:
return $default(_that.group,_that.status,_that.presentKeyCount,_that.totalKeyCount);case _:
  return null;

}
}

}

/// @nodoc


class _DeveloperSecureStorageGroupStatus implements DeveloperSecureStorageGroupStatus {
  const _DeveloperSecureStorageGroupStatus({required this.group, required this.status, required this.presentKeyCount, required this.totalKeyCount});
  

@override final  DeveloperSecureStorageGroup group;
@override final  DeveloperSecureStoragePresenceStatus status;
@override final  int presentKeyCount;
@override final  int totalKeyCount;

/// Create a copy of DeveloperSecureStorageGroupStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeveloperSecureStorageGroupStatusCopyWith<_DeveloperSecureStorageGroupStatus> get copyWith => __$DeveloperSecureStorageGroupStatusCopyWithImpl<_DeveloperSecureStorageGroupStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeveloperSecureStorageGroupStatus&&(identical(other.group, group) || other.group == group)&&(identical(other.status, status) || other.status == status)&&(identical(other.presentKeyCount, presentKeyCount) || other.presentKeyCount == presentKeyCount)&&(identical(other.totalKeyCount, totalKeyCount) || other.totalKeyCount == totalKeyCount));
}


@override
int get hashCode => Object.hash(runtimeType,group,status,presentKeyCount,totalKeyCount);

@override
String toString() {
  return 'DeveloperSecureStorageGroupStatus(group: $group, status: $status, presentKeyCount: $presentKeyCount, totalKeyCount: $totalKeyCount)';
}


}

/// @nodoc
abstract mixin class _$DeveloperSecureStorageGroupStatusCopyWith<$Res> implements $DeveloperSecureStorageGroupStatusCopyWith<$Res> {
  factory _$DeveloperSecureStorageGroupStatusCopyWith(_DeveloperSecureStorageGroupStatus value, $Res Function(_DeveloperSecureStorageGroupStatus) _then) = __$DeveloperSecureStorageGroupStatusCopyWithImpl;
@override @useResult
$Res call({
 DeveloperSecureStorageGroup group, DeveloperSecureStoragePresenceStatus status, int presentKeyCount, int totalKeyCount
});




}
/// @nodoc
class __$DeveloperSecureStorageGroupStatusCopyWithImpl<$Res>
    implements _$DeveloperSecureStorageGroupStatusCopyWith<$Res> {
  __$DeveloperSecureStorageGroupStatusCopyWithImpl(this._self, this._then);

  final _DeveloperSecureStorageGroupStatus _self;
  final $Res Function(_DeveloperSecureStorageGroupStatus) _then;

/// Create a copy of DeveloperSecureStorageGroupStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? group = null,Object? status = null,Object? presentKeyCount = null,Object? totalKeyCount = null,}) {
  return _then(_DeveloperSecureStorageGroupStatus(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as DeveloperSecureStorageGroup,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DeveloperSecureStoragePresenceStatus,presentKeyCount: null == presentKeyCount ? _self.presentKeyCount : presentKeyCount // ignore: cast_nullable_to_non_nullable
as int,totalKeyCount: null == totalKeyCount ? _self.totalKeyCount : totalKeyCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
