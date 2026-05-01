// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'image_upload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImageUploadCandidate {

 String get filePath; String get filename; String get contentType; int get sizeBytes;
/// Create a copy of ImageUploadCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageUploadCandidateCopyWith<ImageUploadCandidate> get copyWith => _$ImageUploadCandidateCopyWithImpl<ImageUploadCandidate>(this as ImageUploadCandidate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageUploadCandidate&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.filename, filename) || other.filename == filename)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes));
}


@override
int get hashCode => Object.hash(runtimeType,filePath,filename,contentType,sizeBytes);

@override
String toString() {
  return 'ImageUploadCandidate(filePath: $filePath, filename: $filename, contentType: $contentType, sizeBytes: $sizeBytes)';
}


}

/// @nodoc
abstract mixin class $ImageUploadCandidateCopyWith<$Res>  {
  factory $ImageUploadCandidateCopyWith(ImageUploadCandidate value, $Res Function(ImageUploadCandidate) _then) = _$ImageUploadCandidateCopyWithImpl;
@useResult
$Res call({
 String filePath, String filename, String contentType, int sizeBytes
});




}
/// @nodoc
class _$ImageUploadCandidateCopyWithImpl<$Res>
    implements $ImageUploadCandidateCopyWith<$Res> {
  _$ImageUploadCandidateCopyWithImpl(this._self, this._then);

  final ImageUploadCandidate _self;
  final $Res Function(ImageUploadCandidate) _then;

/// Create a copy of ImageUploadCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filePath = null,Object? filename = null,Object? contentType = null,Object? sizeBytes = null,}) {
  return _then(_self.copyWith(
filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageUploadCandidate].
extension ImageUploadCandidatePatterns on ImageUploadCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageUploadCandidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageUploadCandidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageUploadCandidate value)  $default,){
final _that = this;
switch (_that) {
case _ImageUploadCandidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageUploadCandidate value)?  $default,){
final _that = this;
switch (_that) {
case _ImageUploadCandidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String filePath,  String filename,  String contentType,  int sizeBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageUploadCandidate() when $default != null:
return $default(_that.filePath,_that.filename,_that.contentType,_that.sizeBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String filePath,  String filename,  String contentType,  int sizeBytes)  $default,) {final _that = this;
switch (_that) {
case _ImageUploadCandidate():
return $default(_that.filePath,_that.filename,_that.contentType,_that.sizeBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String filePath,  String filename,  String contentType,  int sizeBytes)?  $default,) {final _that = this;
switch (_that) {
case _ImageUploadCandidate() when $default != null:
return $default(_that.filePath,_that.filename,_that.contentType,_that.sizeBytes);case _:
  return null;

}
}

}

/// @nodoc


class _ImageUploadCandidate implements ImageUploadCandidate {
  const _ImageUploadCandidate({required this.filePath, required this.filename, required this.contentType, required this.sizeBytes});


@override final  String filePath;
@override final  String filename;
@override final  String contentType;
@override final  int sizeBytes;

/// Create a copy of ImageUploadCandidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageUploadCandidateCopyWith<_ImageUploadCandidate> get copyWith => __$ImageUploadCandidateCopyWithImpl<_ImageUploadCandidate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageUploadCandidate&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.filename, filename) || other.filename == filename)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes));
}


@override
int get hashCode => Object.hash(runtimeType,filePath,filename,contentType,sizeBytes);

@override
String toString() {
  return 'ImageUploadCandidate(filePath: $filePath, filename: $filename, contentType: $contentType, sizeBytes: $sizeBytes)';
}


}

/// @nodoc
abstract mixin class _$ImageUploadCandidateCopyWith<$Res> implements $ImageUploadCandidateCopyWith<$Res> {
  factory _$ImageUploadCandidateCopyWith(_ImageUploadCandidate value, $Res Function(_ImageUploadCandidate) _then) = __$ImageUploadCandidateCopyWithImpl;
@override @useResult
$Res call({
 String filePath, String filename, String contentType, int sizeBytes
});




}
/// @nodoc
class __$ImageUploadCandidateCopyWithImpl<$Res>
    implements _$ImageUploadCandidateCopyWith<$Res> {
  __$ImageUploadCandidateCopyWithImpl(this._self, this._then);

  final _ImageUploadCandidate _self;
  final $Res Function(_ImageUploadCandidate) _then;

/// Create a copy of ImageUploadCandidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filePath = null,Object? filename = null,Object? contentType = null,Object? sizeBytes = null,}) {
  return _then(_ImageUploadCandidate(
filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ImageUploadPresignedPost {

 Uri get presignedPostUrl; Map<String, String> get formFields; String get objectKey; DateTime get expiresAt; int get maxSizeBytes; String get allowedContentType;
/// Create a copy of ImageUploadPresignedPost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageUploadPresignedPostCopyWith<ImageUploadPresignedPost> get copyWith => _$ImageUploadPresignedPostCopyWithImpl<ImageUploadPresignedPost>(this as ImageUploadPresignedPost, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageUploadPresignedPost&&(identical(other.presignedPostUrl, presignedPostUrl) || other.presignedPostUrl == presignedPostUrl)&&const DeepCollectionEquality().equals(other.formFields, formFields)&&(identical(other.objectKey, objectKey) || other.objectKey == objectKey)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.maxSizeBytes, maxSizeBytes) || other.maxSizeBytes == maxSizeBytes)&&(identical(other.allowedContentType, allowedContentType) || other.allowedContentType == allowedContentType));
}


@override
int get hashCode => Object.hash(runtimeType,presignedPostUrl,const DeepCollectionEquality().hash(formFields),objectKey,expiresAt,maxSizeBytes,allowedContentType);

@override
String toString() {
  return 'ImageUploadPresignedPost(presignedPostUrl: $presignedPostUrl, formFields: $formFields, objectKey: $objectKey, expiresAt: $expiresAt, maxSizeBytes: $maxSizeBytes, allowedContentType: $allowedContentType)';
}


}

/// @nodoc
abstract mixin class $ImageUploadPresignedPostCopyWith<$Res>  {
  factory $ImageUploadPresignedPostCopyWith(ImageUploadPresignedPost value, $Res Function(ImageUploadPresignedPost) _then) = _$ImageUploadPresignedPostCopyWithImpl;
@useResult
$Res call({
 Uri presignedPostUrl, Map<String, String> formFields, String objectKey, DateTime expiresAt, int maxSizeBytes, String allowedContentType
});




}
/// @nodoc
class _$ImageUploadPresignedPostCopyWithImpl<$Res>
    implements $ImageUploadPresignedPostCopyWith<$Res> {
  _$ImageUploadPresignedPostCopyWithImpl(this._self, this._then);

  final ImageUploadPresignedPost _self;
  final $Res Function(ImageUploadPresignedPost) _then;

/// Create a copy of ImageUploadPresignedPost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? presignedPostUrl = null,Object? formFields = null,Object? objectKey = null,Object? expiresAt = null,Object? maxSizeBytes = null,Object? allowedContentType = null,}) {
  return _then(_self.copyWith(
presignedPostUrl: null == presignedPostUrl ? _self.presignedPostUrl : presignedPostUrl // ignore: cast_nullable_to_non_nullable
as Uri,formFields: null == formFields ? _self.formFields : formFields // ignore: cast_nullable_to_non_nullable
as Map<String, String>,objectKey: null == objectKey ? _self.objectKey : objectKey // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,maxSizeBytes: null == maxSizeBytes ? _self.maxSizeBytes : maxSizeBytes // ignore: cast_nullable_to_non_nullable
as int,allowedContentType: null == allowedContentType ? _self.allowedContentType : allowedContentType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageUploadPresignedPost].
extension ImageUploadPresignedPostPatterns on ImageUploadPresignedPost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageUploadPresignedPost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageUploadPresignedPost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageUploadPresignedPost value)  $default,){
final _that = this;
switch (_that) {
case _ImageUploadPresignedPost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageUploadPresignedPost value)?  $default,){
final _that = this;
switch (_that) {
case _ImageUploadPresignedPost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uri presignedPostUrl,  Map<String, String> formFields,  String objectKey,  DateTime expiresAt,  int maxSizeBytes,  String allowedContentType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageUploadPresignedPost() when $default != null:
return $default(_that.presignedPostUrl,_that.formFields,_that.objectKey,_that.expiresAt,_that.maxSizeBytes,_that.allowedContentType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uri presignedPostUrl,  Map<String, String> formFields,  String objectKey,  DateTime expiresAt,  int maxSizeBytes,  String allowedContentType)  $default,) {final _that = this;
switch (_that) {
case _ImageUploadPresignedPost():
return $default(_that.presignedPostUrl,_that.formFields,_that.objectKey,_that.expiresAt,_that.maxSizeBytes,_that.allowedContentType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uri presignedPostUrl,  Map<String, String> formFields,  String objectKey,  DateTime expiresAt,  int maxSizeBytes,  String allowedContentType)?  $default,) {final _that = this;
switch (_that) {
case _ImageUploadPresignedPost() when $default != null:
return $default(_that.presignedPostUrl,_that.formFields,_that.objectKey,_that.expiresAt,_that.maxSizeBytes,_that.allowedContentType);case _:
  return null;

}
}

}

/// @nodoc


class _ImageUploadPresignedPost implements ImageUploadPresignedPost {
  const _ImageUploadPresignedPost({required this.presignedPostUrl, required final  Map<String, String> formFields, required this.objectKey, required this.expiresAt, required this.maxSizeBytes, required this.allowedContentType}): _formFields = formFields;


@override final  Uri presignedPostUrl;
 final  Map<String, String> _formFields;
@override Map<String, String> get formFields {
  if (_formFields is EqualUnmodifiableMapView) return _formFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_formFields);
}

@override final  String objectKey;
@override final  DateTime expiresAt;
@override final  int maxSizeBytes;
@override final  String allowedContentType;

/// Create a copy of ImageUploadPresignedPost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageUploadPresignedPostCopyWith<_ImageUploadPresignedPost> get copyWith => __$ImageUploadPresignedPostCopyWithImpl<_ImageUploadPresignedPost>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageUploadPresignedPost&&(identical(other.presignedPostUrl, presignedPostUrl) || other.presignedPostUrl == presignedPostUrl)&&const DeepCollectionEquality().equals(other._formFields, _formFields)&&(identical(other.objectKey, objectKey) || other.objectKey == objectKey)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.maxSizeBytes, maxSizeBytes) || other.maxSizeBytes == maxSizeBytes)&&(identical(other.allowedContentType, allowedContentType) || other.allowedContentType == allowedContentType));
}


@override
int get hashCode => Object.hash(runtimeType,presignedPostUrl,const DeepCollectionEquality().hash(_formFields),objectKey,expiresAt,maxSizeBytes,allowedContentType);

@override
String toString() {
  return 'ImageUploadPresignedPost(presignedPostUrl: $presignedPostUrl, formFields: $formFields, objectKey: $objectKey, expiresAt: $expiresAt, maxSizeBytes: $maxSizeBytes, allowedContentType: $allowedContentType)';
}


}

/// @nodoc
abstract mixin class _$ImageUploadPresignedPostCopyWith<$Res> implements $ImageUploadPresignedPostCopyWith<$Res> {
  factory _$ImageUploadPresignedPostCopyWith(_ImageUploadPresignedPost value, $Res Function(_ImageUploadPresignedPost) _then) = __$ImageUploadPresignedPostCopyWithImpl;
@override @useResult
$Res call({
 Uri presignedPostUrl, Map<String, String> formFields, String objectKey, DateTime expiresAt, int maxSizeBytes, String allowedContentType
});




}
/// @nodoc
class __$ImageUploadPresignedPostCopyWithImpl<$Res>
    implements _$ImageUploadPresignedPostCopyWith<$Res> {
  __$ImageUploadPresignedPostCopyWithImpl(this._self, this._then);

  final _ImageUploadPresignedPost _self;
  final $Res Function(_ImageUploadPresignedPost) _then;

/// Create a copy of ImageUploadPresignedPost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? presignedPostUrl = null,Object? formFields = null,Object? objectKey = null,Object? expiresAt = null,Object? maxSizeBytes = null,Object? allowedContentType = null,}) {
  return _then(_ImageUploadPresignedPost(
presignedPostUrl: null == presignedPostUrl ? _self.presignedPostUrl : presignedPostUrl // ignore: cast_nullable_to_non_nullable
as Uri,formFields: null == formFields ? _self._formFields : formFields // ignore: cast_nullable_to_non_nullable
as Map<String, String>,objectKey: null == objectKey ? _self.objectKey : objectKey // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,maxSizeBytes: null == maxSizeBytes ? _self.maxSizeBytes : maxSizeBytes // ignore: cast_nullable_to_non_nullable
as int,allowedContentType: null == allowedContentType ? _self.allowedContentType : allowedContentType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ImageUploadProgress {

 int get sentBytes; int get totalBytes;
/// Create a copy of ImageUploadProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageUploadProgressCopyWith<ImageUploadProgress> get copyWith => _$ImageUploadProgressCopyWithImpl<ImageUploadProgress>(this as ImageUploadProgress, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageUploadProgress&&(identical(other.sentBytes, sentBytes) || other.sentBytes == sentBytes)&&(identical(other.totalBytes, totalBytes) || other.totalBytes == totalBytes));
}


@override
int get hashCode => Object.hash(runtimeType,sentBytes,totalBytes);

@override
String toString() {
  return 'ImageUploadProgress(sentBytes: $sentBytes, totalBytes: $totalBytes)';
}


}

/// @nodoc
abstract mixin class $ImageUploadProgressCopyWith<$Res>  {
  factory $ImageUploadProgressCopyWith(ImageUploadProgress value, $Res Function(ImageUploadProgress) _then) = _$ImageUploadProgressCopyWithImpl;
@useResult
$Res call({
 int sentBytes, int totalBytes
});




}
/// @nodoc
class _$ImageUploadProgressCopyWithImpl<$Res>
    implements $ImageUploadProgressCopyWith<$Res> {
  _$ImageUploadProgressCopyWithImpl(this._self, this._then);

  final ImageUploadProgress _self;
  final $Res Function(ImageUploadProgress) _then;

/// Create a copy of ImageUploadProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sentBytes = null,Object? totalBytes = null,}) {
  return _then(_self.copyWith(
sentBytes: null == sentBytes ? _self.sentBytes : sentBytes // ignore: cast_nullable_to_non_nullable
as int,totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageUploadProgress].
extension ImageUploadProgressPatterns on ImageUploadProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageUploadProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageUploadProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageUploadProgress value)  $default,){
final _that = this;
switch (_that) {
case _ImageUploadProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageUploadProgress value)?  $default,){
final _that = this;
switch (_that) {
case _ImageUploadProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int sentBytes,  int totalBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageUploadProgress() when $default != null:
return $default(_that.sentBytes,_that.totalBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int sentBytes,  int totalBytes)  $default,) {final _that = this;
switch (_that) {
case _ImageUploadProgress():
return $default(_that.sentBytes,_that.totalBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int sentBytes,  int totalBytes)?  $default,) {final _that = this;
switch (_that) {
case _ImageUploadProgress() when $default != null:
return $default(_that.sentBytes,_that.totalBytes);case _:
  return null;

}
}

}

/// @nodoc


class _ImageUploadProgress extends ImageUploadProgress {
  const _ImageUploadProgress({required this.sentBytes, required this.totalBytes}): super._();
  

@override final  int sentBytes;
@override final  int totalBytes;

/// Create a copy of ImageUploadProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageUploadProgressCopyWith<_ImageUploadProgress> get copyWith => __$ImageUploadProgressCopyWithImpl<_ImageUploadProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageUploadProgress&&(identical(other.sentBytes, sentBytes) || other.sentBytes == sentBytes)&&(identical(other.totalBytes, totalBytes) || other.totalBytes == totalBytes));
}


@override
int get hashCode => Object.hash(runtimeType,sentBytes,totalBytes);

@override
String toString() {
  return 'ImageUploadProgress(sentBytes: $sentBytes, totalBytes: $totalBytes)';
}


}

/// @nodoc
abstract mixin class _$ImageUploadProgressCopyWith<$Res> implements $ImageUploadProgressCopyWith<$Res> {
  factory _$ImageUploadProgressCopyWith(_ImageUploadProgress value, $Res Function(_ImageUploadProgress) _then) = __$ImageUploadProgressCopyWithImpl;
@override @useResult
$Res call({
 int sentBytes, int totalBytes
});




}
/// @nodoc
class __$ImageUploadProgressCopyWithImpl<$Res>
    implements _$ImageUploadProgressCopyWith<$Res> {
  __$ImageUploadProgressCopyWithImpl(this._self, this._then);

  final _ImageUploadProgress _self;
  final $Res Function(_ImageUploadProgress) _then;

/// Create a copy of ImageUploadProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sentBytes = null,Object? totalBytes = null,}) {
  return _then(_ImageUploadProgress(
sentBytes: null == sentBytes ? _self.sentBytes : sentBytes // ignore: cast_nullable_to_non_nullable
as int,totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
