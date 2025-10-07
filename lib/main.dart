import 'package:flutter/material.dart';
import 'screens/home.dart';
import 'screens/favorites.dart';
import 'screens/profile.dart';

void main() => runApp(const CountryApp());

class CountryApp extends StatefulWidget {
  const CountryApp({super.key});

  @override
  State<CountryApp> createState() => _CountryAppState();
}

class _CountryAppState extends State<CountryApp> {
  bool _isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Countries App',
      theme: _isDark ? ThemeData.dark() : ThemeData.light(),
      home: MainPage(
        isDark: _isDark,
        onToggleTheme: () => setState(() => _isDark = !_isDark),
      ),
    );
  }
}

class MainPage extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const MainPage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  List<Country> favorites = [];

  void _toggleFavorite(Country country) {
    setState(() {
      if (favorites.contains(country)) {
        favorites.remove(country);
      } else {
        favorites.add(country);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        favorites: favorites,
        onToggleFavorite: _toggleFavorite,
        onToggleTheme: widget.onToggleTheme,
      ),
      FavoritesPage(
        favorites: favorites,
        onToggleFavorite: _toggleFavorite,
      ),
      ProfilePage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.public), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
