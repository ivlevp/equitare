import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:equitare/src/service/backendless_service.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:http/http.dart' as http;

class BackendlessRestService implements DBService {
  final String _key = '6564A49C-979E-46D4-9676-3F6483B24D78';
  final String _appId = '5515B768-7702-2402-FFEF-1899C3291D00';

  @override
  Future<List<PassengerRide>> getAllPassengerRides({List<String>? geoHashes}) async {
    final queryParameters = {
      'pageSize': '100',
      'where': 'eqToGeohash like \'ucftzx%\''
    };
    var url = Uri.https('eu-api.backendless.com', '$_appId/$_key/data/eqRides', queryParameters);
    var response = await http.get(url);
    var json = convert.jsonDecode(response.body);
    developer.log(url.toString());
    developer.log(response.body);
    var jsonResults = json as List;
    // ignore: unnecessary_lambdas
    return jsonResults.map((e) => PassengerRide.fromJson(e)).toList();
  }

  @override
  Future<void> submitRide(PassengerRide ride) async {
    var url = Uri.https('eu-api.backendless.com', '$_appId/$_key/data/eqRides');
    http.Response response = await http.post(url, body: convert.jsonEncode(ride.toJson()));
    developer.log(response.body);
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
