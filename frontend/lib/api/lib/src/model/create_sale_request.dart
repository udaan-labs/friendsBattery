//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_sale_request.g.dart';

/// CreateSaleRequest
///
/// Properties:
/// * [productNameId] 
/// * [productModelId] 
/// * [serialNumber] 
/// * [customerName] 
/// * [customerNumber] 
/// * [vehicleNumber] 
/// * [sellPrice] 
/// * [saleType] - SCRAP/MECHANIC waive product min price; SCRAP requires scrap_serial
/// * [scrapSerial] - Old battery serial when sale_type=SCRAP
/// * [paymentMode] - CREDIT = unpaid or partial
/// * [amountPaid] - Paid now when payment_mode is CREDIT (0..sell_price). Ignored for CASH/ONLINE.
/// * [locationId] - SA/Admin only: create bill for this in-scope shop/warehouse using its stock. Ignored for Seller/Employee.
@BuiltValue()
abstract class CreateSaleRequest implements Built<CreateSaleRequest, CreateSaleRequestBuilder> {
  @BuiltValueField(wireName: r'product_name_id')
  int get productNameId;

  @BuiltValueField(wireName: r'product_model_id')
  int get productModelId;

  @BuiltValueField(wireName: r'serial_number')
  String get serialNumber;

  @BuiltValueField(wireName: r'customer_name')
  String get customerName;

  @BuiltValueField(wireName: r'customer_number')
  String get customerNumber;

  @BuiltValueField(wireName: r'vehicle_number')
  String? get vehicleNumber;

  @BuiltValueField(wireName: r'sell_price')
  num get sellPrice;

  /// SCRAP/MECHANIC waive product min price; SCRAP requires scrap_serial
  @BuiltValueField(wireName: r'sale_type')
  CreateSaleRequestSaleTypeEnum? get saleType;
  // enum saleTypeEnum {  NORMAL,  SCRAP,  MECHANIC,  };

  /// Old battery serial when sale_type=SCRAP
  @BuiltValueField(wireName: r'scrap_serial')
  String? get scrapSerial;

  /// CREDIT = unpaid or partial
  @BuiltValueField(wireName: r'payment_mode')
  CreateSaleRequestPaymentModeEnum? get paymentMode;
  // enum paymentModeEnum {  CASH,  ONLINE,  CREDIT,  };

  /// Paid now when payment_mode is CREDIT (0..sell_price). Ignored for CASH/ONLINE.
  @BuiltValueField(wireName: r'amount_paid')
  num? get amountPaid;

  /// SA/Admin only: create bill for this in-scope shop/warehouse using its stock. Ignored for Seller/Employee.
  @BuiltValueField(wireName: r'location_id')
  int? get locationId;

  CreateSaleRequest._();

  factory CreateSaleRequest([void updates(CreateSaleRequestBuilder b)]) = _$CreateSaleRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreateSaleRequestBuilder b) => b
      ..saleType = CreateSaleRequestSaleTypeEnum.valueOf('NORMAL')
      ..paymentMode = CreateSaleRequestPaymentModeEnum.valueOf('CASH');

  @BuiltValueSerializer(custom: true)
  static Serializer<CreateSaleRequest> get serializer => _$CreateSaleRequestSerializer();
}

class _$CreateSaleRequestSerializer implements PrimitiveSerializer<CreateSaleRequest> {
  @override
  final Iterable<Type> types = const [CreateSaleRequest, _$CreateSaleRequest];

  @override
  final String wireName = r'CreateSaleRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreateSaleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'product_name_id';
    yield serializers.serialize(
      object.productNameId,
      specifiedType: const FullType(int),
    );
    yield r'product_model_id';
    yield serializers.serialize(
      object.productModelId,
      specifiedType: const FullType(int),
    );
    yield r'serial_number';
    yield serializers.serialize(
      object.serialNumber,
      specifiedType: const FullType(String),
    );
    yield r'customer_name';
    yield serializers.serialize(
      object.customerName,
      specifiedType: const FullType(String),
    );
    yield r'customer_number';
    yield serializers.serialize(
      object.customerNumber,
      specifiedType: const FullType(String),
    );
    if (object.vehicleNumber != null) {
      yield r'vehicle_number';
      yield serializers.serialize(
        object.vehicleNumber,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'sell_price';
    yield serializers.serialize(
      object.sellPrice,
      specifiedType: const FullType(num),
    );
    if (object.saleType != null) {
      yield r'sale_type';
      yield serializers.serialize(
        object.saleType,
        specifiedType: const FullType(CreateSaleRequestSaleTypeEnum),
      );
    }
    if (object.scrapSerial != null) {
      yield r'scrap_serial';
      yield serializers.serialize(
        object.scrapSerial,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.paymentMode != null) {
      yield r'payment_mode';
      yield serializers.serialize(
        object.paymentMode,
        specifiedType: const FullType(CreateSaleRequestPaymentModeEnum),
      );
    }
    if (object.amountPaid != null) {
      yield r'amount_paid';
      yield serializers.serialize(
        object.amountPaid,
        specifiedType: const FullType(num),
      );
    }
    if (object.locationId != null) {
      yield r'location_id';
      yield serializers.serialize(
        object.locationId,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CreateSaleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CreateSaleRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'product_name_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.productNameId = valueDes;
          break;
        case r'product_model_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.productModelId = valueDes;
          break;
        case r'serial_number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.serialNumber = valueDes;
          break;
        case r'customer_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.customerName = valueDes;
          break;
        case r'customer_number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.customerNumber = valueDes;
          break;
        case r'vehicle_number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.vehicleNumber = valueDes;
          break;
        case r'sell_price':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.sellPrice = valueDes;
          break;
        case r'sale_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CreateSaleRequestSaleTypeEnum),
          ) as CreateSaleRequestSaleTypeEnum;
          result.saleType = valueDes;
          break;
        case r'scrap_serial':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.scrapSerial = valueDes;
          break;
        case r'payment_mode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CreateSaleRequestPaymentModeEnum),
          ) as CreateSaleRequestPaymentModeEnum;
          result.paymentMode = valueDes;
          break;
        case r'amount_paid':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.amountPaid = valueDes;
          break;
        case r'location_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.locationId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreateSaleRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreateSaleRequestBuilder();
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

class CreateSaleRequestSaleTypeEnum extends EnumClass {

  /// SCRAP/MECHANIC waive product min price; SCRAP requires scrap_serial
  @BuiltValueEnumConst(wireName: r'NORMAL')
  static const CreateSaleRequestSaleTypeEnum NORMAL = _$createSaleRequestSaleTypeEnum_NORMAL;
  /// SCRAP/MECHANIC waive product min price; SCRAP requires scrap_serial
  @BuiltValueEnumConst(wireName: r'SCRAP')
  static const CreateSaleRequestSaleTypeEnum SCRAP = _$createSaleRequestSaleTypeEnum_SCRAP;
  /// SCRAP/MECHANIC waive product min price; SCRAP requires scrap_serial
  @BuiltValueEnumConst(wireName: r'MECHANIC')
  static const CreateSaleRequestSaleTypeEnum MECHANIC = _$createSaleRequestSaleTypeEnum_MECHANIC;

  static Serializer<CreateSaleRequestSaleTypeEnum> get serializer => _$createSaleRequestSaleTypeEnumSerializer;

  const CreateSaleRequestSaleTypeEnum._(String name): super(name);

  static BuiltSet<CreateSaleRequestSaleTypeEnum> get values => _$createSaleRequestSaleTypeEnumValues;
  static CreateSaleRequestSaleTypeEnum valueOf(String name) => _$createSaleRequestSaleTypeEnumValueOf(name);
}

class CreateSaleRequestPaymentModeEnum extends EnumClass {

  /// CREDIT = unpaid or partial
  @BuiltValueEnumConst(wireName: r'CASH')
  static const CreateSaleRequestPaymentModeEnum CASH = _$createSaleRequestPaymentModeEnum_CASH;
  /// CREDIT = unpaid or partial
  @BuiltValueEnumConst(wireName: r'ONLINE')
  static const CreateSaleRequestPaymentModeEnum ONLINE = _$createSaleRequestPaymentModeEnum_ONLINE;
  /// CREDIT = unpaid or partial
  @BuiltValueEnumConst(wireName: r'CREDIT')
  static const CreateSaleRequestPaymentModeEnum CREDIT = _$createSaleRequestPaymentModeEnum_CREDIT;

  static Serializer<CreateSaleRequestPaymentModeEnum> get serializer => _$createSaleRequestPaymentModeEnumSerializer;

  const CreateSaleRequestPaymentModeEnum._(String name): super(name);

  static BuiltSet<CreateSaleRequestPaymentModeEnum> get values => _$createSaleRequestPaymentModeEnumValues;
  static CreateSaleRequestPaymentModeEnum valueOf(String name) => _$createSaleRequestPaymentModeEnumValueOf(name);
}

