import 'package:flutter/foundation.dart';

/// Bottom-tab index, selected menu tab, search text and favourites.
class AppState extends ChangeNotifier {
  int tab = 0; // 0 Home, 1 Menu, 2 Messages, 3 Cart, 4 Profile
  String menuTab = 'All';
  final Set<int> favorites = {};

  void goTab(int i) {
    tab = i;
    notifyListeners();
  }

  void openMenu(String category) {
    menuTab = category;
    tab = 1;
    notifyListeners();
  }

  void setMenuTab(String t) {
    menuTab = t;
    notifyListeners();
  }

  bool isFavorite(int id) => favorites.contains(id);

  void toggleFavorite(int id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners();
  }
}
