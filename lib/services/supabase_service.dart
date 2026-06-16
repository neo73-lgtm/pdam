import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/house_model.dart';
import '../models/bill_model.dart';
import '../models/tariff_model.dart';
import '../models/payment_model.dart';
class SupabaseService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ==================== SETTINGS ====================

  static Future<Map<String, String>> getSettings() async {
    try {
      var results = await _client.from('settings').select();
      Map<String, String> settings = {};
      for (var r in results) {
        settings[r['key']] = r['value'];
      }
      return settings;
    } catch (e) {
      return {};
    }
  }

  static Future<String> saveSetting(String key, String value) async {
    try {
      var existing = await _client.from('settings').select().eq('key', key);
      if (existing.isNotEmpty) {
        await _client.from('settings').update({'value': value}).eq('key', key);
      } else {
        await _client.from('settings').insert({'key': key, 'value': value});
      }
      return 'ok';
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String> saveSettings(Map<String, String> settings) async {
    for (var entry in settings.entries) {
      var result = await saveSetting(entry.key, entry.value);
      if (result != 'ok') return result;
    }
    return 'ok';
  }

  // ==================== TARIF ====================

  static Future<List<TariffModel>> getTariffs() async {
    var results = await _client.from('tariffs').select().order('min_m3', ascending: true);
    return results.map((r) => TariffModel.fromMap(r)).toList();
  }

  static Future<double> hitungTarif(double usageM3) async {
    var tariffs = await getTariffs();
    double total = 0;
    double remaining = usageM3;

    for (var t in tariffs) {
      if (remaining <= 0) break;
      double tierMax = t.maxM3 ?? double.infinity;
      double tierRange = tierMax - t.minM3;
      double inTier = remaining > tierRange ? tierRange : remaining;
      total += inTier * t.pricePerM3;
      remaining -= inTier;
    }
    return total;
  }

  static Future<String> saveTariff(int? id, double minM3, double? maxM3, double pricePerM3) async {
    try {
      if (id != null) {
        await _client.from('tariffs').update({
          'min_m3': minM3,
          'max_m3': maxM3,
          'price_per_m3': pricePerM3,
        }).eq('id', id);
      } else {
        await _client.from('tariffs').insert({
          'min_m3': minM3,
          'max_m3': maxM3,
          'price_per_m3': pricePerM3,
        });
      }
      return 'ok';
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String> deleteTariff(int id) async {
    try {
      await _client.from('tariffs').delete().eq('id', id);
      return 'ok';
    } catch (e) {
      return e.toString();
    }
  }

  // ==================== AUTH ====================

  static Future<UserModel?> login(String username, String password) async {
    try {
      var results = await _client.from('users').select().eq('username', username).eq('password', password);
      if (results.isNotEmpty) {
        return UserModel.fromMap(results.first);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      var check = await _client.from('users').select('id').eq('username', userData['username']);
      if (check.isNotEmpty) {
        return {'status': 'error', 'message': 'Username sudah terdaftar'};
      }

      var result = await _client.from('users').insert({
        'name': userData['name'],
        'role': userData['role'] ?? 'warga',
        'username': userData['username'],
        'password': userData['password'],
        if (userData['no_wa'] != null) 'no_wa': userData['no_wa'],
        if (userData['address'] != null) 'address': userData['address'],
        if (userData['latitude'] != null) 'latitude': userData['latitude'],
        if (userData['longitude'] != null) 'longitude': userData['longitude'],
      }).select('id').single();

      int userId = result['id'];

      var houseCount = await _client.from('houses').select('id');
      int nextNum = (houseCount.length) + 1;
      String houseNumber = 'R-${nextNum.toString().padLeft(3, '0')}';

      try {
        await _client.from('houses').insert({
          'user_id': userId,
          'house_number': houseNumber,
          'last_meter': 0,
        });
      } catch (_) {
        var fallbackNum = DateTime.now().millisecondsSinceEpoch % 100000;
        await _client.from('houses').insert({
          'user_id': userId,
          'house_number': 'R-$fallbackNum',
          'last_meter': 0,
        });
      }

      var newUser = await _client.from('users').select().eq('id', userId).single();

      return {
        'status': 'ok',
        'user': UserModel.fromMap(newUser),
      };
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // ==================== HOUSES ====================

  static Future<List<Map<String, dynamic>>> getAllHousesWithOwner() async {
    try {
      var results = await _client.from('houses').select('''
        *,
        users:user_id (name, username, no_wa)
      ''').order('house_number');

      return results.map((r) {
        var user = r['users'] as Map<String, dynamic>? ?? {};
        return {
          'id': r['id'],
          'user_id': r['user_id'],
          'house_number': r['house_number'],
          'last_meter': r['last_meter'],
          'owner_name': user['name'],
          'username': user['username'],
          'no_wa': user['no_wa'],
        };
      }).toList();
    } catch (_) {
      var results = await _client.from('houses').select('*, users!inner(name, username)').order('house_number');
      return results.map((r) {
        var user = r['users'] as Map<String, dynamic>? ?? {};
        return {
          'id': r['id'],
          'user_id': r['user_id'],
          'house_number': r['house_number'],
          'last_meter': r['last_meter'],
          'owner_name': user['name'],
          'username': user['username'],
        };
      }).toList();
    }
  }

  static Future<HouseModel?> getHouseByUserId(int userId) async {
    try {
      var results = await _client.from('houses').select().eq('user_id', userId).limit(1);
      if (results.isNotEmpty) {
        return HouseModel.fromMap(results.first);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ==================== USERS ====================

  static Future<String> updateUser(int userId, Map<String, dynamic> data) async {
    try {
      await _client.from('users').update(data).eq('id', userId);
      return 'ok';
    } catch (e) {
      return e.toString();
    }
  }

  static Future<UserModel?> getUserData(int userId) async {
    try {
      var results = await _client.from('users').select().eq('id', userId).limit(1);
      if (results.isNotEmpty) {
        return UserModel.fromMap(results.first);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ==================== METER ====================

  static Future<String> saveMeter(int houseId, double currentMeter) async {
    try {
      var houseResult = await _client.from('houses').select().eq('id', houseId).limit(1);
      if (houseResult.isEmpty) return 'Rumah tidak ditemukan';
      var house = HouseModel.fromMap(houseResult.first);

      if (currentMeter < house.lastMeter) {
        return 'Meter sekarang tidak boleh kurang dari ${house.lastMeter}';
      }

      double prevMeter = house.lastMeter;
      double usageM3 = currentMeter - prevMeter;
      double totalAmount = await hitungTarif(usageM3);
      int month = DateTime.now().month;
      int year = DateTime.now().year;

      var existing = await _client.from('bills').select('id')
          .eq('house_id', houseId)
          .eq('period_month', month)
          .eq('period_year', year);

      if (existing.isNotEmpty) {
        await _client.from('bills').update({
          'prev_meter': prevMeter,
          'curr_meter': currentMeter,
          'usage_m3': usageM3,
          'total_amount': totalAmount,
          'status': 'belum',
        }).eq('house_id', houseId).eq('period_month', month).eq('period_year', year);
      } else {
        await _client.from('bills').insert({
          'house_id': houseId,
          'period_month': month,
          'period_year': year,
          'prev_meter': prevMeter,
          'curr_meter': currentMeter,
          'usage_m3': usageM3,
          'total_amount': totalAmount,
          'status': 'belum',
        });
      }

      await _client.from('houses').update({'last_meter': currentMeter}).eq('id', houseId);

      return 'ok';
    } catch (e) {
      return e.toString();
    }
  }

  // ==================== BILLS ====================

  static Future<List<BillModel>> getBillsByHouseId(int houseId) async {
    var results = await _client.from('bills').select()
        .eq('house_id', houseId)
        .order('period_year', ascending: false)
        .order('period_month', ascending: false);
    return results.map((r) => BillModel.fromMap(r)).toList();
  }

  static Future<BillModel?> getCurrentBill(int houseId) async {
    int month = DateTime.now().month;
    int year = DateTime.now().year;
    var results = await _client.from('bills').select()
        .eq('house_id', houseId)
        .eq('period_month', month)
        .eq('period_year', year);
    if (results.isNotEmpty) {
      return BillModel.fromMap(results.first);
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> getChartData(int houseId) async {
    var results = await _client.from('bills').select('period_month, period_year, usage_m3')
        .eq('house_id', houseId)
        .order('period_year', ascending: true)
        .order('period_month', ascending: true)
        .limit(6);
    return results.map((r) => {
      'month': r['period_month'],
      'year': r['period_year'],
      'usage': (r['usage_m3'] ?? 0).toDouble(),
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getAllBillsWithHouse() async {
    var results = await _client.from('bills').select('''
      *,
      houses:house_id (house_number, users:user_id (name))
    ''').order('period_year', ascending: false).order('period_month', ascending: false);

    return results.map((r) {
      var house = r['houses'] as Map<String, dynamic>? ?? {};
      var user = house['users'] as Map<String, dynamic>? ?? {};
      return {
        'id': r['id'],
        'house_id': r['house_id'],
        'period_month': r['period_month'],
        'period_year': r['period_year'],
        'prev_meter': r['prev_meter'],
        'curr_meter': r['curr_meter'],
        'usage_m3': r['usage_m3'],
        'total_amount': r['total_amount'],
        'status': r['status'],
        'house_number': house['house_number'],
        'owner_name': user['name'],
      };
    }).toList();
  }

  static Future<String> updateBillStatus(int billId, String status) async {
    try {
      await _client.from('bills').update({'status': status}).eq('id', billId);
      return 'ok';
    } catch (e) {
      return e.toString();
    }
  }

  // ==================== PAYMENTS ====================

  static Future<String> createPayment(int billId, int houseId, String paymentMethod) async {
    try {
      await _client.from('payments').insert({
        'bill_id': billId,
        'house_id': houseId,
        'payment_method': paymentMethod,
        'status': 'pending',
      });

      if (paymentMethod == 'qris') {
        await _client.from('bills').update({'status': 'lunas'}).eq('id', billId);
      } else {
        await _client.from('bills').update({'status': 'pending'}).eq('id', billId);
      }
      return 'ok';
    } catch (e) {
      return e.toString();
    }
  }

  static Future<List<PaymentModel>> getPendingPayments() async {
    var results = await _client.from('payments').select('''
      *,
      houses:house_id (house_number, users:user_id (name, address, no_wa)),
      bills:bill_id (prev_meter, curr_meter, usage_m3, total_amount, period_month, period_year)
    ''').eq('status', 'pending').order('created_at', ascending: false);

    return results.map((r) {
      var house = r['houses'] as Map<String, dynamic>? ?? {};
      var user = house['users'] as Map<String, dynamic>? ?? {};
      var bill = r['bills'] as Map<String, dynamic>? ?? {};
      return PaymentModel.fromMap({
        ...r,
        'house_number': house['house_number'],
        'owner_name': user['name'],
        'no_wa': user['no_wa'],
        'address': user['address'],
        'prev_meter': bill['prev_meter'],
        'curr_meter': bill['curr_meter'],
        'usage_m3': bill['usage_m3'],
        'total_amount': bill['total_amount'],
        'period_month': bill['period_month'],
        'period_year': bill['period_year'],
      });
    }).toList();
  }

  static Future<List<PaymentModel>> getPaymentsByHouseId(int houseId) async {
    var results = await _client.from('payments').select('''
      *,
      houses:house_id (house_number, users:user_id (name, address)),
      bills:bill_id (prev_meter, curr_meter, usage_m3, total_amount, period_month, period_year)
    ''').eq('house_id', houseId).order('created_at', ascending: false);

    return results.map((r) {
      var house = r['houses'] as Map<String, dynamic>? ?? {};
      var user = house['users'] as Map<String, dynamic>? ?? {};
      var bill = r['bills'] as Map<String, dynamic>? ?? {};
      return PaymentModel.fromMap({
        ...r,
        'house_number': house['house_number'],
        'owner_name': user['name'],
        'address': user['address'],
        'prev_meter': bill['prev_meter'],
        'curr_meter': bill['curr_meter'],
        'usage_m3': bill['usage_m3'],
        'total_amount': bill['total_amount'],
        'period_month': bill['period_month'],
        'period_year': bill['period_year'],
      });
    }).toList();
  }

  static Future<String> verifyPayment(int paymentId, int billId, String? photoPath, int adminId) async {
    try {
      var updateData = <String, dynamic>{
        'status': 'verified',
        'verified_by': adminId,
      };
      if (photoPath != null && photoPath.isNotEmpty) {
        updateData['photo_path'] = photoPath;
      }
      await _client.from('payments').update(updateData).eq('id', paymentId);
      await _client.from('bills').update({'status': 'lunas'}).eq('id', billId);
      return 'ok';
    } catch (e) {
      return e.toString();
    }
  }

  static Future<List<PaymentModel>> getAllPayments() async {
    var results = await _client.from('payments').select('''
      *,
      houses:house_id (house_number, users:user_id (name, address)),
      bills:bill_id (prev_meter, curr_meter, usage_m3, total_amount, period_month, period_year)
    ''').order('created_at', ascending: false);

    return results.map((r) {
      var house = r['houses'] as Map<String, dynamic>? ?? {};
      var user = house['users'] as Map<String, dynamic>? ?? {};
      var bill = r['bills'] as Map<String, dynamic>? ?? {};
      return PaymentModel.fromMap({
        ...r,
        'house_number': house['house_number'],
        'owner_name': user['name'],
        'address': user['address'],
        'prev_meter': bill['prev_meter'],
        'curr_meter': bill['curr_meter'],
        'usage_m3': bill['usage_m3'],
        'total_amount': bill['total_amount'],
        'period_month': bill['period_month'],
        'period_year': bill['period_year'],
      });
    }).toList();
  }

  static Future<Map<String, dynamic>?> getTarifBreakdown(double usageM3) async {
    var tariffs = await getTariffs();
    if (tariffs.isEmpty) return null;

    List<Map<String, dynamic>> details = [];
    double total = 0;
    double remaining = usageM3;

    for (var t in tariffs) {
      if (remaining <= 0) break;
      double tierMax = t.maxM3 ?? double.infinity;
      double tierRange = tierMax - t.minM3;
      double inTier = remaining > tierRange ? tierRange : remaining;
      double subtotal = inTier * t.pricePerM3;
      if (inTier > 0) {
        details.add({
          'label': t.label,
          'usage': inTier,
          'price': t.pricePerM3,
          'subtotal': subtotal,
        });
      }
      total += subtotal;
      remaining -= inTier;
    }

    return {'details': details, 'total': total};
  }
}
