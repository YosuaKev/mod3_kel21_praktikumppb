import 'package:flutter/material.dart';
import '../screens/home.dart';
import '../screens/profile.dart';
import '../screens/favorites.dart';

class NavigationPage extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const NavigationPage({
    super.key,
    required this.onToggleTheme,
  });

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int _currentIndex = 0;
  final List<Country> _favoriteCountries = [];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _toggleFavorite(Country country) {
    setState(() {
      // kalau sudah ada → hapus, kalau belum → tambah
      if (_favoriteCountries.contains(country)) {
        _favoriteCountries.remove(country);
      } else {
        _favoriteCountries.add(country);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(
        favorites: _favoriteCountries,
        onToggleFavorite: _toggleFavorite,
        onToggleTheme: widget.onToggleTheme,
      ),
      FavoritesPage(
        favorites: _favoriteCountries,
        onToggleFavorite: _toggleFavorite,
      ),
      ProfilePage(onHomeTap: () => _onTabTapped(0)),
    ];

    return Scaffold(
      body: IndexedStack(
        // ini penting supaya state Home tetap hidup dan tidak reset
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
