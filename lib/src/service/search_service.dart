import 'package:equitare/src/models/place.dart';

abstract class SearchService {
  Future<List<Place>> getAutocomplete(String query);

  Future<Place> getPlace(Place place);
}
