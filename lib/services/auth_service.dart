import '../models/user_model.dart';
import '../models/payment_model.dart';
import 'supabase_service.dart';

class AuthService {
  static UserModel? currentUser;

  static Future<UserModel?> login(String username, String password) async {
    currentUser = await SupabaseService.login(username, password);
    return currentUser;
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    var result = await SupabaseService.register(userData);
    return result;
  }

  static Future<Map<String, dynamic>?> getDashboardData() async {
    if (currentUser == null) return null;

    var house = await SupabaseService.getHouseByUserId(currentUser!.id!);
    var currentBill = house != null ? await SupabaseService.getCurrentBill(house.id!) : null;
    var bills = house != null ? await SupabaseService.getBillsByHouseId(house.id!) : [];
    var chartData = house != null ? await SupabaseService.getChartData(house.id!) : <Map<String, dynamic>>[];
    var payments = house != null ? await SupabaseService.getPaymentsByHouseId(house.id!) : <PaymentModel>[];
    var settings = await SupabaseService.getSettings();

    return {
      'house': house,
      'currentBill': currentBill,
      'bills': bills,
      'chartData': chartData,
      'payments': payments,
      'settings': settings,
    };
  }

  static Future<String> updateProfile(int userId, Map<String, dynamic> data) async {
    var result = await SupabaseService.updateUser(userId, data);
    if (result == 'ok') {
      var user = await SupabaseService.getUserData(userId);
      if (user != null) {
        currentUser = user;
      }
    }
    return result;
  }

  static void logout() {
    currentUser = null;
  }
}
