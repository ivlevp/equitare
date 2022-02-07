import 'dart:developer' as developer;

import 'package:equitare/src/models/message.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:supabase/supabase.dart' as sb;

class SupabaseService implements DBService {
  SupabaseService() {
    //saveUsers();
  }
  final sb.SupabaseClient client = sb.SupabaseClient(_url, _key);
  sb.RealtimeSubscription? chatSubscription;
  sb.RealtimeSubscription? invitationSubscription;
  static const _url = 'https://axztcboqcqddlccvytgs.supabase.co';
  static const _key =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoic2VydmljZV9yb2xlIiwiaWF0IjoxNjQwODk0Njg0LCJleHAiOjE5NTY0NzA2ODR9.RsWRvn5DsgWwF2duBkk6ae1vEclkgJAlQ9rYjJJqm_c';

  String get _logSource => runtimeType.toString();

  @override
  Future<int> setPassengerRide(UserRide ride) async {
    await deleteUserRides(ride.userId);
    return await submitRide(ride);
  }

  @override
  Future<int> submitRide(UserRide ride) async {
    final response =
        await client.from(DBService.rideTable).insert(ride.toJson()).execute();
    if (response.error != null) {
      Globals().showError('Failed to process request.'.tr);
      throw Exception(response.error);
    }
    return response.data[0][EqDbColumn.eqId.name];
  }

  @override
  Future<void> deleteUserRides(int userId) async {
    await client
        .from(DBService.rideTable)
        .delete()
        .eq(EqDbColumn.eqUserId.name, userId)
        .execute();
  }

  @override
  Future<List<UserRide>> getUserRides(int userId) async {
    final builder = client
        .from(DBService.rideTable)
        .select()
        .eq(EqDbColumn.eqUserId.name, userId);

    return await _getRides(builder);
  }

  @override
  Future<List<UserRide>> getRides(EqUserType userType,
      {List<String>? geoHashes, int limit = 20}) async {
    final builder = client.from(DBService.rideTable).select();
    builder.eq(EqDbColumn.eqUserType.name, userType.index).limit(limit);
    if (geoHashes != null) {
      String or =
          '${EqDbColumn.eqToGeohash.name}.like.${geoHashes.join('%,${EqDbColumn.eqToGeohash.name}.like.')}%';
      builder.or(or);
    }

    return await _getRides(builder);
  }

  Future<List<UserRide>> _getRides(sb.PostgrestFilterBuilder builder) async {
    sb.PostgrestResponse list = await builder.execute();
    developer.log('_getRides() query ${builder.url.query}', name: _logSource);
    if (list.error != null) {
      developer.log('Result failure', name: _logSource, error: list.error);
    }
    if (list.data == null) return [];
    return list.data.map<UserRide>((e) => UserRide.fromJson(e!)).toList();
  }

  @override
  Future<void> subscribeChatGlobal(
      int _, void Function(Map<String, dynamic>) callback) async {
    if (chatSubscription != null) {
      int o = await client.removeSubscription(chatSubscription!);
      developer.log('Removing subscription ${chatSubscription!.topic} $o',
          name: _logSource);
    }

    chatSubscription = client
        .from(DBService.messagesTable)
        .on(sb.SupabaseEventTypes.insert, (payload) {
      if (payload.newRecord != null) callback(payload.newRecord!);
    }).subscribe((String event, {String? errorMsg}) {
      if (errorMsg != null) {
        developer.log('Failed to subscribe chat $event',
            name: _logSource, error: errorMsg);
      } else {
        developer.log('DB subscribe $event', name: _logSource);
      }
    });
    for (int i = 0; i < 10; ++i) {
      if (chatSubscription!.canPush()) return;
      await Future.delayed(const Duration(seconds: 1));
    }
    developer.log('DB chat subscription',
        name: _logSource,
        error: 'Failed to wait for push availability on chat.');
  }

  @override
  Future<void> subscribeInvitationGlobal(
      int _, void Function(Map<String, dynamic> p1) callback) async {
    if (invitationSubscription != null) {
      int o = await client.removeSubscription(invitationSubscription!);
      developer.log('Removing subscription ${invitationSubscription!.topic} $o',
          name: _logSource);
    }

    invitationSubscription = client
        .from(DBService.invitationsTable)
        .on(sb.SupabaseEventTypes.insert, (payload) {
      if (payload.newRecord != null) callback(payload.newRecord!);
    }).subscribe((String event, {String? errorMsg}) {
      if (errorMsg == null) {
        developer.log('DB invitation subscribe $event', name: _logSource);
      } else {
        developer.log('Failed to subscribe invitation $event',
            name: _logSource, error: errorMsg);
      }
    });
    for (int i = 0; i < 10; ++i) {
      if (invitationSubscription!.canPush()) return;
      await Future.delayed(const Duration(seconds: 1));
    }

    developer.log('DB subscription',
        name: _logSource,
        error: 'Failed to wait for push availability on invitation.');
  }

  @override
  Future<sb.PostgrestResponse> submitMessage(Map<String, dynamic> msg) async {
    final response =
        await client.from(DBService.messagesTable).insert(msg).execute();
    if (response.error != null) {
      Globals().showError('Failed to submit message.'.tr);
      throw Exception(response.error);
    }
    return response;
  }

  void saveUsers() async {
    for (var user in EqUser.values) {
      final u = User(
          id: user.index,
          type:
              user == EqUser.driver ? EqUserType.driver : EqUserType.passenger,
          status: EqUserStatus.ok,
          name: user.name,
          created: DateTime.now(),
          updated: DateTime.now());
      developer.log('Creating user ${u.toJson()}', name: _logSource);
      try {
        await client.from(DBService.userTable).insert(u.toJson()).execute();
        developer.log('User created', name: _logSource);
      } on Exception catch (e) {
        developer.log('Failed to save user $user', name: _logSource, error: e);
      }
    }
  }

  @override
  Future<sb.PostgrestResponse> submitInvitation(
      int oppId, int rideId, int rideIdOrig) async {
    final msg = {
      EqDbColumn.eqOwnerId.name: Globals().user.id,
      EqDbColumn.eqOppId.name: oppId,
      EqDbColumn.eqRideId.name: rideId,
      EqDbColumn.eqRideIdOrig.name: rideIdOrig,
      EqDbColumn.eqDate.name: DateTime.now().millisecondsSinceEpoch,
    };
    final response =
        await client.from(DBService.invitationsTable).insert(msg).execute();
    if (response.error != null) {
      Globals()
          .showError('Failed to submit invitation to $oppId for $rideId.'.tr);
      throw Exception(response.error);
    }
    return response;
  }

  @override
  Future<UserRide> getUserRide(int rideId) async {
    final builder = client.from(DBService.rideTable).select();
    builder.eq(EqDbColumn.eqId.name, rideId);

    final rides = await _getRides(builder);
    if (rides.isEmpty) throw Exception('Ride not found');

    return rides.first;
  }

  @override
  Future<List<Message>> getMessages(int rideId) async {
    final builder = client.from(DBService.messagesTable).select();
    builder.eq(EqDbColumn.eqRideId.name, rideId);
    final sb.PostgrestResponse list = await builder.execute();
    developer.log('getMessages() query ${builder.url.query}', name: _logSource);
    if (list.error != null) {
      developer.log('Result failure', name: _logSource, error: list.error);
    }
    if (list.data == null) return [];
    return list.data.map<Message>((e) => Message.fromJson(e!)).toList();
  }

  @override
  Future<User> getUser(int userId) async {
    final builder = client.from(DBService.userTable).select();
    builder.eq(EqDbColumn.eqId.name, userId);

    final sb.PostgrestResponse list = await builder.execute();
    developer.log('getUser() query ${builder.url.query}', name: _logSource);
    if (list.error != null) {
      developer.log('Result failure', name: _logSource, error: list.error);
    }
    if (list.data == null) throw Exception('User not found');

    List<User> users = list.data.map<User>((e) => User.fromJson(e!)).toList();
    return users.first;
  }

  @override
  Future<int> updatePassengerRide(int userId, int driverRideId) async {
    final response = await client
        .from(DBService.rideTable)
        .update({EqDbColumn.eqDriverRideId.name: driverRideId})
        .eq(EqDbColumn.eqUserId.name, userId)
        .execute();
    if (response.error != null) {
      Globals().showError('Failed to update passenger ride.'.tr);
      throw Exception(response.error);
    }
    return response.data[0][EqDbColumn.eqId.name];
  }

  @override
  Future<void> submitLocation(String geoHash) async {
    UserLocation location = UserLocation(
        date: DateTime.now(), userId: Globals().user.id, fromGeohash: geoHash);
    final response = await client
        .from(DBService.userLocationsTable)
        .upsert(location.toJson(), onConflict: EqDbColumn.eqUserId.name)
        .execute();
    developer.log('submitLocation() $location');

    if (response.error != null) {
      Globals().showError('Failed to process request.'.tr);
      throw Exception(response.error);
    }
    return response.data[0][EqDbColumn.eqId.name];
  }

  @override
  Future<UserLocation> getUserLocation(int userId) async {
    final builder = client.from(DBService.userLocationsTable).select();
    builder.eq(EqDbColumn.eqUserId.name, userId);

    sb.PostgrestResponse list = await builder.execute();
    if (list.data == null || list.data.isEmpty) {
      throw Exception('User location not found');
    }

    return UserLocation.fromJson(list.data[0]);
  }

  @override
  Future<List<UserLocation>> getUserLocations(List<int> userIds) async {
    if (userIds.isEmpty) return [];
    final builder = client.from(DBService.userLocationsTable).select();
    String or =
        '${EqDbColumn.eqUserId.name}.eq.${userIds.join(',${EqDbColumn.eqUserId.name}.eq.')}';
    builder.or(or);
    developer.log('getUserLocations() query ${builder.url.query}',
        name: _logSource);

    sb.PostgrestResponse list = await builder.execute();
    if (list.data == null || list.data.isEmpty) return [];

    return list.data
        .map<UserLocation>((e) => UserLocation.fromJson(e!))
        .toList();
  }

  @override
  Future<List<UserRide>> getPassengersForRide(int rideId) async {
    final builder = client
        .from(DBService.rideTable)
        .select()
        .eq(EqDbColumn.eqDriverRideId.name, rideId);

    return await _getRides(builder);
  }

  @override
  Future<List<Invitation>> getInvitations(int rideId) async {
    final builder = client.from(DBService.invitationsTable).select();
    builder.eq(EqDbColumn.eqRideId.name, rideId);

    sb.PostgrestResponse list = await builder.execute();
    if (list.data == null || list.data.isEmpty) return [];

    return list.data.map<Invitation>((e) => Invitation.fromJson(e!)).toList();
  }

  @override
  Future<void> deleteInvitation(int id) async {
    await client
        .from(DBService.invitationsTable)
        .delete()
        .eq(EqDbColumn.eqId.name, id)
        .execute();
  }
}
