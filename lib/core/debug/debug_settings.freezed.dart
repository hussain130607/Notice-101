// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debug_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DebugSettings {

/// The next GET fails once, then switches itself off.
 bool get failNextLoad;/// The next POST (mark read / unread / all) fails once.
 bool get failNextSave;/// The API answers with an empty list (shows the empty state).
 bool get emptyResponse;/// Every call fails as if there were no connection.
 bool get simulateOffline;/// Before answering, the mock API checks the device's real internet, so
/// turning Wi-Fi/data off shows the error state as the brief describes.
 bool get checkRealConnection; Duration get latency;
/// Create a copy of DebugSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugSettingsCopyWith<DebugSettings> get copyWith => _$DebugSettingsCopyWithImpl<DebugSettings>(this as DebugSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DebugSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugSettings&&(identical(other.failNextLoad, _this.failNextLoad) || other.failNextLoad == _this.failNextLoad)&&(identical(other.failNextSave, _this.failNextSave) || other.failNextSave == _this.failNextSave)&&(identical(other.emptyResponse, _this.emptyResponse) || other.emptyResponse == _this.emptyResponse)&&(identical(other.simulateOffline, _this.simulateOffline) || other.simulateOffline == _this.simulateOffline)&&(identical(other.checkRealConnection, _this.checkRealConnection) || other.checkRealConnection == _this.checkRealConnection)&&(identical(other.latency, _this.latency) || other.latency == _this.latency));
}


@override
int get hashCode {
  final _this = this as DebugSettings;
  return Object.hash(runtimeType,_this.failNextLoad,_this.failNextSave,_this.emptyResponse,_this.simulateOffline,_this.checkRealConnection,_this.latency);
}

@override
String toString() {
  final _this = this as DebugSettings;
  return 'DebugSettings(failNextLoad: ${_this.failNextLoad}, failNextSave: ${_this.failNextSave}, emptyResponse: ${_this.emptyResponse}, simulateOffline: ${_this.simulateOffline}, checkRealConnection: ${_this.checkRealConnection}, latency: ${_this.latency})';
}


}

/// @nodoc
abstract mixin class $DebugSettingsCopyWith<$Res>  {
  factory $DebugSettingsCopyWith(DebugSettings value, $Res Function(DebugSettings) _then) = _$DebugSettingsCopyWithImpl;
@useResult
$Res call({
 bool failNextLoad, bool failNextSave, bool emptyResponse, bool simulateOffline, bool checkRealConnection, Duration latency
});




}
/// @nodoc
class _$DebugSettingsCopyWithImpl<$Res>
    implements $DebugSettingsCopyWith<$Res> {
  _$DebugSettingsCopyWithImpl(this._self, this._then);

  final DebugSettings _self;
  final $Res Function(DebugSettings) _then;

/// Create a copy of DebugSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failNextLoad = null,Object? failNextSave = null,Object? emptyResponse = null,Object? simulateOffline = null,Object? checkRealConnection = null,Object? latency = null,}) {
  return _then(DebugSettings(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,emptyResponse: null == emptyResponse ? _self.emptyResponse : emptyResponse // ignore: cast_nullable_to_non_nullable
as bool,simulateOffline: null == simulateOffline ? _self.simulateOffline : simulateOffline // ignore: cast_nullable_to_non_nullable
as bool,checkRealConnection: null == checkRealConnection ? _self.checkRealConnection : checkRealConnection // ignore: cast_nullable_to_non_nullable
as bool,latency: null == latency ? _self.latency : latency // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [DebugSettings].
extension DebugSettingsPatterns on DebugSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebugSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebugSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebugSettings value)  $default,){
final _that = this;
switch (_that) {
case _DebugSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebugSettings value)?  $default,){
final _that = this;
switch (_that) {
case _DebugSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave,  bool emptyResponse,  bool simulateOffline,  bool checkRealConnection,  Duration latency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebugSettings() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave,_that.emptyResponse,_that.simulateOffline,_that.checkRealConnection,_that.latency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave,  bool emptyResponse,  bool simulateOffline,  bool checkRealConnection,  Duration latency)  $default,) {final _that = this;
switch (_that) {
case _DebugSettings():
return $default(_that.failNextLoad,_that.failNextSave,_that.emptyResponse,_that.simulateOffline,_that.checkRealConnection,_that.latency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool failNextLoad,  bool failNextSave,  bool emptyResponse,  bool simulateOffline,  bool checkRealConnection,  Duration latency)?  $default,) {final _that = this;
switch (_that) {
case _DebugSettings() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave,_that.emptyResponse,_that.simulateOffline,_that.checkRealConnection,_that.latency);case _:
  return null;

}
}

}

/// @nodoc


class _DebugSettings implements DebugSettings {
  const _DebugSettings({this.failNextLoad = false, this.failNextSave = false, this.emptyResponse = false, this.simulateOffline = false, this.checkRealConnection = true, this.latency = kDefaultMockLatency});
  

/// The next GET fails once, then switches itself off.
@override@JsonKey() final  bool failNextLoad;
/// The next POST (mark read / unread / all) fails once.
@override@JsonKey() final  bool failNextSave;
/// The API answers with an empty list (shows the empty state).
@override@JsonKey() final  bool emptyResponse;
/// Every call fails as if there were no connection.
@override@JsonKey() final  bool simulateOffline;
/// Before answering, the mock API checks the device's real internet, so
/// turning Wi-Fi/data off shows the error state as the brief describes.
@override@JsonKey() final  bool checkRealConnection;
@override@JsonKey() final  Duration latency;

/// Create a copy of DebugSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebugSettingsCopyWith<_DebugSettings> get copyWith => __$DebugSettingsCopyWithImpl<_DebugSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebugSettings&&(identical(other.failNextLoad, failNextLoad) || other.failNextLoad == failNextLoad)&&(identical(other.failNextSave, failNextSave) || other.failNextSave == failNextSave)&&(identical(other.emptyResponse, emptyResponse) || other.emptyResponse == emptyResponse)&&(identical(other.simulateOffline, simulateOffline) || other.simulateOffline == simulateOffline)&&(identical(other.checkRealConnection, checkRealConnection) || other.checkRealConnection == checkRealConnection)&&(identical(other.latency, latency) || other.latency == latency));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failNextLoad,failNextSave,emptyResponse,simulateOffline,checkRealConnection,latency);
}

@override
String toString() {
    return 'DebugSettings(failNextLoad: $failNextLoad, failNextSave: $failNextSave, emptyResponse: $emptyResponse, simulateOffline: $simulateOffline, checkRealConnection: $checkRealConnection, latency: $latency)';
}


}

/// @nodoc
abstract mixin class _$DebugSettingsCopyWith<$Res> implements $DebugSettingsCopyWith<$Res> {
  factory _$DebugSettingsCopyWith(_DebugSettings value, $Res Function(_DebugSettings) _then) = __$DebugSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool failNextLoad, bool failNextSave, bool emptyResponse, bool simulateOffline, bool checkRealConnection, Duration latency
});




}
/// @nodoc
class __$DebugSettingsCopyWithImpl<$Res>
    implements _$DebugSettingsCopyWith<$Res> {
  __$DebugSettingsCopyWithImpl(this._self, this._then);

  final _DebugSettings _self;
  final $Res Function(_DebugSettings) _then;

/// Create a copy of DebugSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failNextLoad = null,Object? failNextSave = null,Object? emptyResponse = null,Object? simulateOffline = null,Object? checkRealConnection = null,Object? latency = null,}) {
  return _then(_DebugSettings(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,emptyResponse: null == emptyResponse ? _self.emptyResponse : emptyResponse // ignore: cast_nullable_to_non_nullable
as bool,simulateOffline: null == simulateOffline ? _self.simulateOffline : simulateOffline // ignore: cast_nullable_to_non_nullable
as bool,checkRealConnection: null == checkRealConnection ? _self.checkRealConnection : checkRealConnection // ignore: cast_nullable_to_non_nullable
as bool,latency: null == latency ? _self.latency : latency // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

// dart format on
