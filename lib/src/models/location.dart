class Location {
  Location({required this.lat, required this.lng});

  Location.empty()
      : lat = double.nan,
        lng = double.nan;

  factory Location.fromJson(Map<dynamic, dynamic> parsedJson) => Location(
      lat: parsedJson['lat'] ?? double.nan,
      lng: parsedJson['lng'] ?? double.nan);

  @override
  String toString() => toJson().toString();

  Object toJson() => <String, dynamic>{
        'lat': lat.isNaN ? null : lat,
        'lng': lng.isNaN ? null : lng
      };

  final double lat;
  final double lng;

  get isEmpty => lat.isNaN && lng.isNaN;
}
