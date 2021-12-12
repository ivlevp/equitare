import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/viewport.dart';
import 'package:equitare/src/service/geo_math.dart';

class Geometry {
  Geometry({required this.location, required viewport}) : _viewport = viewport;

  Geometry.empty()
      : location = Location.empty(),
        _viewport = Viewport.empty();

  factory Geometry.fromJson(Map<dynamic, dynamic> parsedJson) => Geometry(
        viewport: Viewport.fromJson(parsedJson['viewport']),
        location: Location.fromJson(parsedJson['location']),
      );

  Object toJson() => <String, dynamic>{
        'location': location.toJson(),
        'viewport': _viewport.toJson()
      };

  final Location location;
  final Viewport _viewport;

  get viewport =>
      _viewport.isEmpty ? GeoMath.viewport(location, 100.0) : _viewport;
}
