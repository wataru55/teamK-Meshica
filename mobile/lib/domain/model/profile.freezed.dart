// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Profile {

 String get userId; String get name; OrganizationModel get organization; bool get isLoginUser; String? get bio; String? get avatarPath;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.organization, organization) || other.organization == organization)&&(identical(other.isLoginUser, isLoginUser) || other.isLoginUser == isLoginUser)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.avatarPath, avatarPath) || other.avatarPath == avatarPath));
}


@override
int get hashCode => Object.hash(runtimeType,userId,name,organization,isLoginUser,bio,avatarPath);

@override
String toString() {
  return 'Profile(userId: $userId, name: $name, organization: $organization, isLoginUser: $isLoginUser, bio: $bio, avatarPath: $avatarPath)';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String userId, String name, OrganizationModel organization, bool isLoginUser, String? bio, String? avatarPath
});


$OrganizationModelCopyWith<$Res> get organization;

}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? organization = null,Object? isLoginUser = null,Object? bio = freezed,Object? avatarPath = freezed,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,organization: null == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as OrganizationModel,isLoginUser: null == isLoginUser ? _self.isLoginUser : isLoginUser // ignore: cast_nullable_to_non_nullable
as bool,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,avatarPath: freezed == avatarPath ? _self.avatarPath : avatarPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrganizationModelCopyWith<$Res> get organization {
  
  return $OrganizationModelCopyWith<$Res>(_self.organization, (value) {
    return _then(_self.copyWith(organization: value));
  });
}
}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  OrganizationModel organization,  bool isLoginUser,  String? bio,  String? avatarPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.userId,_that.name,_that.organization,_that.isLoginUser,_that.bio,_that.avatarPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  OrganizationModel organization,  bool isLoginUser,  String? bio,  String? avatarPath)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.userId,_that.name,_that.organization,_that.isLoginUser,_that.bio,_that.avatarPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  OrganizationModel organization,  bool isLoginUser,  String? bio,  String? avatarPath)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.userId,_that.name,_that.organization,_that.isLoginUser,_that.bio,_that.avatarPath);case _:
  return null;

}
}

}

/// @nodoc


class _Profile extends Profile {
  const _Profile({required this.userId, required this.name, required this.organization, required this.isLoginUser, this.bio, this.avatarPath}): super._();
  

@override final  String userId;
@override final  String name;
@override final  OrganizationModel organization;
@override final  bool isLoginUser;
@override final  String? bio;
@override final  String? avatarPath;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.organization, organization) || other.organization == organization)&&(identical(other.isLoginUser, isLoginUser) || other.isLoginUser == isLoginUser)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.avatarPath, avatarPath) || other.avatarPath == avatarPath));
}


@override
int get hashCode => Object.hash(runtimeType,userId,name,organization,isLoginUser,bio,avatarPath);

@override
String toString() {
  return 'Profile(userId: $userId, name: $name, organization: $organization, isLoginUser: $isLoginUser, bio: $bio, avatarPath: $avatarPath)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, OrganizationModel organization, bool isLoginUser, String? bio, String? avatarPath
});


@override $OrganizationModelCopyWith<$Res> get organization;

}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? organization = null,Object? isLoginUser = null,Object? bio = freezed,Object? avatarPath = freezed,}) {
  return _then(_Profile(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,organization: null == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as OrganizationModel,isLoginUser: null == isLoginUser ? _self.isLoginUser : isLoginUser // ignore: cast_nullable_to_non_nullable
as bool,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,avatarPath: freezed == avatarPath ? _self.avatarPath : avatarPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrganizationModelCopyWith<$Res> get organization {
  
  return $OrganizationModelCopyWith<$Res>(_self.organization, (value) {
    return _then(_self.copyWith(organization: value));
  });
}
}

/// @nodoc
mixin _$ProfileUpdateInput {

 String? get name; String? get bio;
/// Create a copy of ProfileUpdateInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileUpdateInputCopyWith<ProfileUpdateInput> get copyWith => _$ProfileUpdateInputCopyWithImpl<ProfileUpdateInput>(this as ProfileUpdateInput, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileUpdateInput&&(identical(other.name, name) || other.name == name)&&(identical(other.bio, bio) || other.bio == bio));
}


@override
int get hashCode => Object.hash(runtimeType,name,bio);

@override
String toString() {
  return 'ProfileUpdateInput(name: $name, bio: $bio)';
}


}

/// @nodoc
abstract mixin class $ProfileUpdateInputCopyWith<$Res>  {
  factory $ProfileUpdateInputCopyWith(ProfileUpdateInput value, $Res Function(ProfileUpdateInput) _then) = _$ProfileUpdateInputCopyWithImpl;
@useResult
$Res call({
 String? name, String? bio
});




}
/// @nodoc
class _$ProfileUpdateInputCopyWithImpl<$Res>
    implements $ProfileUpdateInputCopyWith<$Res> {
  _$ProfileUpdateInputCopyWithImpl(this._self, this._then);

  final ProfileUpdateInput _self;
  final $Res Function(ProfileUpdateInput) _then;

/// Create a copy of ProfileUpdateInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? bio = freezed,}) {
  return _then(_self.copyWith(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileUpdateInput].
extension ProfileUpdateInputPatterns on ProfileUpdateInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileUpdateInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileUpdateInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileUpdateInput value)  $default,){
final _that = this;
switch (_that) {
case _ProfileUpdateInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileUpdateInput value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileUpdateInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? bio)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileUpdateInput() when $default != null:
return $default(_that.name,_that.bio);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? bio)  $default,) {final _that = this;
switch (_that) {
case _ProfileUpdateInput():
return $default(_that.name,_that.bio);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? bio)?  $default,) {final _that = this;
switch (_that) {
case _ProfileUpdateInput() when $default != null:
return $default(_that.name,_that.bio);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileUpdateInput extends ProfileUpdateInput {
  const _ProfileUpdateInput({this.name, this.bio}): super._();
  

@override final  String? name;
@override final  String? bio;

/// Create a copy of ProfileUpdateInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileUpdateInputCopyWith<_ProfileUpdateInput> get copyWith => __$ProfileUpdateInputCopyWithImpl<_ProfileUpdateInput>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileUpdateInput&&(identical(other.name, name) || other.name == name)&&(identical(other.bio, bio) || other.bio == bio));
}


@override
int get hashCode => Object.hash(runtimeType,name,bio);

@override
String toString() {
  return 'ProfileUpdateInput(name: $name, bio: $bio)';
}


}

/// @nodoc
abstract mixin class _$ProfileUpdateInputCopyWith<$Res> implements $ProfileUpdateInputCopyWith<$Res> {
  factory _$ProfileUpdateInputCopyWith(_ProfileUpdateInput value, $Res Function(_ProfileUpdateInput) _then) = __$ProfileUpdateInputCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? bio
});




}
/// @nodoc
class __$ProfileUpdateInputCopyWithImpl<$Res>
    implements _$ProfileUpdateInputCopyWith<$Res> {
  __$ProfileUpdateInputCopyWithImpl(this._self, this._then);

  final _ProfileUpdateInput _self;
  final $Res Function(_ProfileUpdateInput) _then;

/// Create a copy of ProfileUpdateInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? bio = freezed,}) {
  return _then(_ProfileUpdateInput(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
