import 'dart:async';
import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/service/google_places_service.dart';
//import 'package:equitare/src/service/openstreet_places_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchBloc extends ChangeNotifier {
  SearchBloc(this._selectedPlace, this._currentLocation) {
    _currentLocation.listen((location) {
      developer.log('New location: $location');
      if (currentLocation.isEmpty != location.isEmpty) {
        currentLocation = location;
        notifyListeners();
        return;
      }
      currentLocation = location;
    });

    SharedPreferences.getInstance().then((prefs) {
      var h = prefs.getString('history');
      if (h == null) return;

      var json = convert.jsonDecode(h) as List;
      suggestions =
          history = json.map((place) => Place.fromJson(place)).toList();
    });
  }

  final _searchService = GooglePlacesService(); /*OpenStreetPlacesService();*/
  final StreamSink<Place> _selectedPlace;
  final Stream<Location> _currentLocation;

  bool isLoading = false;
  Location currentLocation = Location(lat: 0, lng: 0);

  List<Place> suggestions = [];
  List<Place> history = [];

  static final _where = 'Where to?'.tr;
  String _query = '';
  String hint = _where;

  void onQueryChanged(String query) async {
    if (query == _query || query.trim().isEmpty) return;

    _query = query;
    isLoading = true;
    notifyListeners();

    try {
      suggestions =
          await _searchService.getAutocomplete(query, currentLocation);
    } on Exception catch (e) {
      developer.log('Failed to request autocomplete query $e');
      if (!Get.isSnackbarOpen) {
        Get.snackbar('Error'.tr, 'Failed to process request.'.tr,
            icon: const Icon(Icons.error_outline, color: Colors.redAccent),
            snackPosition: SnackPosition.BOTTOM);
      }
    }

    if (suggestions.isEmpty) {
      if (!Get.isSnackbarOpen) {
        Get.snackbar(query, 'Your search did not match any place.'.tr,
            icon: const Icon(Icons.info_outline, color: Colors.yellowAccent),
            snackPosition: SnackPosition.BOTTOM);
      }
    }

    isLoading = false;
    notifyListeners();
  }

  setSelectedPlace(Place place) async {
    try {
      var p = await _searchService.getPlace(place);
      hint = p.name;
      _selectedPlace.add(p);
      history.removeWhere((element) => element.id == p.id);
      history.insert(0, p);
      if (history.length > 5) history.removeLast();

      SharedPreferences.getInstance().then((prefs) {
        prefs.setString('history', convert.jsonEncode(history));
      });
    } on Exception catch (e) {
      developer.log('Failed to request autocomplete query $e');
      Get.snackbar('Error'.tr, 'Failed to process request.'.tr,
          icon: const Icon(Icons.error_outline, color: Colors.redAccent),
          snackPosition: SnackPosition.BOTTOM);
    }

    notifyListeners();
  }

  void clear() {
    hint = _where;
    suggestions = history;
    notifyListeners();
  }
}
