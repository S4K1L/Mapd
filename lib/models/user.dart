class User {
  final int id;
  final String email;
  final String fullName;
  final String username;
  final String profilePic;
  final String dob;
  final String phone;
  final String country;
  final String livesIn;
  final bool publicProfile;
  final bool connectContacts;
  final bool isVerified;
  final bool isSuperuser;
  final bool isStaff;
  final int followersCount;
  final int followingCount;
  final DateTime dateJoined;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.username,
    required this.profilePic,
    required this.phone,
    required this.dob,
    required this.country,
    required this.livesIn,
    required this.publicProfile,
    required this.connectContacts,
    required this.isVerified,
    required this.isSuperuser,
    required this.isStaff,
    required this.followersCount,
    required this.followingCount,
    required this.dateJoined,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      username: json['username'] ?? '',
      profilePic: json['profile_pic'] ?? '',
      phone: json['phone'] ?? '',
      dob: json['dob'] ?? '',
      country: json['country'] ?? '',
      livesIn: json['lives_in'] ?? '',
      publicProfile: json['public_profile'] ?? false,
      connectContacts: json['connect_contacts'] ?? false,
      isVerified: json['is_verified'] ?? false,
      isSuperuser: json['is_superuser'] ?? false,
      isStaff: json['is_staff'] ?? false,
      followersCount: json['followers_count'] ?? 0,
      followingCount: json['following_count'] ?? 0,
      dateJoined: DateTime.tryParse(json['date_joined'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "email": email,
      "full_name": fullName,
      "username": username,
      "profile_pic": profilePic,
      "phone": phone,
      "dob": dob,
      "country": country,
      "lives_in": livesIn,
      "public_profile": publicProfile,
      "connect_contacts": connectContacts,
      "is_verified": isVerified,
      "is_superuser": isSuperuser,
      "is_staff": isStaff,
      "followers_count": followersCount,
      "following_count": followingCount,
      "date_joined": dateJoined.toIso8601String(),
      "updated_at": updatedAt.toIso8601String(),
    };
  }
}
