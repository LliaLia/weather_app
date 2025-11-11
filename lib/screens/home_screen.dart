// ignore_for_file: empty_catches, use_build_context_synchronously

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import '../providers/weather_provider.dart';
import '../widgets/hourly_forecast_chart.dart';
import '../widgets/daily_forecast_list.dart';
import '../widgets/weather_detail_grid.dart';
import '../widgets/health_safety_section.dart';
import '../utils/constants.dart';

class CountryData {
  final String name;
  final String code;
  CountryData({required this.name, required this.code});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  List<CountryData> _countries = [];
  CountryData? _selectedCountry;
  String? _currentCity;
  bool _isGettingLocation = false;
  bool _isFetchingCountries = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchCountries();
  }

  Future<void> _fetchCountries() async {
    setState(() { _isFetchingCountries = true; });
    try {
      final response = await http.get(Uri.parse('https://countriesnow.space/api/v0.1/countries/iso'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _countries = (data['data'] as List)
            .map((c) => CountryData(
                name: c['name'] ?? '',
                code: c['Iso2'] ?? '',
              ))
            .where((item) => item.name.isNotEmpty && item.code.isNotEmpty)
            .toList();
        _countries.sort((a, b) => a.name.compareTo(b.name));
        _selectedCountry = _countries.firstWhere(
          (e) => e.name == 'Indonesia',
          orElse: () => _countries.first,
        );
      }
    } catch (_) {}
    setState(() { _isFetchingCountries = false; });
  }

  Future<List<String>> _fetchCitiesForCountry(String countryName) async {
    const url = 'https://countriesnow.space/api/v0.1/countries/cities';
    try {
      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode({'country': countryName}),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['error'] == false) {
          return List<String>.from(body['data']);
        }
      }
    } catch (e) {}
    return [];
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        String? countryName = placemarks[0].country;
        String? city = placemarks[0].locality ?? placemarks[0].administrativeArea;
        CountryData? match = _countries.firstWhere(
          (c) => c.name.toLowerCase().replaceAll(' ', '').contains((countryName ?? '').toLowerCase().replaceAll(' ', '')),
          orElse: () => _countries.first
        );
        setState(() {
          _currentCity = city;
          _selectedCountry = match;
        });
        if (_currentCity != null && _selectedCountry != null) {
          context.read<WeatherProvider>().updateLocation(_currentCity!, _selectedCountry!.code);
        }
      }
    } catch (e) {}
    setState(() => _isGettingLocation = false);
  }

  void _showCountrySearchDialog(BuildContext context) {
    String searchQuery = '';
    List<CountryData> filteredCountries = _countries;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) => AlertDialog(
            backgroundColor: AppColors.darkCard,
            title: const Text('Cari Negara'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Ketik nama negara...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      setStateDialog(() {
                        searchQuery = value;
                        filteredCountries = _countries
                            .where((c) => c.name.toLowerCase().contains(searchQuery.toLowerCase()))
                            .toList();
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredCountries.length,
                      itemBuilder: (context, index) {
                        final country = filteredCountries[index];
                        return ListTile(
                          title: Text(country.name),
                          subtitle: Text("Kode: ${country.code}"),
                          onTap: () {
                            setState(() { _selectedCountry = country; });
                            Navigator.pop(context);
                            _showCitySearchDialog(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showCitySearchDialog(BuildContext context) {
    final TextEditingController cityController = TextEditingController();
    List<String> cityResults = [];
    bool isLoadingCities = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) => AlertDialog(
            backgroundColor: AppColors.darkCard,
            title: Text('Cari Kota di ${_selectedCountry?.name ?? "-"}'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: cityController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Ketik nama kota...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (value) {
                      if (cityResults.isNotEmpty && value.isNotEmpty) {
                        final bestMatch = cityResults.firstWhere(
                          (c) => c.toLowerCase().startsWith(value.toLowerCase()),
                          orElse: () => cityResults.first,
                        );
                        if (_selectedCountry != null) {
                          context.read<WeatherProvider>().updateLocation(bestMatch, _selectedCountry!.code);
                        }
                        Navigator.pop(context);
                      }
                    },
                    onChanged: (val) async {
                      if (val.length >= 2) {
                        setStateDialog(() { isLoadingCities = true; });
                        final cities = await _fetchCitiesForCountry(_selectedCountry?.name ?? '');
                        setStateDialog(() {
                          cityResults = cities.where((c) => c.toLowerCase().contains(val.toLowerCase())).toList();
                          isLoadingCities = false;
                        });
                      } else {
                        setStateDialog(() { cityResults = []; });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (isLoadingCities)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: cityResults.length,
                        itemBuilder: (context, index) {
                          final city = cityResults[index];
                          return ListTile(
                            title: Text(city),
                            onTap: () {
                              if (_selectedCountry != null) {
                                context.read<WeatherProvider>().updateLocation(city, _selectedCountry!.code);
                              }
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double tabContentHeight = MediaQuery.of(context).size.height - 230;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                titleSpacing: 0,
                toolbarHeight: 70,
                title: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (!_isFetchingCountries) {
                              _showCountrySearchDialog(context);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.paddingMedium,
                              vertical: AppDimensions.paddingSmall,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.darkCard,
                              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on, color: AppColors.accentBlue),
                                const SizedBox(width: AppDimensions.paddingSmall),
                                Expanded(
                                  child: _isFetchingCountries
                                      ? const Text('Memuat negara...', style: AppTextStyles.bodyMedium)
                                      : Text(
                                          _selectedCountry?.name ?? '',
                                          style: AppTextStyles.bodyMedium,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                ),
                                const Icon(Icons.keyboard_arrow_down, color: AppColors.accentBlue),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: _isGettingLocation
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentBlue))
                            : const Icon(Icons.my_location, color: AppColors.accentBlue),
                        tooltip: "Lokasi Saat Ini",
                        onPressed: _getCurrentLocation,
                      ),
                      IconButton(
                        icon: const Icon(Icons.search, color: AppColors.accentBlue),
                        tooltip: "Cari Kota",
                        onPressed: () {
                          _showCitySearchDialog(context);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                  child: conCurrentWeatherCard(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
                        color: AppColors.accentBlue,
                      ),
                      labelColor: AppColors.textPrimary,
                      unselectedLabelColor: AppColors.textSecondary,
                      labelStyle: AppTextStyles.bodyMedium,
                      unselectedLabelStyle: AppTextStyles.bodySmall,
                      tabs: const [
                        Tab(text: 'Per Jam'),
                        Tab(text: 'Harian'),
                        Tab(text: 'Prakiraan'),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                  child: SizedBox(
                    height: tabContentHeight,
                    child: TabBarView(
                      controller: _tabController,
                      children: const [
                        SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: AppDimensions.paddingMedium),
                              HourlyForecastChart(),
                              SizedBox(height: AppDimensions.paddingLarge),
                              WeatherDetailGrid(),
                            ],
                          ),
                        ),
                        SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: AppDimensions.paddingMedium),
                              DailyForecastList(),
                              SizedBox(height: AppDimensions.paddingLarge),
                              WeatherDetailGrid(),
                            ],
                          ),
                        ),
                        SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: AppDimensions.paddingMedium),
                              HourlyForecastChart(),
                              SizedBox(height: AppDimensions.paddingLarge),
                              HealthSafetySection(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget? conCurrentWeatherCard() {
    return null;
  }
}

class CurrentWeatherCard {
}
