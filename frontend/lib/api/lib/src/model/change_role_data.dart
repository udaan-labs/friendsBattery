//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'change_role_data.g.dart';

/// ChangeRoleData
///
/// Properties:
/// * [id] 
/// * [userId] 
/// * [role] 
/// * [employeeRoleId] 
@BuiltValue()
abstract class ChangeRoleData implements Built<ChangeRoleData, ChangeRoleDataBuilder> {
  @BuiltValueField(wireName: r'id')
  int? get id;

  @BuiltValueField(wireName: r'user_id')
  String? get userId;

  @BuiltValueField(wireName: r'role')
  ChangeRoleDataRoleEnum? get role;
  // enum roleEnum {  ADMIN,  SELLER,  EMPLOYEE,  };

  @BuiltValueField(wireName: r'employee_role_id')
  int? get employeeRoleId;

  ChangeRoleData._();

  factory ChangeRoleData([void updates(ChangeRoleDataBuilder b)]) = _$ChangeRoleData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChangeRoleDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChangeRoleData> get serializer => _$ChangeRoleDataSerializer();
}

class _$ChangeRoleDataSerializer implements PrimitiveSerializer<ChangeRoleData> {
  @override
  final Iterable<Type> types = const [ChangeRoleData, _$ChangeRoleData];

  @override
  final String wireName = r'ChangeRoleData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChangeRoleData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType(int),
      );
    }
    if (object.userId != null) {
      yield r'user_id';
      yield serializers.serialize(
        object.userId,
        specifiedType: const FullType(String),
      );
    }
    if (object.role != null) {
      yield r'role';
      yield serializers.serialize(
        object.role,
        specifiedType: const FullType(ChangeRoleDataRoleEnum),
      );
    }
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
    ChangeRoleData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChangeRoleDataBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.id = valueDes;
          break;
        case r'user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.userId = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ChangeRoleDataRoleEnum),
          ) as ChangeRoleDataRoleEnum;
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
  ChangeRoleData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChangeRoleDataBuilder();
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

class ChangeRoleDataRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ADMIN')
  static const ChangeRoleDataRoleEnum ADMIN = _$changeRoleDataRoleEnum_ADMIN;
  @BuiltValueEnumConst(wireName: r'SELLER')
  static const ChangeRoleDataRoleEnum SELLER = _$changeRoleDataRoleEnum_SELLER;
  @BuiltValueEnumConst(wireName: r'EMPLOYEE')
  static const ChangeRoleDataRoleEnum EMPLOYEE = _$changeRoleDataRoleEnum_EMPLOYEE;

  static Serializer<ChangeRoleDataRoleEnum> get serializer => _$changeRoleDataRoleEnumSerializer;

  const ChangeRoleDataRoleEnum._(String name): super(name);

  static BuiltSet<ChangeRoleDataRoleEnum> get values => _$changeRoleDataRoleEnumValues;
  static ChangeRoleDataRoleEnum valueOf(String name) => _$changeRoleDataRoleEnumValueOf(name);
}

