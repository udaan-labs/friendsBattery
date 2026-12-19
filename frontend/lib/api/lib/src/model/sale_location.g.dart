// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_location.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SaleLocationTypeEnum _$saleLocationTypeEnum_SHOP =
    const SaleLocationTypeEnum._('SHOP');
const SaleLocationTypeEnum _$saleLocationTypeEnum_WAREHOUSE =
    const SaleLocationTypeEnum._('WAREHOUSE');

SaleLocationTypeEnum _$saleLocationTypeEnumValueOf(String name) {
  switch (name) {
    case 'SHOP':
      return _$saleLocationTypeEnum_SHOP;
    case 'WAREHOUSE':
      return _$saleLocationTypeEnum_WAREHOUSE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SaleLocationTypeEnum> _$saleLocationTypeEnumValues =
    BuiltSet<SaleLocationTypeEnum>(const <SaleLocationTypeEnum>[
      _$saleLocationTypeEnum_SHOP,
      _$saleLocationTypeEnum_WAREHOUSE,
    ]);

Serializer<SaleLocationTypeEnum> _$saleLocationTypeEnumSerializer =
    _$SaleLocationTypeEnumSerializer();

class _$SaleLocationTypeEnumSerializer
    implements PrimitiveSerializer<SaleLocationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SHOP': 'SHOP',
    'WAREHOUSE': 'WAREHOUSE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SHOP': 'SHOP',
    'WAREHOUSE': 'WAREHOUSE',
  };

  @override
  final Iterable<Type> types = const <Type>[SaleLocationTypeEnum];
  @override
  final String wireName = 'SaleLocationTypeEnum';

  @override
  Object serialize(
    Serializers serializers,
    SaleLocationTypeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  SaleLocationTypeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => SaleLocationTypeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$SaleLocation extends SaleLocation {
  @override
  final int? id;
  @override
  final String? name;
  @override
  final String? code;
  @override
  final SaleLocationTypeEnum? type;

  factory _$SaleLocation([void Function(SaleLocationBuilder)? updates]) =>
      (SaleLocationBuilder()..update(updates))._build();

  _$SaleLocation._({this.id, this.name, this.code, this.type}) : super._();
  @override
  SaleLocation rebuild(void Function(SaleLocationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SaleLocationBuilder toBuilder() => SaleLocationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SaleLocation &&
        id == other.id &&
        name == other.name &&
        code == other.code &&
        type == other.type;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SaleLocation')
          ..add('id', id)
          ..add('name', name)
          ..add('code', code)
          ..add('type', type))
        .toString();
  }
}

class SaleLocationBuilder
    implements Builder<SaleLocation, SaleLocationBuilder> {
  _$SaleLocation? _$v;

  int? _id;
  int? get id => _$this._id;
  set id(int? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  SaleLocationTypeEnum? _type;
  SaleLocationTypeEnum? get type => _$this._type;
  set type(SaleLocationTypeEnum? type) => _$this._type = type;

  SaleLocationBuilder() {
    SaleLocation._defaults(this);
  }

  SaleLocationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _code = $v.code;
      _type = $v.type;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SaleLocation other) {
    _$v = other as _$SaleLocation;
  }

  @override
  void update(void Function(SaleLocationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SaleLocation build() => _build();

  _$SaleLocation _build() {
    final _$result =
        _$v ?? _$SaleLocation._(id: id, name: name, code: code, type: type);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
