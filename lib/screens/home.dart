import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'detail.dart';

class HomePage extends StatefulWidget {
  final List<Country> favorites;
  final Function(Country) onToggleFavorite;
  final VoidCallback onToggleTheme; 

  const HomePage({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onToggleTheme,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Country>> countries;
  List<Country> allCountries = [];
  List<Country> filteredCountries = [];
  String searchQuery = '';
  bool sortAscending = true; 

  @override
  void initState() {
    super.initState();
    countries = fetchCountries();
  }

  Future<List<Country>> fetchCountries() async {
    final uri = Uri.parse('https://www.apicountries.com/countries');
    final request = await HttpClient().getUrl(uri);
    final response = await request.close();
    if (response.statusCode == 200) {
      final respBody = await response.transform(utf8.decoder).join();
      final List<dynamic> jsonData = jsonDecode(respBody);
      final list = jsonData.map((j) => Country.fromJson(j)).toList();
      setState(() {
        allCountries = list;
        filteredCountries = list;
      });
      return list;
    } else {
      throw Exception('Failed to load countries: ${response.statusCode}');
    }
  }

  void _filterCountries(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
      filteredCountries = allCountries
          .where((c) => c.name.toLowerCase().contains(searchQuery))
          .toList();
      _sortCountries(); 
    });
  }

  void _sortCountries() {
    filteredCountries.sort((a, b) => sortAscending
        ? a.name.compareTo(b.name)
        : b.name.compareTo(a.name));
  }

  bool _isFavorite(Country country) {
    return widget.favorites.contains(country);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Countries'),
        actions: [
          // 🔘 Tombol Sorting
          IconButton(
            icon: Icon(sortAscending ? Icons.sort_by_alpha : Icons.sort),
            tooltip: sortAscending ? 'Sort Z–A' : 'Sort A–Z',
            onPressed: () {
              setState(() {
                sortAscending = !sortAscending;
                _sortCountries();
              });
            },
          ),
          // 🌙 Tombol Ganti Tema
          IconButton(
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Toggle Theme',
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: FutureBuilder<List<Country>>(
        future: countries,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No countries found'));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search country...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: _filterCountries,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredCountries.length,
                  itemBuilder: (context, i) {
                    final country = filteredCountries[i];
                    final isFav = _isFavorite(country);
                    return Card(
                      child: ListTile(
                        leading: country.flagsPng != null
                            ? Image.network(country.flagsPng!, width: 50)
                            : const SizedBox(width: 50),
                        title: Text(country.name),
                        subtitle: Text(country.region),
                        trailing: IconButton(
                          icon: Icon(
                            isFav ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                          ),
                          onPressed: () {
                            widget.onToggleFavorite(country);
                            setState(() {});
                          },
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailPage(country: country),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class Country {
  final String name;
  final String region;
  final String? capital;
  final int population;
  final String? flagsPng;
  final List<String>? languages;
  final List<String>? currencies;

  Country({
    required this.name,
    required this.region,
    required this.population,
    this.capital,
    this.flagsPng,
    this.languages,
    this.currencies,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    List<String>? langs;
    if (json['languages'] != null) {
      langs =
          (json['languages'] as List).map((l) => l['name'].toString()).toList();
    }
    List<String>? cur;
    if (json['currencies'] != null) {
      cur =
          (json['currencies'] as List).map((c) => c['name'].toString()).toList();
    }
    return Country(
      name: json['name'] ?? 'N/A',
      region: json['region'] ?? 'N/A',
      population: json['population'] ?? 0,
      capital: json['capital'],
      flagsPng: json['flags'] != null ? json['flags']['png'] : null,
      languages: langs,
      currencies: cur,
    );
  }
}
