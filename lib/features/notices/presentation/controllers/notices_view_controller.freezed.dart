// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_view_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesViewState {

 NoticeFilter get filter;/// The open card. One at a time.
 String? get expandedId;/// Cards opened while the Unread chip is on. They are read now, but stay in the Unread
/// list until the chip changes or the list reloads, so a card never vanishes from under the
/// finger that opened it.
 Set<String> get keptIds;
/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesViewStateCopyWith<NoticesViewState> get copyWith => _$NoticesViewStateCopyWithImpl<NoticesViewState>(this as NoticesViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesViewState&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.expandedId, _this.expandedId) || other.expandedId == _this.expandedId)&&const DeepCollectionEquality().equals(other.keptIds, _this.keptIds));
}


@override
int get hashCode {
  final _this = this as NoticesViewState;
  return Object.hash(runtimeType,_this.filter,_this.expandedId,const DeepCollectionEquality().hash(_this.keptIds));
}

@override
String toString() {
  final _this = this as NoticesViewState;
  return 'NoticesViewState(filter: ${_this.filter}, expandedId: ${_this.expandedId}, keptIds: ${_this.keptIds})';
}


}

/// @nodoc
abstract mixin class $NoticesViewStateCopyWith<$Res>  {
  factory $NoticesViewStateCopyWith(NoticesViewState value, $Res Function(NoticesViewState) _then) = _$NoticesViewStateCopyWithImpl;
@useResult
$Res call({
 NoticeFilter filter, String? expandedId, Set<String> keptIds
});




}
/// @nodoc
class _$NoticesViewStateCopyWithImpl<$Res>
    implements $NoticesViewStateCopyWith<$Res> {
  _$NoticesViewStateCopyWithImpl(this._self, this._then);

  final NoticesViewState _self;
  final $Res Function(NoticesViewState) _then;

/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,Object? expandedId = freezed,Object? keptIds = null,}) {
  return _then(NoticesViewState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,keptIds: null == keptIds ? _self.keptIds : keptIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesViewState].
extension NoticesViewStatePatterns on NoticesViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesViewState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesViewState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticeFilter filter,  String? expandedId,  Set<String> keptIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
return $default(_that.filter,_that.expandedId,_that.keptIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticeFilter filter,  String? expandedId,  Set<String> keptIds)  $default,) {final _that = this;
switch (_that) {
case _NoticesViewState():
return $default(_that.filter,_that.expandedId,_that.keptIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticeFilter filter,  String? expandedId,  Set<String> keptIds)?  $default,) {final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
return $default(_that.filter,_that.expandedId,_that.keptIds);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesViewState implements NoticesViewState {
  const _NoticesViewState({this.filter = NoticeFilter.all, this.expandedId,  Set<String> keptIds = const <String>{}}): _keptIds = keptIds;
  

@override@JsonKey() final  NoticeFilter filter;
/// The open card. One at a time.
@override final  String? expandedId;
/// Cards opened while the Unread chip is on. They are read now, but stay in the Unread
/// list until the chip changes or the list reloads, so a card never vanishes from under the
/// finger that opened it.
 final  Set<String> _keptIds;
/// Cards opened while the Unread chip is on. They are read now, but stay in the Unread
/// list until the chip changes or the list reloads, so a card never vanishes from under the
/// finger that opened it.
@override@JsonKey() Set<String> get keptIds {
  if (_keptIds is EqualUnmodifiableSetView) return _keptIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_keptIds);
}


/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesViewStateCopyWith<_NoticesViewState> get copyWith => __$NoticesViewStateCopyWithImpl<_NoticesViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesViewState&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId)&&const DeepCollectionEquality().equals(other.keptIds, _keptIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,expandedId,const DeepCollectionEquality().hash(_keptIds));
}

@override
String toString() {
    return 'NoticesViewState(filter: $filter, expandedId: $expandedId, keptIds: $keptIds)';
}


}

/// @nodoc
abstract mixin class _$NoticesViewStateCopyWith<$Res> implements $NoticesViewStateCopyWith<$Res> {
  factory _$NoticesViewStateCopyWith(_NoticesViewState value, $Res Function(_NoticesViewState) _then) = __$NoticesViewStateCopyWithImpl;
@override @useResult
$Res call({
 NoticeFilter filter, String? expandedId, Set<String> keptIds
});




}
/// @nodoc
class __$NoticesViewStateCopyWithImpl<$Res>
    implements _$NoticesViewStateCopyWith<$Res> {
  __$NoticesViewStateCopyWithImpl(this._self, this._then);

  final _NoticesViewState _self;
  final $Res Function(_NoticesViewState) _then;

/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? expandedId = freezed,Object? keptIds = null,}) {
  return _then(_NoticesViewState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,keptIds: null == keptIds ? _self._keptIds : keptIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
