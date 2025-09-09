import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:wanderlink/services/api_service.dart';

class CountryDetailsController extends GetxController {
  final ApiService api = ApiService();

  // state
  final isLoading = false.obs;

  // inputs
  final code = ''.obs;

  // data
  final countryName = ''.obs;
  final capital = ''.obs;
  final constituentOf = ''.obs;
  final region = ''.obs;
  final continent = ''.obs;
  final officialLanguage = ''.obs;
  final population = 0.obs; // raw
  final status = ''.obs;
  final neighbours = <Map<String, dynamic>>[].obs; // [{code, name}]

  /// Convenience computed values
  String get flagAsset => "assets/flags/${code.value}.svg";
  String get neighboursText =>
      neighbours.isEmpty ? "—" : neighbours.map((e) => (e['name'] ?? '').toString()).where((e) => e.isNotEmpty).join(", ");
  String get populationText => population.value == 0
      ? "—"
      : NumberFormat.decimalPattern().format(population.value);

  Future<void> load(String countryCode) async {
    code.value = countryCode;
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/locations/countries/$countryCode/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final d = body['data'] ?? {};
        countryName.value      = (d['country_name'] ?? '').toString();
        capital.value          = (d['capital'] ?? '').toString();
        constituentOf.value    = (d['constituent_of'] ?? '').toString();
        region.value           = (d['region'] ?? '').toString();
        continent.value        = (d['continent'] ?? '').toString();
        officialLanguage.value = (d['official_language'] ?? '').toString();
        population.value       = (d['population'] ?? 0) is int
            ? d['population']
            : int.tryParse((d['population'] ?? '0').toString()) ?? 0;
        status.value           = (d['status'] ?? '').toString();
        final neigh = (d['neighbouring_countries'] ?? []) as List;
        neighbours.assignAll(neigh.map((e) => Map<String, dynamic>.from(e)));
      } else {
        // clear to safe defaults on error
        countryName.value = '';
        neighbours.clear();
      }
    } catch (_) {
      countryName.value = '';
      neighbours.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
