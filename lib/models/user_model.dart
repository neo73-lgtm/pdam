import '../utils/db_utils.dart';

class UserModel {
  final int? id;
  final String name;
  final String role;
  final String username;
  final String password;
  final String? noWa;
  final String? address;
  final double? latitude;
  final double? longitude;

  UserModel({
    this.id,
    required this.name,
    required this.role,
    required this.username,
    required this.password,
    this.noWa,
    this.address,
    this.latitude,
    this.longitude,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: valStrN(map['name']),
      role: valStrN(map['role']),
      username: valStrN(map['username']),
      password: valStrN(map['password']),
      noWa: valStr(map['no_wa']),
      address: valStr(map['address']),
      latitude: map['latitude'] != null
          ? (map['latitude'] as num).toDouble()
          : null,
      longitude: map['longitude'] != null
          ? (map['longitude'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'role': role,
      'username': username,
      'password': password,
      if (noWa != null) 'no_wa': noWa,
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }
}
