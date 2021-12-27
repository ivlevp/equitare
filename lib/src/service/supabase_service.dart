import 'dart:developer' as developer;

import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/backendless_service.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:supabase/supabase.dart';

class SupabaseService implements DBService {
  final SupabaseClient client = SupabaseClient(_url, _key);
  static const _url = 'https://wkejanaxgakxdicgktpu.supabase.co';
  static const _key =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoic2VydmljZV9yb2xlIiwiaWF0IjoxNjQwNTM0NjQ0LCJleHAiOjE5NTYxMTA2NDR9.F3RYkLFqUx8WsRRXRXB8G5MW5c_shmMKU23bXjwdlqY';

  String get _logSource => runtimeType.toString();

  @override
  Future<PostgrestResponse> setPassengerRide(PassengerRide ride) async {
    await deleteUserRides(ride.userId);
    return await submitRide(ride);
  }

  @override
  Future<PostgrestResponse> submitRide(PassengerRide ride) async {
    final response = await client
        .from(DBService.rideTable)
        .insert(ride.toJson())
        .execute();
    developer.log(response.data.toString());
    return response;
  }

  @override
  Future<void> deleteUserRides(int userId) async {
    final response = await client
        .from(DBService.rideTable)
        .delete()
        .eq(EqDbColumn.eqUserId.name, userId)
        .execute();
    developer.log(response.data.toString());
  }

  @override
  Future<List<PassengerRide>> getUserRides(int userId) async {
    final builder = client
        .from(DBService.rideTable)
        .select()
        .eq(EqDbColumn.eqUserId.name, userId);

    return await _getRides(builder);
  }

  @override
  Future<List<PassengerRide>> getAllPassengerRides(
      {List<String>? geoHashes}) async {
    final builder = client.from(DBService.rideTable).select();
    builder.eq(EqDbColumn.eqUserType.name, EqUserType.passenger.index);
    if (geoHashes != null) {
      String or =
          '${EqDbColumn.eqToGeohash.name}.like.${geoHashes.join('%,${EqDbColumn.eqToGeohash.name}.like.')}%';
      developer.log(or, name: _logSource);
      builder.or(or);
    }

    return await _getRides(builder);
  }

  Future<List<PassengerRide>> _getRides(PostgrestFilterBuilder builder) async {
    PostgrestResponse list = await builder.execute();
    developer.log(list.data.toString(), name: _logSource);

    return list.data
        .map<PassengerRide>((e) => PassengerRide.fromJson(e!))
        .toList();
  }
}
