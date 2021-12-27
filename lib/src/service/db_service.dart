import 'package:equitare/src/service/backendless_service.dart';
import 'package:equitare/src/service/supabase_service.dart';

enum DBServiceType { backendless, supabase }

abstract class DBService {
  static const rideTable = 'eqRides';
  static const userTable = 'eqUsers';

  static DBService getDbService(DBServiceType type) {
    if (type == DBServiceType.backendless) return BackendlessService();

    return SupabaseService();
  }

  Future<void> setPassengerRide(PassengerRide ride);
  Future<void> deleteUserRides(int userId);
  Future<void> submitRide(PassengerRide ride);
  Future<List<PassengerRide>> getAllPassengerRides({List<String>? geoHashes});
  Future<List<PassengerRide>> getUserRides(int userId);
}
