// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeFilter {

 StatusFilter get status; NoticeCategory? get category; String get query;/// Notices opened while the Unread filter was on. They stay in view until
/// the filter changes, so a card doesn't vanish the moment you open it.
 Set<String> get stickyIds;
/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeFilterCopyWith<NoticeFilter> get copyWith => _$NoticeFilterCopyWithImpl<NoticeFilter>(this as NoticeFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFilter&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.stickyIds, _this.stickyIds));
}


@override
int get hashCode {
  final _this = this as NoticeFilter;
  return Object.hash(runtimeType,_this.status,_this.category,_this.query,const DeepCollectionEquality().hash(_this.stickyIds));
}

@override
String toString() {
  final _this = this as NoticeFilter;
  return 'NoticeFilter(status: ${_this.status}, category: ${_this.category}, query: ${_this.query}, stickyIds: ${_this.stickyIds})';
}


}

/// @nodoc
abstract mixin class $NoticeFilterCopyWith<$Res>  {
  factory $NoticeFilterCopyWith(NoticeFilter value, $Res Function(NoticeFilter) _then) = _$NoticeFilterCopyWithImpl;
@useResult
$Res call({
 StatusFilter status, NoticeCategory? category, String query, Set<String> stickyIds
});




}
/// @nodoc
class _$NoticeFilterCopyWithImpl<$Res>
    implements $NoticeFilterCopyWith<$Res> {
  _$NoticeFilterCopyWithImpl(this._self, this._then);

  final NoticeFilter _self;
  final $Res Function(NoticeFilter) _then;

/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? category = freezed,Object? query = null,Object? stickyIds = null,}) {
  return _then(NoticeFilter(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StatusFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,stickyIds: null == stickyIds ? _self.stickyIds : stickyIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeFilter].
extension NoticeFilterPatterns on NoticeFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeFilter value)  $default,){
final _that = this;
switch (_that) {
case _NoticeFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeFilter value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StatusFilter status,  NoticeCategory? category,  String query,  Set<String> stickyIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeFilter() when $default != null:
return $default(_that.status,_that.category,_that.query,_that.stickyIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StatusFilter status,  NoticeCategory? category,  String query,  Set<String> stickyIds)  $default,) {final _that = this;
switch (_that) {
case _NoticeFilter():
return $default(_that.status,_that.category,_that.query,_that.stickyIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StatusFilter status,  NoticeCategory? category,  String query,  Set<String> stickyIds)?  $default,) {final _that = this;
switch (_that) {
case _NoticeFilter() when $default != null:
return $default(_that.status,_that.category,_that.query,_that.stickyIds);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeFilter extends NoticeFilter {
  const _NoticeFilter({this.status = StatusFilter.all, this.category, this.query = '',  Set<String> stickyIds = const <String>{}}): _stickyIds = stickyIds,super._();
  

@override@JsonKey() final  StatusFilter status;
@override final  NoticeCategory? category;
@override@JsonKey() final  String query;
/// Notices opened while the Unread filter was on. They stay in view until
/// the filter changes, so a card doesn't vanish the moment you open it.
 final  Set<String> _stickyIds;
/// Notices opened while the Unread filter was on. They stay in view until
/// the filter changes, so a card doesn't vanish the moment you open it.
@override@JsonKey() Set<String> get stickyIds {
  if (_stickyIds is EqualUnmodifiableSetView) return _stickyIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_stickyIds);
}


/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeFilterCopyWith<_NoticeFilter> get copyWith => __$NoticeFilterCopyWithImpl<_NoticeFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeFilter&&(identical(other.status, status) || other.status == status)&&(identical(other.category, category) || other.category == category)&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.stickyIds, _stickyIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,category,query,const DeepCollectionEquality().hash(_stickyIds));
}

@override
String toString() {
    return 'NoticeFilter(status: $status, category: $category, query: $query, stickyIds: $stickyIds)';
}


}

/// @nodoc
abstract mixin class _$NoticeFilterCopyWith<$Res> implements $NoticeFilterCopyWith<$Res> {
  factory _$NoticeFilterCopyWith(_NoticeFilter value, $Res Function(_NoticeFilter) _then) = __$NoticeFilterCopyWithImpl;
@override @useResult
$Res call({
 StatusFilter status, NoticeCategory? category, String query, Set<String> stickyIds
});




}
/// @nodoc
class __$NoticeFilterCopyWithImpl<$Res>
    implements _$NoticeFilterCopyWith<$Res> {
  __$NoticeFilterCopyWithImpl(this._self, this._then);

  final _NoticeFilter _self;
  final $Res Function(_NoticeFilter) _then;

/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? category = freezed,Object? query = null,Object? stickyIds = null,}) {
  return _then(_NoticeFilter(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StatusFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,stickyIds: null == stickyIds ? _self._stickyIds : stickyIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
