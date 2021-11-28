import 'package:equitare/src/models/location.dart';

class Geometry {
  final Location location;

  Geometry({required this.location});

  Geometry.empty() : location = Location.empty();

  Geometry.fromJson(Map<dynamic, dynamic> parsedJson)
      : location = Location.fromJson(parsedJson['location']);
}
