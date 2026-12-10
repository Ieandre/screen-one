// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sorting_example.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SortingExample {

 SortingExampleKind get kind; List<ExampleEntry> get entries; List<SortedChannel> get channels;
/// Create a copy of SortingExample
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SortingExampleCopyWith<SortingExample> get copyWith => _$SortingExampleCopyWithImpl<SortingExample>(this as SortingExample, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SortingExample;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SortingExample&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&const DeepCollectionEquality().equals(other.channels, _this.channels));
}


@override
int get hashCode {
  final _this = this as SortingExample;
  return Object.hash(runtimeType,_this.kind,const DeepCollectionEquality().hash(_this.entries),const DeepCollectionEquality().hash(_this.channels));
}

@override
String toString() {
  final _this = this as SortingExample;
  return 'SortingExample(kind: ${_this.kind}, entries: ${_this.entries}, channels: ${_this.channels})';
}


}

/// @nodoc
abstract mixin class $SortingExampleCopyWith<$Res>  {
  factory $SortingExampleCopyWith(SortingExample value, $Res Function(SortingExample) _then) = _$SortingExampleCopyWithImpl;
@useResult
$Res call({
 SortingExampleKind kind, List<ExampleEntry> entries, List<SortedChannel> channels
});




}
/// @nodoc
class _$SortingExampleCopyWithImpl<$Res>
    implements $SortingExampleCopyWith<$Res> {
  _$SortingExampleCopyWithImpl(this._self, this._then);

  final SortingExample _self;
  final $Res Function(SortingExample) _then;

/// Create a copy of SortingExample
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? entries = null,Object? channels = null,}) {
  return _then(SortingExample(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SortingExampleKind,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<ExampleEntry>,channels: null == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as List<SortedChannel>,
  ));
}

}



/// @nodoc


class _SortingExample implements SortingExample {
  const _SortingExample({required this.kind, required  List<ExampleEntry> entries, required  List<SortedChannel> channels}): _entries = entries,_channels = channels;
  

@override final  SortingExampleKind kind;
 final  List<ExampleEntry> _entries;
@override List<ExampleEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

 final  List<SortedChannel> _channels;
@override List<SortedChannel> get channels {
  if (_channels is EqualUnmodifiableListView) return _channels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_channels);
}


/// Create a copy of SortingExample
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SortingExampleCopyWith<_SortingExample> get copyWith => __$SortingExampleCopyWithImpl<_SortingExample>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SortingExample&&(identical(other.kind, kind) || other.kind == kind)&&const DeepCollectionEquality().equals(other.entries, _entries)&&const DeepCollectionEquality().equals(other.channels, _channels));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,const DeepCollectionEquality().hash(_entries),const DeepCollectionEquality().hash(_channels));
}

@override
String toString() {
    return 'SortingExample(kind: $kind, entries: $entries, channels: $channels)';
}


}

/// @nodoc
abstract mixin class _$SortingExampleCopyWith<$Res> implements $SortingExampleCopyWith<$Res> {
  factory _$SortingExampleCopyWith(_SortingExample value, $Res Function(_SortingExample) _then) = __$SortingExampleCopyWithImpl;
@override @useResult
$Res call({
 SortingExampleKind kind, List<ExampleEntry> entries, List<SortedChannel> channels
});




}
/// @nodoc
class __$SortingExampleCopyWithImpl<$Res>
    implements _$SortingExampleCopyWith<$Res> {
  __$SortingExampleCopyWithImpl(this._self, this._then);

  final _SortingExample _self;
  final $Res Function(_SortingExample) _then;

/// Create a copy of SortingExample
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? entries = null,Object? channels = null,}) {
  return _then(_SortingExample(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SortingExampleKind,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<ExampleEntry>,channels: null == channels ? _self._channels : channels // ignore: cast_nullable_to_non_nullable
as List<SortedChannel>,
  ));
}


}

// dart format on
