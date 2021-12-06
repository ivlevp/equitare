import 'package:equitare/src/bloc/search_bloc.dart';
import 'package:equitare/src/models/place.dart';
import 'package:flutter/material.dart';
import 'package:implicitly_animated_reorderable_list/implicitly_animated_reorderable_list.dart';
import 'package:implicitly_animated_reorderable_list/transitions.dart';
import 'package:material_floating_search_bar/material_floating_search_bar.dart';
import 'package:provider/provider.dart';

class SearchBar extends StatelessWidget {
  final VoidCallback onGoHome;

  const SearchBar({Key? key, required this.onGoHome}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchBloc>(
        builder: (_, searchBloc, __) => FloatingSearchBar(
              hint: searchBloc.hint,
              automaticallyImplyBackButton: false,
              clearQueryOnClose: true,
              iconColor: Colors.grey,
              transitionDuration: const Duration(milliseconds: 800),
              transitionCurve: Curves.easeInOutCubic,
              physics: const BouncingScrollPhysics(),
              actions: [
                FloatingSearchBarAction(
                  child: CircularButton(
                      icon: searchBloc.currentLocation.isEmpty
                          ? const Icon(Icons.gps_off_outlined)
                          : const Icon(Icons.gps_fixed_outlined),
                      onPressed: () {
                        searchBloc.clear();
                        onGoHome();
                      }),
                ),
                FloatingSearchBarAction.searchToClear(
                  showIfClosed: false,
                ),
              ],
              progress: searchBloc.isLoading,
              debounceDelay: const Duration(milliseconds: 500),
              onQueryChanged: searchBloc.onQueryChanged,
              scrollPadding: EdgeInsets.zero,
              transition: SlideFadeFloatingSearchBarTransition(spacing: 16),
              builder: (_, __) => buildExpandableBody(searchBloc),
            ));
  }

  Widget buildExpandableBody(SearchBloc model) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: ImplicitlyAnimatedList<Place>(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          items: model.suggestions,
          insertDuration: const Duration(milliseconds: 700),
          itemBuilder: (context, animation, item, i) {
            return SizeFadeTransition(
              animation: animation,
              child: buildItem(context, item),
            );
          },
          updateItemBuilder: (context, animation, item) {
            return FadeTransition(
              opacity: animation,
              child: buildItem(context, item),
            );
          },
          areItemsTheSame: (a, b) => a == b,
        ),
      ),
    );
  }

  Widget buildItem(BuildContext context, Place place) {
    final textTheme = Theme.of(context).textTheme;

    final searchBloc = Provider.of<SearchBloc>(context, listen: false);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {
            FloatingSearchBar.of(context)!.close();
            Future.delayed(
              const Duration(milliseconds: 500),
              () {
                searchBloc.setSelectedPlace(place);
              },
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: Icon(searchBloc.suggestions == searchBloc.history
                        ? Icons.history
                        : _iconForPlace(place)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (place.name.isNotEmpty) ...[
                        Text(
                          place.name,
                          style: textTheme.subtitle1,
                        ),
                        const SizedBox(height: 2)
                      ],
                      Text(
                        place.level2Address,
                        style: textTheme.bodyText2!
                            .copyWith(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (searchBloc.suggestions.isNotEmpty &&
            place != searchBloc.suggestions.last)
          const Divider(height: 0),
      ],
    );
  }

  static IconData _iconForPlace(Place place) {
    switch (place.type) {
      case PlaceType.bus_station:
        return Icons.directions_bus_outlined;
      case PlaceType.light_rail_station:
        return Icons.tram_outlined;
      case PlaceType.subway_station:
        return Icons.directions_subway_outlined;
      case PlaceType.train_station:
        return Icons.directions_train_outlined;
      case PlaceType.transit_station:
        return Icons.directions_transit_outlined;
      case PlaceType.airport:
        return Icons.local_airport_outlined;
      case PlaceType.local_government_office:
        return Icons.verified_outlined;
      case PlaceType.park:
        return Icons.park_outlined;
      case PlaceType.establishment:
        return Icons.business_outlined;
      case PlaceType.lodging:
        return Icons.hotel_outlined;
      case PlaceType.post_office:
        return Icons.local_post_office_outlined;
      case PlaceType.zoo:
        return Icons.pets_outlined;
      case PlaceType.tourist_attraction:
        return Icons.attractions_outlined;
      case PlaceType.point_of_interest:
        return Icons.photo_camera_outlined;
      case PlaceType.place:
      case PlaceType.locality:
    }
    return Icons.place_outlined;
  }
}
