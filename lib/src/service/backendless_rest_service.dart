import 'dart:convert' as convert;

import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:http/http.dart' as http;

class BackendlessRestService implements DBService {
  final String _key = '6564A49C-979E-46D4-9676-3F6483B24D78';
  final String _appId = '5515B768-7702-2402-FFEF-1899C3291D00';

  @override
  Future<List<UserRide>> getRides(EqUserType userType,
      {List<String>? geoHashes, bool toGeohash = true, int? limit}) async {
    final queryParameters = {
      'pageSize': '100',
      'where': 'eqToGeohash like \'ucftzx%\''
    };
    var url = Uri.https('eu-api.backendless.com', '$_appId/$_key/data/eqRides',
        queryParameters);
    var response = await http.get(url);
    var json = convert.jsonDecode(response.body);
    var jsonResults = json as List;
    // ignore: unnecessary_lambdas
    return jsonResults.map((e) => UserRide.fromJson(e)).toList();
  }

  @override
  Future<int> submitRide(UserRide ride) async {
    var url = Uri.https('eu-api.backendless.com', '$_appId/$_key/data/eqRides');
    await http.post(url, body: convert.jsonEncode(ride.toJson()));
    return 0;
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
