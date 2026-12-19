//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'change_role_request.g.dart';

/// ChangeRoleRequest
///
/// Properties:
/// * [role] 
/// * [employeeRoleId] - Optional employee job title when role is EMPLOYEE
@BuiltValue()
abstract class ChangeRoleRequest implements Built<ChangeRoleRequest, ChangeRoleRequestBuilder> {
  @BuiltValueField(wireName: r'role')
  ChangeRoleRequestRoleEnum get role;
  // enum roleEnum {  ADMIN,  SELLER,  EMPLOYEE,  };

  /// Optional employee job title when role is EMPLOYEE
  @BuiltValueField(wireName: r'employee_role_id')
  int? get employeeRoleId;

  ChangeRoleRequest._();

  factory ChangeRoleRequest([void updates(ChangeRoleRequestBuilder b)]) = _$ChangeRoleRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChangeRoleRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChangeRoleRequest> get serializer => _$ChangeRoleRequestSerializer();
}

class _$ChangeRoleRequestSerializer implements PrimitiveSerializer<ChangeRoleRequest> {
  @override
  final Iterable<Type> types = const [ChangeRoleRequest, _$ChangeRoleRequest];

  @override
  final String wireName = r'ChangeRoleRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChangeRoleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(ChangeRoleRequestRoleEnum),
    );
    if (object.employeeRoleId != null) {
      yield r'employee_role_id';
      yield serializers.serialize(
        object.employeeRoleId,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ChangeRoleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChangeRoleRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ChangeRoleRequestRoleEnum),
          ) as ChangeRoleRequestRoleEnum;
          result.role = valueDes;
          break;
        case r'employee_role_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.employeeRoleId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ChangeRoleRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChangeRoleRequestBuilder();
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

class ChangeRoleRequestRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ADMIN')
  static const ChangeRoleRequestRoleEnum ADMIN = _$changeRoleRequestRoleEnum_ADMIN;
  @BuiltValueEnumConst(wireName: r'SELLER')
  static const ChangeRoleRequestRoleEnum SELLER = _$changeRoleRequestRoleEnum_SELLER;
  @BuiltValueEnumConst(wireName: r'EMPLOYEE')
  static const ChangeRoleRequestRoleEnum EMPLOYEE = _$changeRoleRequestRoleEnum_EMPLOYEE;

  static Serializer<ChangeRoleRequestRoleEnum> get serializer => _$changeRoleRequestRoleEnumSerializer;

  const ChangeRoleRequestRoleEnum._(String name): super(name);

  static BuiltSet<ChangeRoleRequestRoleEnum> get values => _$changeRoleRequestRoleEnumValues;
  static ChangeRoleRequestRoleEnum valueOf(String name) => _$changeRoleRequestRoleEnumValueOf(name);
}

