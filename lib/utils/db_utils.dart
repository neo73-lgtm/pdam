import 'dart:typed_data';
import 'dart:convert';

String? valStr(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is Uint8List) return utf8.decode(value);
  return value.toString();
}

String valStrN(dynamic value) {
  return valStr(value) ?? '';
}
