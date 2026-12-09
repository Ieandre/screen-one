// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Subscription {

 Object get source; DateTime get modifiedAt;
/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<Subscription> get copyWith => _$SubscriptionCopyWithImpl<Subscription>(this as Subscription, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Subscription;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Subscription&&const DeepCollectionEquality().equals(other.source, _this.source)&&(identical(other.modifiedAt, _this.modifiedAt) || other.modifiedAt == _this.modifiedAt));
}


@override
int get hashCode {
  final _this = this as Subscription;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.source),_this.modifiedAt);
}

@override
String toString() {
  final _this = this as Subscription;
  return 'Subscription(source: ${_this.source}, modifiedAt: ${_this.modifiedAt})';
}


}

/// @nodoc
abstract mixin class $SubscriptionCopyWith<$Res>  {
  factory $SubscriptionCopyWith(Subscription value, $Res Function(Subscription) _then) = _$SubscriptionCopyWithImpl;
@useResult
$Res call({
 DateTime modifiedAt
});




}
/// @nodoc
class _$SubscriptionCopyWithImpl<$Res>
    implements $SubscriptionCopyWith<$Res> {
  _$SubscriptionCopyWithImpl(this._self, this._then);

  final Subscription _self;
  final $Res Function(Subscription) _then;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? modifiedAt = null,}) {
  return _then(_self.copyWith(
modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}



/// @nodoc


class XtreamSubscription implements Subscription {
  const XtreamSubscription(this.source, {required this.modifiedAt});
  

@override final  XtreamSource source;
@override final  DateTime modifiedAt;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$XtreamSubscriptionCopyWith<XtreamSubscription> get copyWith => _$XtreamSubscriptionCopyWithImpl<XtreamSubscription>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is XtreamSubscription&&(identical(other.source, source) || other.source == source)&&(identical(other.modifiedAt, modifiedAt) || other.modifiedAt == modifiedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,modifiedAt);
}

@override
String toString() {
    return 'Subscription.xtream(source: $source, modifiedAt: $modifiedAt)';
}


}

/// @nodoc
abstract mixin class $XtreamSubscriptionCopyWith<$Res> implements $SubscriptionCopyWith<$Res> {
  factory $XtreamSubscriptionCopyWith(XtreamSubscription value, $Res Function(XtreamSubscription) _then) = _$XtreamSubscriptionCopyWithImpl;
@override @useResult
$Res call({
 XtreamSource source, DateTime modifiedAt
});


$XtreamSourceCopyWith<$Res> get source;

}
/// @nodoc
class _$XtreamSubscriptionCopyWithImpl<$Res>
    implements $XtreamSubscriptionCopyWith<$Res> {
  _$XtreamSubscriptionCopyWithImpl(this._self, this._then);

  final XtreamSubscription _self;
  final $Res Function(XtreamSubscription) _then;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? modifiedAt = null,}) {
  return _then(XtreamSubscription(
null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as XtreamSource,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$XtreamSourceCopyWith<$Res> get source {
  
  return $XtreamSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}

/// @nodoc


class PlaylistSubscription implements Subscription {
  const PlaylistSubscription(this.source, {required this.modifiedAt});
  

@override final  PlaylistSource source;
@override final  DateTime modifiedAt;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaylistSubscriptionCopyWith<PlaylistSubscription> get copyWith => _$PlaylistSubscriptionCopyWithImpl<PlaylistSubscription>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaylistSubscription&&(identical(other.source, source) || other.source == source)&&(identical(other.modifiedAt, modifiedAt) || other.modifiedAt == modifiedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,modifiedAt);
}

@override
String toString() {
    return 'Subscription.playlist(source: $source, modifiedAt: $modifiedAt)';
}


}

/// @nodoc
abstract mixin class $PlaylistSubscriptionCopyWith<$Res> implements $SubscriptionCopyWith<$Res> {
  factory $PlaylistSubscriptionCopyWith(PlaylistSubscription value, $Res Function(PlaylistSubscription) _then) = _$PlaylistSubscriptionCopyWithImpl;
@override @useResult
$Res call({
 PlaylistSource source, DateTime modifiedAt
});


$PlaylistSourceCopyWith<$Res> get source;

}
/// @nodoc
class _$PlaylistSubscriptionCopyWithImpl<$Res>
    implements $PlaylistSubscriptionCopyWith<$Res> {
  _$PlaylistSubscriptionCopyWithImpl(this._self, this._then);

  final PlaylistSubscription _self;
  final $Res Function(PlaylistSubscription) _then;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? modifiedAt = null,}) {
  return _then(PlaylistSubscription(
null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PlaylistSource,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaylistSourceCopyWith<$Res> get source {
  
  return $PlaylistSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}

// dart format on
