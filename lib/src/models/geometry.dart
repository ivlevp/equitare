import 'package:equitare/src/models/location.dart';

class Geometry {
  final Location location;

  Geometry({required this.location});

  Geometry.empty() : location = Location.empty();

  factory Geometry.fromJson(Map<dynamic, dynamic> parsedJson) {
    return Geometry(location: Location.fromJson(parsedJson['location']));
  }

  Object toJson() => <String, dynamic> {'location': location.toJson()};
}
