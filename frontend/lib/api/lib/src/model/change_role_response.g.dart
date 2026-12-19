// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_role_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ChangeRoleResponse extends ChangeRoleResponse {
  @override
  final bool? success;
  @override
  final String? message;
  @override
  final ChangeRoleData? data;

  factory _$ChangeRoleResponse([
    void Function(ChangeRoleResponseBuilder)? updates,
  ]) => (ChangeRoleResponseBuilder()..update(updates))._build();

  _$ChangeRoleResponse._({this.success, this.message, this.data}) : super._();
  @override
  ChangeRoleResponse rebuild(
    void Function(ChangeRoleResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ChangeRoleResponseBuilder toBuilder() =>
      ChangeRoleResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChangeRoleResponse &&
        success == other.success &&
        message == other.message &&
        data == other.data;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, success.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChangeRoleResponse')
          ..add('success', success)
          ..add('message', message)
          ..add('data', data))
        .toString();
  }
}

class ChangeRoleResponseBuilder
    implements Builder<ChangeRoleResponse, ChangeRoleResponseBuilder> {
  _$ChangeRoleResponse? _$v;

  bool? _success;
  bool? get success => _$this._success;
  set success(bool? success) => _$this._success = success;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  ChangeRoleDataBuilder? _data;
  ChangeRoleDataBuilder get data => _$this._data ??= ChangeRoleDataBuilder();
  set data(ChangeRoleDataBuilder? data) => _$this._data = data;

  ChangeRoleResponseBuilder() {
    ChangeRoleResponse._defaults(this);
  }

  ChangeRoleResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _success = $v.success;
      _message = $v.message;
      _data = $v.data?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChangeRoleResponse other) {
    _$v = other as _$ChangeRoleResponse;
  }

  @override
  void update(void Function(ChangeRoleResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChangeRoleResponse build() => _build();

  _$ChangeRoleResponse _build() {
    _$ChangeRoleResponse _$result;
    try {
      _$result =
          _$v ??
          _$ChangeRoleResponse._(
            success: success,
            message: message,
            data: _data?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        _data?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ChangeRoleResponse',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
