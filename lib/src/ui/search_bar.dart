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
    final actions = [
      FloatingSearchBarAction(
        child: CircularButton(
            icon: const Icon(Icons.gps_fixed_rounded),
            onPressed: () {
              Provider.of<SearchBloc>(context, listen: false).clear();
              onGoHome();
            }),
      ),
      FloatingSearchBarAction.searchToClear(
        showIfClosed: false,
      ),
    ];

    return Consumer<SearchBloc>(
        builder: (_, searchBloc, __) => FloatingSearchBar(
              hint: searchBloc.hint,
              automaticallyImplyBackButton: false,
              clearQueryOnClose: true,
              iconColor: Colors.grey,
              transitionDuration: const Duration(milliseconds: 800),
              transitionCurve: Curves.easeInOutCubic,
              physics: const BouncingScrollPhysics(),
              actions: actions,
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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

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
                    child: searchBloc.suggestions == searchBloc.history
                        ? const Icon(Icons.history, key: Key('history'))
                        : const Icon(Icons.place, key: Key('place')),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: textTheme.subtitle1,
                      ),
                      const SizedBox(height: 2),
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
}
