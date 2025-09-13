import 'dart:collection';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:wanderlink/services/api_service.dart';

// assumes you defined Friend & CountryBucket here:
import '../models/favorite_model.dart';

class CountryDetailsController extends GetxController {
  final ApiService api = ApiService();

  // state
  final isLoading = false.obs;

  // inputs
  final code = ''.obs;

  // country profile data
  final countryName = ''.obs;
  final capital = ''.obs;
  final constituentOf = ''.obs;
  final region = ''.obs;
  final continent = ''.obs;
  final officialLanguage = ''.obs;
  final population = 0.obs; // raw
  final status = ''.obs;
  final neighbours = <Map<String, dynamic>>[].obs; // [{code, name}]

  // friends
  final friends = <Friend>[].obs;                       // normalized friends
  final friendsByCountry = <String, CountryBucket>{}.obs; // cc -> buckets (sorted keys)

  /// Convenience computed values
  String get flagAsset => "assets/flags/${code.value}.svg";
  String get neighboursText => neighbours.isEmpty
      ? "—"
      : neighbours
      .map((e) => (e['name'] ?? '').toString())
      .where((e) => e.isNotEmpty)
      .join(", ");
  String get populationText =>
      population.value == 0 ? "—" : NumberFormat.decimalPattern().format(population.value);

  /// PUBLIC: call this from UI (loads profile + friends, builds sorted index)
  Future<void> load(String countryCode) async {
    code.value = countryCode.trim().toLowerCase();
    isLoading.value = true;
    try {
      // fetch country + friends + blocks in parallel
      final results = await Future.wait([
        api.get("api/v1/locations/countries/$countryCode/", authReq: true),
        api.get("api/v1/friend/friends-list/", authReq: true),
        api.get("api/v1/friend/block/list/", authReq: true),
      ]);

      // ----- country -----
      final resCountry = results[0];
      if (resCountry.statusCode == 200) {
        final body = jsonDecode(resCountry.body);
        final d = (body is Map ? body['data'] : null) ?? {};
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
        countryName.value = '';
        neighbours.clear();
      }

      // ----- blocks → blockedIds -----
      final resBlocks = results[2];
      final blockedIds = <String>{};
      if (resBlocks.statusCode == 200) {
        final body = jsonDecode(resBlocks.body);
        final data = (body is Map && body['data'] is List) ? body['data'] as List : const [];
        blockedIds.addAll(_extractBlockedIdSet(data));
      }

      // ----- friends (normalize -> Friend, filter blocked, index by country, sort keys) -----
      final resFriends = results[1];
      if (resFriends.statusCode == 200) {
        final body = jsonDecode(resFriends.body);
        List raw = const [];
        if (body is Map) {
          if (body['data'] is List) {
            raw = body['data'] as List;
          } else if (body['data'] is Map && body['data']['friends'] is List) {
            raw = body['data']['friends'] as List;
          }
        }

        final normalized = <Friend>[];
        for (final e in raw) {
          final f = Friend.fromMap(e); // handle aliasing inside model (favorite/favourite etc)
          if (f != null) normalized.add(f);
        }

        final filtered = normalized.where((f) => !blockedIds.contains(f.id)).toList();
        friends.assignAll(filtered);

        _rebuildCountryIndex(filtered);
      } else {
        friends.clear();
        friendsByCountry.clear();
      }
    } catch (e) {
      debugPrint("CountryDetailsController.load error: $e");
      countryName.value = '';
      neighbours.clear();
      friends.clear();
      friendsByCountry.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // ---------- indexing & queries ----------

  /// Build a sorted (by key) country index from a list of friends.
  void _rebuildCountryIndex(List<Friend> list) {
    final Map<String, CountryBucket> idx = {};

    for (final f in list) {
      for (final cc in f.visited)     { idx.putIfAbsent(cc, () => CountryBucket()).visited.add(f); }
      for (final cc in f.livedIn)     { idx.putIfAbsent(cc, () => CountryBucket()).livedIn.add(f); }
      for (final cc in f.bucketList)  { idx.putIfAbsent(cc, () => CountryBucket()).bucketList.add(f); }
      for (final cc in f.favourite)   { idx.putIfAbsent(cc, () => CountryBucket()).favourite.add(f); }
    }

    final sortedKeys = idx.keys.toList()..sort((a, b) => a.compareTo(b));
    final linked = LinkedHashMap<String, CountryBucket>();
    for (final k in sortedKeys) {
      linked[k] = idx[k]!.dedup(); // defensive de-dupe by friend id per bucket
    }

    friendsByCountry
      ..clear()
      ..addAll(linked);
  }

  /// Buckets for a specific ISO-2 code (lowercased), or empty buckets if none.
  CountryBucket bucketsFor(String countryCode) {
    final cc = countryCode.trim().toLowerCase();
    return friendsByCountry[cc] ?? CountryBucket();
  }

  /// Convenience: get friends who match [countryCode] within the given [field].
  /// field ∈ { 'visited', 'lived_in', 'bucket_list', 'favourite' }
  List<Friend> friendsHaving(String field, String countryCode) {
    final cc = countryCode.trim().toLowerCase();
    switch (field) {
      case 'visited':
        return friends.where((f) => f.visited.contains(cc)).toList();
      case 'lived_in':
        return friends.where((f) => f.livedIn.contains(cc)).toList();
      case 'bucket_list':
        return friends.where((f) => f.bucketList.contains(cc)).toList();
      case 'favourite':
        return friends.where((f) => f.favourite.contains(cc)).toList();
      default:
        return const [];
    }
  }

  // ---------- misc helpers used by UI ----------

  String displayName(Friend f) {
    final full = (f.fullName).trim();
    if (full.isNotEmpty) return full;
    final user = (f.username).trim();
    return user.isNotEmpty ? user : 'Unknown';
  }

  String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
  }

  /// resolve relative `/media/...` → absolute URL
  String? resolveMedia(dynamic path) {
    if (path == null) return null;
    final p = path.toString();
    if (p.isEmpty) return null;
    if (p.startsWith('http://') || p.startsWith('https://')) return p;
    return "${api.baseUrl}$p";
  }

  /// best-effort extraction of blocked user ids from various possible shapes
  Set<String> _extractBlockedIdSet(List data) {
    final out = <String>{};
    for (final row in data) {
      if (row is Map) {
        final candidates = [
          row['blocked_user_id'],
          row['user_id'],
          row['to_user'],
          row['to'],
          row['id'],
        ];
        for (final c in candidates) {
          if (c == null) continue;
          final s = c.toString();
          if (s.isNotEmpty) out.add(s);
        }
      }
    }
    return out;
  }
}
