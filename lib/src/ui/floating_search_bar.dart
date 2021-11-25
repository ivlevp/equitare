import 'package:flutter/material.dart';
import 'package:material_floating_search_bar/material_floating_search_bar.dart';

Widget buildFloatingSearchBar() {
  final controller = FloatingSearchBarController();
  controller.show();

  final actions = [
    FloatingSearchBarAction(
      showIfOpened: false,
      child: CircularButton(
        icon: const Icon(Icons.place),
        onPressed: () {},
      ),
    ),
    FloatingSearchBarAction.searchToClear(
      showIfClosed: false,
    ),
  ];

  return FloatingSearchBar(
    hint: 'Куда?',
    automaticallyImplyBackButton: false,
    controller: controller,
    clearQueryOnClose: true,
    iconColor: Colors.grey,
    transitionDuration: const Duration(milliseconds: 800),
    transitionCurve: Curves.easeInOutCubic,
    physics: const BouncingScrollPhysics(),
    actions: actions,
    progress: true,
    debounceDelay: const Duration(milliseconds: 500),
    onQueryChanged: (String query) {},
    scrollPadding: EdgeInsets.zero,
    transition: SlideFadeFloatingSearchBarTransition(spacing: 16),
    builder: (context, _) => buildFloatingSearchBarBody(),
  );
}

Widget buildFloatingSearchBarBody() {
  return ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Material(
      color: Colors.white,
      elevation: 4.0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: Colors.accents.map((color) {
          return Container(height: 40, color: color);
        }).toList(),
      ),
    ),
  );
}
