import 'dart:async';
import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
// ignore: unused_import
import 'package:equitare/src/service/dadata_place_service.dart';
import 'package:equitare/src/service/globals.dart';
// ignore: unused_import
import 'package:equitare/src/service/google_places_service.dart';
// ignore: unused_import
import 'package:equitare/src/service/mapbox_places_service.dart';
// ignore: unused_import
import 'package:equitare/src/service/openstreet_places_service.dart';
import 'package:equitare/src/service/search_service.dart';
import 'package:equitare/src/service/yandex_places_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

enum SearchServices { google, yandex, osm, mapbox, dadata }

class SearchBloc extends ChangeNotifier {
  SearchBloc(this._selectedPlace, this._currentLocation) {
    _setSearchService(SearchServices.values.byName(
        GetStorage().read('searchService') ?? SearchServices.google.name));

    _currentLocation.listen((location) {
      developer.log('New location: $location', name: _logSource);
      if (currentLocation.isEmpty != location.isEmpty) {
        currentLocation = location;
        notifyListeners();
        return;
      }
      currentLocation = location;
    });

    var h = GetStorage().read('history');
    if (h == null) return;

    try {
      var json = convert.jsonDecode(h) as List;
      suggestions =
          history = json.map((place) => Place.fromJson(place)).toList();
    } on Exception catch (e) {
      developer.log('Failed to load history', name: _logSource, error: e);
    }
  }

  late SearchService _searchService;
  late SearchServices searchService;
  final StreamSink<Place> _selectedPlace;
  final Stream<Location> _currentLocation;

  Location currentLocation = Location(lat: 0.0, lng: 0.0);
  String get _logSource => runtimeType.toString();

  List<Place> suggestions = [];
  List<Place> history = [];

  static final _where = 'Where to?'.tr;
  String _query = '';
  String hint = _where;

  void onQueryChanged(String query) async {
    if (query == _query || query.trim().length < 3) return;

    _query = query;
    Globals().setLoading(true);
    notifyListeners();

    try {
      suggestions =
          await _searchService.getAutocomplete(query, currentLocation);
    } on Exception catch (e) {
      developer.log('Failed to request autocomplete query',
          name: _logSource, error: e);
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

    Globals().setLoading(false);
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

      GetStorage().write('history', convert.jsonEncode(history));
    } on Exception catch (e) {
      developer.log('Failed to request autocomplete query $history',
          name: _logSource, error: e);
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

  void _setSearchService(SearchServices? service) {
    searchService = service ?? SearchServices.google;
    _searchService = _getSearchService(searchService);
  }

  void onSetSearchService(SearchServices? service) {
    _setSearchService(service);
    _query = '';
    suggestions.clear();
    history.clear();
    GetStorage().remove('history');
    GetStorage().write('searchService', searchService.name);
    notifyListeners();
  }

  SearchService _getSearchService(SearchServices searchService) {
    switch (searchService) {
      case SearchServices.google:
        return GooglePlacesService();
      case SearchServices.yandex:
        return YandexPlacesService();
      case SearchServices.osm:
        return OpenStreetPlacesService();
      case SearchServices.mapbox:
        return MapBoxPlacesService();
      case SearchServices.dadata:
        return DadataPlacesService();
    }
  }
}
