class Location {
  final double lat;
  final double lng;

  Location({required this.lat, required this.lng});

  Location.empty()
      : lat = 0,
        lng = 0;

  factory Location.fromJson(Map<dynamic, dynamic> parsedJson) {
    return Location(lat: parsedJson['lat'], lng: parsedJson['lng']);
  }

  Object toJson() => <String, dynamic>{'lat': lat, 'lng': lng};
}
