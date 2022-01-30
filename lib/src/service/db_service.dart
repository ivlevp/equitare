import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/backendless_service.dart';
import 'package:equitare/src/service/supabase_service.dart';

enum DBServiceType { backendless, supabase }

abstract class DBService {
  static const rideTable = 'eqRides';
  static const userTable = 'eqUsers';
  static const messagesTable = 'eqMessages';

  static DBService getDbService(DBServiceType type) {
    if (type == DBServiceType.backendless) return BackendlessService();

    return SupabaseService();
  }

  Future<int> setPassengerRide(UserRide ride);
  Future<void> deleteUserRides(int userId);
  Future<int> submitRide(UserRide ride);
  Future<List<UserRide>> getAllPassengerRides(
      {List<String>? geoHashes, int limit = 20});
  Future<List<UserRide>> getUserRides(int userId);

  Future<void> submitMessage(Map<String, dynamic> msg);
  Future<void> subscribeChat(int rideId, void Function(Map<String, dynamic>) callback);
}
