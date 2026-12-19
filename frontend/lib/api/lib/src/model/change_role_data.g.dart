// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_role_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ChangeRoleDataRoleEnum _$changeRoleDataRoleEnum_ADMIN =
    const ChangeRoleDataRoleEnum._('ADMIN');
const ChangeRoleDataRoleEnum _$changeRoleDataRoleEnum_SELLER =
    const ChangeRoleDataRoleEnum._('SELLER');
const ChangeRoleDataRoleEnum _$changeRoleDataRoleEnum_EMPLOYEE =
    const ChangeRoleDataRoleEnum._('EMPLOYEE');

ChangeRoleDataRoleEnum _$changeRoleDataRoleEnumValueOf(String name) {
  switch (name) {
    case 'ADMIN':
      return _$changeRoleDataRoleEnum_ADMIN;
    case 'SELLER':
      return _$changeRoleDataRoleEnum_SELLER;
    case 'EMPLOYEE':
      return _$changeRoleDataRoleEnum_EMPLOYEE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ChangeRoleDataRoleEnum> _$changeRoleDataRoleEnumValues =
    BuiltSet<ChangeRoleDataRoleEnum>(const <ChangeRoleDataRoleEnum>[
      _$changeRoleDataRoleEnum_ADMIN,
      _$changeRoleDataRoleEnum_SELLER,
      _$changeRoleDataRoleEnum_EMPLOYEE,
    ]);

Serializer<ChangeRoleDataRoleEnum> _$changeRoleDataRoleEnumSerializer =
    _$ChangeRoleDataRoleEnumSerializer();

class _$ChangeRoleDataRoleEnumSerializer
    implements PrimitiveSerializer<ChangeRoleDataRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ADMIN': 'ADMIN',
    'SELLER': 'SELLER',
    'EMPLOYEE': 'EMPLOYEE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ADMIN': 'ADMIN',
    'SELLER': 'SELLER',
    'EMPLOYEE': 'EMPLOYEE',
  };

  @override
  final Iterable<Type> types = const <Type>[ChangeRoleDataRoleEnum];
  @override
  final String wireName = 'ChangeRoleDataRoleEnum';

  @override
  Object serialize(
    Serializers serializers,
    ChangeRoleDataRoleEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ChangeRoleDataRoleEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ChangeRoleDataRoleEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$ChangeRoleData extends ChangeRoleData {
  @override
  final int? id;
  @override
  final String? userId;
  @override
  final ChangeRoleDataRoleEnum? role;
  @override
  final int? employeeRoleId;

  factory _$ChangeRoleData([void Function(ChangeRoleDataBuilder)? updates]) =>
      (ChangeRoleDataBuilder()..update(updates))._build();

  _$ChangeRoleData._({this.id, this.userId, this.role, this.employeeRoleId})
    : super._();
  @override
  ChangeRoleData rebuild(void Function(ChangeRoleDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChangeRoleDataBuilder toBuilder() => ChangeRoleDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChangeRoleData &&
        id == other.id &&
        userId == other.userId &&
        role == other.role &&
        employeeRoleId == other.employeeRoleId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, employeeRoleId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChangeRoleData')
          ..add('id', id)
          ..add('userId', userId)
          ..add('role', role)
          ..add('employeeRoleId', employeeRoleId))
        .toString();
  }
}

class ChangeRoleDataBuilder
    implements Builder<ChangeRoleData, ChangeRoleDataBuilder> {
  _$ChangeRoleData? _$v;

  int? _id;
  int? get id => _$this._id;
  set id(int? id) => _$this._id = id;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  ChangeRoleDataRoleEnum? _role;
  ChangeRoleDataRoleEnum? get role => _$this._role;
  set role(ChangeRoleDataRoleEnum? role) => _$this._role = role;

  int? _employeeRoleId;
  int? get employeeRoleId => _$this._employeeRoleId;
  set employeeRoleId(int? employeeRoleId) =>
      _$this._employeeRoleId = employeeRoleId;

  ChangeRoleDataBuilder() {
    ChangeRoleData._defaults(this);
  }

  ChangeRoleDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _userId = $v.userId;
      _role = $v.role;
      _employeeRoleId = $v.employeeRoleId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChangeRoleData other) {
    _$v = other as _$ChangeRoleData;
  }

  @override
  void update(void Function(ChangeRoleDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChangeRoleData build() => _build();

  _$ChangeRoleData _build() {
    final _$result =
        _$v ??
        _$ChangeRoleData._(
          id: id,
          userId: userId,
          role: role,
          employeeRoleId: employeeRoleId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
