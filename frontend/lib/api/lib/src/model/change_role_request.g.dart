// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_role_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ChangeRoleRequestRoleEnum _$changeRoleRequestRoleEnum_ADMIN =
    const ChangeRoleRequestRoleEnum._('ADMIN');
const ChangeRoleRequestRoleEnum _$changeRoleRequestRoleEnum_SELLER =
    const ChangeRoleRequestRoleEnum._('SELLER');
const ChangeRoleRequestRoleEnum _$changeRoleRequestRoleEnum_EMPLOYEE =
    const ChangeRoleRequestRoleEnum._('EMPLOYEE');

ChangeRoleRequestRoleEnum _$changeRoleRequestRoleEnumValueOf(String name) {
  switch (name) {
    case 'ADMIN':
      return _$changeRoleRequestRoleEnum_ADMIN;
    case 'SELLER':
      return _$changeRoleRequestRoleEnum_SELLER;
    case 'EMPLOYEE':
      return _$changeRoleRequestRoleEnum_EMPLOYEE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ChangeRoleRequestRoleEnum> _$changeRoleRequestRoleEnumValues =
    BuiltSet<ChangeRoleRequestRoleEnum>(const <ChangeRoleRequestRoleEnum>[
      _$changeRoleRequestRoleEnum_ADMIN,
      _$changeRoleRequestRoleEnum_SELLER,
      _$changeRoleRequestRoleEnum_EMPLOYEE,
    ]);

Serializer<ChangeRoleRequestRoleEnum> _$changeRoleRequestRoleEnumSerializer =
    _$ChangeRoleRequestRoleEnumSerializer();

class _$ChangeRoleRequestRoleEnumSerializer
    implements PrimitiveSerializer<ChangeRoleRequestRoleEnum> {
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
  final Iterable<Type> types = const <Type>[ChangeRoleRequestRoleEnum];
  @override
  final String wireName = 'ChangeRoleRequestRoleEnum';

  @override
  Object serialize(
    Serializers serializers,
    ChangeRoleRequestRoleEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ChangeRoleRequestRoleEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ChangeRoleRequestRoleEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$ChangeRoleRequest extends ChangeRoleRequest {
  @override
  final ChangeRoleRequestRoleEnum role;
  @override
  final int? employeeRoleId;

  factory _$ChangeRoleRequest([
    void Function(ChangeRoleRequestBuilder)? updates,
  ]) => (ChangeRoleRequestBuilder()..update(updates))._build();

  _$ChangeRoleRequest._({required this.role, this.employeeRoleId}) : super._();
  @override
  ChangeRoleRequest rebuild(void Function(ChangeRoleRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChangeRoleRequestBuilder toBuilder() =>
      ChangeRoleRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChangeRoleRequest &&
        role == other.role &&
        employeeRoleId == other.employeeRoleId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, employeeRoleId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChangeRoleRequest')
          ..add('role', role)
          ..add('employeeRoleId', employeeRoleId))
        .toString();
  }
}

class ChangeRoleRequestBuilder
    implements Builder<ChangeRoleRequest, ChangeRoleRequestBuilder> {
  _$ChangeRoleRequest? _$v;

  ChangeRoleRequestRoleEnum? _role;
  ChangeRoleRequestRoleEnum? get role => _$this._role;
  set role(ChangeRoleRequestRoleEnum? role) => _$this._role = role;

  int? _employeeRoleId;
  int? get employeeRoleId => _$this._employeeRoleId;
  set employeeRoleId(int? employeeRoleId) =>
      _$this._employeeRoleId = employeeRoleId;

  ChangeRoleRequestBuilder() {
    ChangeRoleRequest._defaults(this);
  }

  ChangeRoleRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _role = $v.role;
      _employeeRoleId = $v.employeeRoleId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChangeRoleRequest other) {
    _$v = other as _$ChangeRoleRequest;
  }

  @override
  void update(void Function(ChangeRoleRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChangeRoleRequest build() => _build();

  _$ChangeRoleRequest _build() {
    final _$result =
        _$v ??
        _$ChangeRoleRequest._(
          role: BuiltValueNullFieldError.checkNotNull(
            role,
            r'ChangeRoleRequest',
            'role',
          ),
          employeeRoleId: employeeRoleId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
