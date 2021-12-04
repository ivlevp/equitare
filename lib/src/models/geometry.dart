import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/viewport.dart';

class Geometry {
  final Location location;
  final Viewport viewport;

  Geometry({required this.location, required this.viewport});

  Geometry.empty()
      : location = Location.empty(),
        viewport = Viewport.empty();

  factory Geometry.fromJson(Map<dynamic, dynamic> parsedJson) {
    return Geometry(
        location: Location.fromJson(parsedJson['location']),
        viewport: Viewport.fromJson(parsedJson['viewport']));
  }

  Object toJson() => <String, dynamic>{
        'location': location.toJson(),
        'viewport': viewport.toJson()
      };
}
