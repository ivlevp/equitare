import 'dart:developer' as developer;

import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:supabase/supabase.dart';

class SupabaseService implements DBService {
  final SupabaseClient client = SupabaseClient(_url, _key);
  static const _url = 'https://axztcboqcqddlccvytgs.supabase.co';
  static const _key =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoic2VydmljZV9yb2xlIiwiaWF0IjoxNjQwODk0Njg0LCJleHAiOjE5NTY0NzA2ODR9.RsWRvn5DsgWwF2duBkk6ae1vEclkgJAlQ9rYjJJqm_c';

  String get _logSource => runtimeType.toString();

  @override
  Future<PostgrestResponse> setPassengerRide(UserRide ride) async {
    await deleteUserRides(ride.userId);
    return await submitRide(ride);
  }

  @override
  Future<PostgrestResponse> submitRide(UserRide ride) async {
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

  Future<List<UserRide>> _getRides(PostgrestFilterBuilder builder) async {
    PostgrestResponse list = await builder.execute();
    developer.log(list.data.toString(), name: _logSource);

    return list.data
        .map<UserRide>((e) => UserRide.fromJson(e!))
        .toList();
  }
}
