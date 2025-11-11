import 'dart:convert';
import 'package:http/http.dart' as http;

class CountryData {
  final String name;
  final String code;
  CountryData({required this.name, required this.code});
}

class CountryService {
  static Future<List<CountryData>> fetchCountryList() async {
    final response = await http.get(Uri.parse('https://countriesnow.space/api/v0.1/countries/iso'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['data'] as List)
        .map((c) => CountryData(
            name: c['name'] ?? '',
            code: c['Iso2'] ?? '',
        ))
        .where((item) => item.code.isNotEmpty && item.name.isNotEmpty)
        .toList();
    }
    return [];
  }

  static Future<List<String>> fetchCitiesForCountry(String countryName) async {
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
    // ignore: empty_catches
    } catch (e) {}
    return [];
  }

  static CountryData? findByName(List<CountryData> list, String name) {
    try {
      return list.firstWhere((c) => c.name == name);
    } catch (_) {
      return null;
    }
  }

  static CountryData getDefaultCountry(List<CountryData> list) {
    return list.firstWhere((e) => e.name == 'Indonesia', orElse: () => list.first);
  }
}