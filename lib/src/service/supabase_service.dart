import 'dart:developer' as developer;

import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:supabase/supabase.dart' as sb;

class SupabaseService implements DBService {
  SupabaseService() {
//    saveUsers();
  }
  final sb.SupabaseClient client = sb.SupabaseClient(_url, _key);
  static const _url = 'https://axztcboqcqddlccvytgs.supabase.co';
  static const _key =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoic2VydmljZV9yb2xlIiwiaWF0IjoxNjQwODk0Njg0LCJleHAiOjE5NTY0NzA2ODR9.RsWRvn5DsgWwF2duBkk6ae1vEclkgJAlQ9rYjJJqm_c';

  String get _logSource => runtimeType.toString();

  @override
  Future<sb.PostgrestResponse> setPassengerRide(UserRide ride) async {
    await deleteUserRides(ride.userId);
    return await submitRide(ride);
  }

  @override
  Future<sb.PostgrestResponse> submitRide(UserRide ride) async {
    final response =
        await client.from(DBService.rideTable).insert(ride.toJson()).execute();
    return response;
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
  Future<List<UserRide>> getAllPassengerRides(
      {List<String>? geoHashes, int limit = 20}) async {
    final builder = client.from(DBService.rideTable).select();
    builder
        .eq(EqDbColumn.eqUserType.name, EqUserType.passenger.index)
        .limit(limit);
    if (geoHashes != null) {
      String or =
          '${EqDbColumn.eqToGeohash.name}.like.${geoHashes.join('%,${EqDbColumn.eqToGeohash.name}.like.')}%';
      builder.or(or);
    }

    return await _getRides(builder);
  }

  Future<List<UserRide>> _getRides(sb.PostgrestFilterBuilder builder) async {
    sb.PostgrestResponse list = await builder.execute();
    developer.log(list.data.toString(), name: _logSource);

    return list.data.map<UserRide>((e) => UserRide.fromJson(e!)).toList();
  }

  @override
  void subscribeChat(void Function(Map<String, dynamic>) callback) {
    client.from(DBService.messagesTable).on(sb.SupabaseEventTypes.insert,
        (payload) {
      if (payload.newRecord != null) callback(payload.newRecord!);
    }).subscribe((String event, {String? errorMsg}) {
      developer.log('Failed to subscribe $event',
          name: _logSource, error: errorMsg);
    });
  }

  @override
  Future<sb.PostgrestResponse> submitMessage(Map<String, dynamic> msg) async {
    final response =
        await client.from(DBService.messagesTable).insert(msg).execute();
    return response;
  }

  void saveUsers() async {
    for (var user in EqUser.values) {
      var u = User(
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
}
