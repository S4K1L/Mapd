class MatchedUser {
  final int id;
  final String fullName;
  final String username;
  final String profilePic;

  MatchedUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.profilePic,
  });

  factory MatchedUser.fromJson(Map<String, dynamic> json) {
    return MatchedUser(
      id: json['id'],
      fullName: json['full_name'],
      username: json['username'],
      profilePic: json['profile_pic'],
    );
  }
}
