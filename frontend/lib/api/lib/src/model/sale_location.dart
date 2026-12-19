//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sale_location.g.dart';

/// SaleLocation
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [code] 
/// * [type] 
@BuiltValue()
abstract class SaleLocation implements Built<SaleLocation, SaleLocationBuilder> {
  @BuiltValueField(wireName: r'id')
  int? get id;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'code')
  String? get code;

  @BuiltValueField(wireName: r'type')
  SaleLocationTypeEnum? get type;
  // enum typeEnum {  SHOP,  WAREHOUSE,  };

  SaleLocation._();

  factory SaleLocation([void updates(SaleLocationBuilder b)]) = _$SaleLocation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SaleLocationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SaleLocation> get serializer => _$SaleLocationSerializer();
}

class _$SaleLocationSerializer implements PrimitiveSerializer<SaleLocation> {
  @override
  final Iterable<Type> types = const [SaleLocation, _$SaleLocation];

  @override
  final String wireName = r'SaleLocation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SaleLocation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType(int),
      );
    }
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.code != null) {
      yield r'code';
      yield serializers.serialize(
        object.code,
        specifiedType: const FullType(String),
      );
    }
    if (object.type != null) {
      yield r'type';
      yield serializers.serialize(
        object.type,
        specifiedType: const FullType(SaleLocationTypeEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SaleLocation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SaleLocationBuilder result,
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
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SaleLocationTypeEnum),
          ) as SaleLocationTypeEnum;
          result.type = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SaleLocation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SaleLocationBuilder();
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

class SaleLocationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'SHOP')
  static const SaleLocationTypeEnum SHOP = _$saleLocationTypeEnum_SHOP;
  @BuiltValueEnumConst(wireName: r'WAREHOUSE')
  static const SaleLocationTypeEnum WAREHOUSE = _$saleLocationTypeEnum_WAREHOUSE;

  static Serializer<SaleLocationTypeEnum> get serializer => _$saleLocationTypeEnumSerializer;

  const SaleLocationTypeEnum._(String name): super(name);

  static BuiltSet<SaleLocationTypeEnum> get values => _$saleLocationTypeEnumValues;
  static SaleLocationTypeEnum valueOf(String name) => _$saleLocationTypeEnumValueOf(name);
}

