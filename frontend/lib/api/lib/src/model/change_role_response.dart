//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:friends_battery_api/src/model/change_role_data.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'change_role_response.g.dart';

/// ChangeRoleResponse
///
/// Properties:
/// * [success] 
/// * [message] 
/// * [data] 
@BuiltValue()
abstract class ChangeRoleResponse implements Built<ChangeRoleResponse, ChangeRoleResponseBuilder> {
  @BuiltValueField(wireName: r'success')
  bool? get success;

  @BuiltValueField(wireName: r'message')
  String? get message;

  @BuiltValueField(wireName: r'data')
  ChangeRoleData? get data;

  ChangeRoleResponse._();

  factory ChangeRoleResponse([void updates(ChangeRoleResponseBuilder b)]) = _$ChangeRoleResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChangeRoleResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChangeRoleResponse> get serializer => _$ChangeRoleResponseSerializer();
}

class _$ChangeRoleResponseSerializer implements PrimitiveSerializer<ChangeRoleResponse> {
  @override
  final Iterable<Type> types = const [ChangeRoleResponse, _$ChangeRoleResponse];

  @override
  final String wireName = r'ChangeRoleResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChangeRoleResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.success != null) {
      yield r'success';
      yield serializers.serialize(
        object.success,
        specifiedType: const FullType(bool),
      );
    }
    if (object.message != null) {
      yield r'message';
      yield serializers.serialize(
        object.message,
        specifiedType: const FullType(String),
      );
    }
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(ChangeRoleData),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ChangeRoleResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChangeRoleResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'success':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.success = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ChangeRoleData),
          ) as ChangeRoleData;
          result.data.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ChangeRoleResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChangeRoleResponseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

