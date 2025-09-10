class TravelStatisticsResponse {
  final bool success;
  final String message;
  final TravelData data;

  TravelStatisticsResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory TravelStatisticsResponse.fromJson(Map<String, dynamic> json) {
    return TravelStatisticsResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: TravelData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data.toJson(),
  };
}

class TravelData {
  final TravelSummary countries;
  final TravelSummary continents;
  final Map<String, TravelSummary> perContinent;
  final UserDetails userDetails;
  final TravelSummaryCounts travelSummary;
  final TravelLists travelLists;

  TravelData({
    required this.countries,
    required this.continents,
    required this.perContinent,
    required this.userDetails,
    required this.travelSummary,
    required this.travelLists,
  });

  factory TravelData.fromJson(Map<String, dynamic> json) {
    Map<String, TravelSummary> perContinentMap = {};
    if (json['per_continent'] != null) {
      json['per_continent'].forEach((key, value) {
        perContinentMap[key] = TravelSummary.fromJson(value);
      });
    }

    return TravelData(
      countries: TravelSummary.fromJson(json['countries'] ?? {}),
      continents: TravelSummary.fromJson(json['continents'] ?? {}),
      perContinent: perContinentMap,
      userDetails: UserDetails.fromJson(json['user_details'] ?? {}),
      travelSummary: TravelSummaryCounts.fromJson(json['travel_summary'] ?? {}),
      travelLists: TravelLists.fromJson(json['travel_lists'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'countries': countries.toJson(),
    'continents': continents.toJson(),
    'per_continent': perContinent.map((k, v) => MapEntry(k, v.toJson())),
    'user_details': userDetails.toJson(),
    'travel_summary': travelSummary.toJson(),
    'travel_lists': travelLists.toJson(),
  };
}

class TravelSummary {
  final int visited;
  final int total;
  final double percentage;

  TravelSummary({
    required this.visited,
    required this.total,
    required this.percentage,
  });

  factory TravelSummary.fromJson(Map<String, dynamic> json) => TravelSummary(
    visited: json['visited'] ?? 0,
    total: json['total'] ?? 0,
    percentage: (json['percentage'] ?? 0).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'visited': visited,
    'total': total,
    'percentage': percentage,
  };
}

class UserDetails {
  final String fullName;
  final String email;
  final String? countryFrom;
  final String? livesIn;
  final int travelRecordsCount;

  UserDetails({
    required this.fullName,
    required this.email,
    this.countryFrom,
    this.livesIn,
    required this.travelRecordsCount,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) => UserDetails(
    fullName: json['full_name'] ?? '',
    email: json['email'] ?? '',
    countryFrom: json['country_from'],
    livesIn: json['lives_in'],
    travelRecordsCount: json['travel_records_count'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'full_name': fullName,
    'email': email,
    'country_from': countryFrom,
    'lives_in': livesIn,
    'travel_records_count': travelRecordsCount,
  };
}

class TravelSummaryCounts {
  final int totalVisits;
  final int livedInCount;
  final int bucketListCount;
  final int favoriteCount;

  TravelSummaryCounts({
    required this.totalVisits,
    required this.livedInCount,
    required this.bucketListCount,
    required this.favoriteCount,
  });

  factory TravelSummaryCounts.fromJson(Map<String, dynamic> json) =>
      TravelSummaryCounts(
        totalVisits: json['total_visits'] ?? 0,
        livedInCount: json['lived_in_count'] ?? 0,
        bucketListCount: json['bucket_list_count'] ?? 0,
        favoriteCount: json['favorite_count'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'total_visits': totalVisits,
    'lived_in_count': livedInCount,
    'bucket_list_count': bucketListCount,
    'favorite_count': favoriteCount,
  };
}

class TravelLists {
  final List<String> visitedCountries;
  final List<String> livedInCountries;
  final List<String> bucketListCountries;
  final List<String> favoriteCountries;

  TravelLists({
    required this.visitedCountries,
    required this.livedInCountries,
    required this.bucketListCountries,
    required this.favoriteCountries,
  });

  factory TravelLists.fromJson(Map<String, dynamic> json) => TravelLists(
    visitedCountries: List<String>.from(json['visited_countries'] ?? []),
    livedInCountries: List<String>.from(json['lived_in_countries'] ?? []),
    bucketListCountries:
    List<String>.from(json['bucket_list_countries'] ?? []),
    favoriteCountries: List<String>.from(json['favorite_countries'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'visited_countries': visitedCountries,
    'lived_in_countries': livedInCountries,
    'bucket_list_countries': bucketListCountries,
    'favorite_countries': favoriteCountries,
  };
}
