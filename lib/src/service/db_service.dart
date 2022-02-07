import 'package:equitare/src/models/message.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/backendless_service.dart';
import 'package:equitare/src/service/supabase_service.dart';

enum DBServiceType { backendless, supabase }

abstract class DBService {
  static const rideTable = 'eqRides';
  static const userTable = 'eqUsers';
  static const messagesTable = 'eqMessages';
  static const invitationsTable = 'eqInvitations';
  static const userLocationsTable = 'eqUserLocations';

  static DBService getDbService(DBServiceType type) {
    if (type == DBServiceType.backendless) return BackendlessService();

    return SupabaseService();
  }

  Future<int> setPassengerRide(UserRide ride);
  Future<int> updatePassengerRide(int userId, int driverRideId);
  Future<void> deleteUserRides(int userId);
  Future<int> submitRide(UserRide ride);
  Future<List<UserRide>> getRides(EqUserType userType,
      {List<String>? geoHashes, int limit = 20});
  Future<List<UserRide>> getUserRides(int userId);
  Future<UserRide> getUserRide(int rideId);
  Future<List<UserRide>> getPassengersForRide(int rideId);

  Future<User> getUser(int userId);

  Future<List<Message>> getMessages(int rideId);

  Future<void> submitLocation(String geoHash);
  Future<UserLocation> getUserLocation(int userId);
  Future<List<UserLocation>> getUserLocations(List<int> userIds);
  Future<void> submitInvitation(int oppId, int rideId, int rideIdOrig);
  Future<void> submitMessage(Map<String, dynamic> msg);
  Future<void> subscribeChatGlobal(int rideId, void Function(Map<String, dynamic>) callback);
  Future<void> subscribeInvitationGlobal(int userId, void Function(Map<String, dynamic>) callback);

  Future<List<Invitation>> getInvitations(int rideId);
  Future<void> deleteInvitation(int id);
}
