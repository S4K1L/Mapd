class Friend {
  final String id;
  final String fullName;
  final String username;
  final String email;
  final String profilePic;
  final List<String> visited;
  final List<String> livedIn;
  final List<String> bucketList;
  final List<String> favourite;

  Friend({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.profilePic,
    required this.visited,
    required this.livedIn,
    required this.bucketList,
    required this.favourite,
  });

  static Friend? fromMap(dynamic e) {
    if (e is! Map) return null;

    String asString(dynamic v) => v == null ? '' : v.toString();

    List<String> asLowerList(dynamic v) {
      if (v is List) {
        return v.map((x) => x.toString().toLowerCase()).toList();
      }
      return const [];
    }

    final id = asString(e['id']);
    if (id.isEmpty) return null;

    // be alias-friendly across backends
    final visited     = asLowerList(e['visited']);
    final livedIn     = asLowerList(e['lived_in'] ?? e['livedIn']);
    final bucketList  = asLowerList(e['bucket_list'] ?? e['bucketList']);
    final favourite   = asLowerList(e['favourite'] ?? e['favorite'] ?? e['favorites']);

    return Friend(
      id: id,
      fullName: asString(e['full_name']),
      username: asString(e['username']),
      email: asString(e['email']),
      profilePic: asString(e['profile_pic']),
      visited: visited,
      livedIn: livedIn,
      bucketList: bucketList,
      favourite: favourite,
    );
  }
}

class CountryBucket {
  final List<Friend> visited;
  final List<Friend> livedIn;
  final List<Friend> bucketList;
  final List<Friend> favourite;

  CountryBucket({
    List<Friend>? visited,
    List<Friend>? livedIn,
    List<Friend>? bucketList,
    List<Friend>? favourite,
  })  : visited    = visited    ?? <Friend>[],
        livedIn    = livedIn    ?? <Friend>[],
        bucketList = bucketList ?? <Friend>[],
        favourite  = favourite  ?? <Friend>[];

  /// Remove duplicate friends by id in each list (defensive)
  CountryBucket dedup() {
    List<Friend> dedupe(List<Friend> list) {
      final seen = <String>{};
      final out = <Friend>[];
      for (final f in list) {
        if (seen.add(f.id)) out.add(f);
      }
      return out;
    }

    return CountryBucket(
      visited:    dedupe(visited),
      livedIn:    dedupe(livedIn),
      bucketList: dedupe(bucketList),
      favourite:  dedupe(favourite),
    );
  }
}