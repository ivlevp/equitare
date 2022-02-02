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
      return Future.error(response);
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
    developer.log('Query ${builder.url.query}', name: _logSource);
    if (list.error != null) developer.log('Result failure', name: _logSource, error: list.error);
    if (list.data == null) return [];
    return list.data.map<UserRide>((e) => UserRide.fromJson(e!)).toList();
  }

  @override
  Future<void> subscribeChat(
      int rideId, void Function(Map<String, dynamic>) callback) async {
    if (chatSubscription != null) {
      int o = await client.removeSubscription(chatSubscription!);
      developer.log('Removing subscription ${chatSubscription!.topic} $o',
          name: _logSource);
    }

    chatSubscription = client
        .from(
            '${DBService.messagesTable}:${EqDbColumn.eqRideId.name}=eq.$rideId')
        .on(sb.SupabaseEventTypes.insert, (payload) {
      if (payload.newRecord != null) callback(payload.newRecord!);
    }).subscribe((String event, {String? errorMsg}) {
      if (errorMsg != null) {
        developer.log('Failed to subscribe $event',
            name: _logSource, error: errorMsg);
      } else {
        developer.log('DB subscribe $event', name: _logSource);
      }
    });
    for (int i = 0; i < 10; ++i) {
      if (chatSubscription!.canPush()) return;
      await Future.delayed(const Duration(seconds: 1));
    }
    developer.log('DB subscription',
        name: _logSource, error: 'Failed to wait for push availability.');
  }

  @override
  Future<void> subscribeInvitation(
      int userId, void Function(Map<String, dynamic> p1) callback) async {
    if (invitationSubscription != null) {
      int o = await client.removeSubscription(invitationSubscription!);
      developer.log('Removing subscription ${invitationSubscription!.topic} $o',
          name: _logSource);
    }

    invitationSubscription = client
        .from(
            '${DBService.invitationsTable}:${EqDbColumn.eqOppId.name}=eq.$userId')
        .on(sb.SupabaseEventTypes.insert, (payload) {
      if (payload.newRecord != null) callback(payload.newRecord!);
    }).subscribe((String event, {String? errorMsg}) {
      if (errorMsg != null) {
        developer.log('Failed to subscribe $event',
            name: _logSource, error: errorMsg);
      } else {
        developer.log('DB subscribe $event', name: _logSource);
      }
    });
    for (int i = 0; i < 10; ++i) {
      if (invitationSubscription!.canPush()) return;
      await Future.delayed(const Duration(seconds: 1));
    }
    developer.log('DB subscription',
        name: _logSource, error: 'Failed to wait for push availability.');
  }

  @override
  Future<sb.PostgrestResponse> submitMessage(Map<String, dynamic> msg) async {
    final response =
        await client.from(DBService.messagesTable).insert(msg).execute();
    if (response.error != null) {
      developer.log('Failed to submit message',
          name: _logSource, error: response.error);
      Globals().showError('Failed to submit message.'.tr);
      return Future.error(response);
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
  Future<sb.PostgrestResponse> submitInvitation(int oppId, int rideId) async {
    final msg = {
      EqDbColumn.eqOwnerId.name: Globals().user.id,
      EqDbColumn.eqOppId.name: oppId,
      EqDbColumn.eqRideId.name: rideId,
      EqDbColumn.eqDate.name: DateTime.now().millisecondsSinceEpoch,
    };
    final response =
        await client.from(DBService.invitationsTable).insert(msg).execute();
    if (response.error != null) {
      developer.log('Failed to submit invitation',
          name: _logSource, error: response.error);
      Globals()
          .showError('Failed to submit invitation to $oppId for $rideId.'.tr);
      return Future.error(response);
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
    developer.log('Query ${builder.url.query}', name: _logSource);
    if (list.error != null) developer.log('Result failure', name: _logSource, error: list.error);
    if (list.data == null) return [];
    return list.data.map<Message>((e) => Message.fromJson(e!)).toList();
  }

  @override
  Future<User> getUser(int userId) async {
    final builder = client.from(DBService.userTable).select();
    builder.eq(EqDbColumn.eqId.name, userId);

    final sb.PostgrestResponse list = await builder.execute();
    developer.log('Query ${builder.url.query}', name: _logSource);
    if (list.error != null) developer.log('Result failure', name: _logSource, error: list.error);
    if (list.data == null) throw Exception('User not found');

    List<User> users = list.data.map<User>((e) => User.fromJson(e!)).toList();
    return users.first;
  }
}
