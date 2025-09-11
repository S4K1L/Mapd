import 'message_model.dart';

class ThreadModel {
  final String id;                 // thread_id
  final UserMini otherUser;        // other_user
  final MessageModel? lastMessage; // may be null
  final DateTime? updatedAt;
  final int unreadCount;

  ThreadModel({
    required this.id,
    required this.otherUser,
    this.lastMessage,
    this.updatedAt,
    this.unreadCount = 0,
  });

  factory ThreadModel.fromJson(Map<String, dynamic> json) => ThreadModel(
    id: (json['thread_id'] ?? json['id']).toString(),
    otherUser: UserMini.fromJson(Map<String, dynamic>.from(json['other_user'] ?? {})),
    lastMessage: json['last_message'] != null
        ? MessageModel.fromJson(Map<String, dynamic>.from(json['last_message']))
        : null,
    updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    unreadCount: json['unread_count'] is int
        ? json['unread_count']
        : int.tryParse(json['unread_count']?.toString() ?? '') ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'thread_id': id,
    'other_user': otherUser.toJson(),
    'last_message': lastMessage?.toJson(),
    'updated_at': updatedAt?.toIso8601String(),
    'unread_count': unreadCount,
  };

  ThreadModel copyWith({MessageModel? lastMessage, DateTime? updatedAt, int? unreadCount}) => ThreadModel(
    id: id,
    otherUser: otherUser,
    lastMessage: lastMessage ?? this.lastMessage,
    updatedAt: updatedAt ?? this.updatedAt,
    unreadCount: unreadCount ?? this.unreadCount,
  );

  String get title => otherUser.fullName.isNotEmpty ? otherUser.fullName : otherUser.username;
}
