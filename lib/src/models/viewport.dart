import 'package:equitare/src/models/location.dart';

class Viewport {
  Viewport({required this.northeast, required this.southwest});

  Viewport.empty()
      : northeast = Location.empty(),
        southwest = Location.empty();

  factory Viewport.fromJson(Map<dynamic, dynamic> parsedJson) => Viewport(
      northeast: Location.fromJson(parsedJson['northeast']),
      southwest: Location.fromJson(parsedJson['southwest']));

  Object toJson() => <String, dynamic>{
        'northeast': northeast.toJson(),
        'southwest': southwest.toJson()
      };

  get isEmpty => northeast.isEmpty || southwest.isEmpty;

  final Location northeast;
  final Location southwest;
}
