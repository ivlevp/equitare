import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';

abstract class SearchService {
  Future<List<Place>> getAutocomplete(String query, Location location);

  Future<Place> getPlace(Place place);
}
