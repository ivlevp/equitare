import 'package:equitare/src/bloc/search_bloc.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:flutter/material.dart';
import 'package:implicitly_animated_reorderable_list_2/implicitly_animated_reorderable_list_2.dart';
import 'package:implicitly_animated_reorderable_list_2/transitions.dart';
import 'package:material_floating_search_bar_2/material_floating_search_bar_2.dart';
import 'package:provider/provider.dart';

class SearchBar extends StatelessWidget {
  const SearchBar({Key? key, required this.onGoHome}) : super(key: key);

  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) => Consumer<SearchBloc>(
      builder: (_, searchBloc, __) => FloatingSearchBar(
            hint: searchBloc.hint,
            automaticallyImplyBackButton: false,
            clearQueryOnClose: true,
            iconColor: Colors.grey,
            transitionDuration: const Duration(milliseconds: 800),
            transitionCurve: Curves.easeInOutCubic,
            physics: const BouncingScrollPhysics(),
            actions: [
              Icon(Globals().user.isDriver
                  ? Icons.drive_eta_outlined
                  : Icons.person_outlined),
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
            progress: Globals().isLoading,
            debounceDelay: const Duration(milliseconds: 1000),
            onQueryChanged: searchBloc.onQueryChanged,
            scrollPadding: EdgeInsets.zero,
            transition: SlideFadeFloatingSearchBarTransition(spacing: 16),
            builder: (_, __) => buildExpandableBody(searchBloc),
          ));

  Widget buildExpandableBody(SearchBloc model) => Container(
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
            itemBuilder: (context, animation, item, i) => SizeFadeTransition(
              animation: animation,
              child: buildItem(context, item),
            ),
            updateItemBuilder: (context, animation, item) => FadeTransition(
              opacity: animation,
              child: buildItem(context, item),
            ),
            areItemsTheSame: (a, b) => a == b,
          ),
        ),
      );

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
                    child: Icon(
                        searchBloc.suggestions == searchBloc.history
                            ? Icons.saved_search_outlined
                            : _iconForPlace(place),
                        color: Colors.grey.shade600),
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
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2)
                      ],
                      Text(
                        place.level2Address,
                        style: textTheme.bodyMedium!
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
      case PlaceType.spa:
        return Icons.spa_outlined;
      case PlaceType.bar:
        return Icons.sports_bar_outlined;
      case PlaceType.supermarket:
        return Icons.shopping_cart_outlined;
      case PlaceType.sport:
        return Icons.sports_volleyball_outlined;
      case PlaceType.stadium:
        return Icons.sports_soccer_outlined;
      case PlaceType.police:
        return Icons.local_police_outlined;
      case PlaceType.light_rail_station:
        return Icons.tram_outlined;
      case PlaceType.subway_station:
        return Icons.subway_outlined;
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
      case PlaceType.cafe:
        return Icons.local_cafe_outlined;
      case PlaceType.restaurant:
        return Icons.restaurant_outlined;
      case PlaceType.zoo:
        return Icons.pets_outlined;
      case PlaceType.shopping_mall:
        return Icons.local_mall_outlined;
      case PlaceType.bank:
        return Icons.account_balance_outlined;
      case PlaceType.school:
      case PlaceType.university:
        return Icons.school_outlined;
      case PlaceType.tourist_attraction:
        return Icons.attractions_outlined;
      case PlaceType.point_of_interest:
      case PlaceType.place:
      case PlaceType.locality:
    }
    return Icons.circle_outlined;
  }
}
