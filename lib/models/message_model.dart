class MessageModel {
  final String id;               // message_id
  final String thread;           // thread id as string
  final String messageType;      // "text" | "image" (server stores one; we still send both when needed)
  final String? content;         // nullable (for image/like)
  final String? attachment;      // nullable (for text/like)
  final bool isLike;             // like-only or with content/image
  final bool isRead;
  final UserMini sender;
  final DateTime createdAt;
  final List<dynamic> reactions;

  // Computed UI helpers
  bool get isMe => sender.isMe;
  String get msgText => (messageType == "text" && content != null) ? content! : "";

  MessageModel({
    required this.id,
    required this.thread,
    required this.messageType,
    this.content,
    this.attachment,
    required this.isLike,
    required this.isRead,
    required this.sender,
    required this.createdAt,
    this.reactions = const [],
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: (json["message_id"] ?? json["id"]).toString(),
      thread: json["thread"].toString(),
      messageType: json["message_type"] ?? "text",
      content: json["content"],
      attachment: json["attachment"],
      isLike: json["is_like"] == true,
      isRead: json["is_read"] == true,
      sender: UserMini.fromJson(json["sender"] ?? {}),
      createdAt: DateTime.tryParse(json["created_at"] ?? "") ?? DateTime.now(),
      reactions: (json["reactions"] is List) ? json["reactions"] : const [],
    );
  }

  MessageModel copyWith({bool? isMe}) {
    return MessageModel(
      id: id,
      thread: thread,
      messageType: messageType,
      content: content,
      attachment: attachment,
      isLike: isLike,
      isRead: isRead,
      sender: sender.copyWith(isMe: isMe ?? sender.isMe),
      createdAt: createdAt,
      reactions: reactions,
    );
  }

  Map<String, dynamic> toJson() => {
    "message_id": id,
    "thread": thread,
    "message_type": messageType,
    "content": content,
    "attachment": attachment,
    "is_like": isLike,
    "is_read": isRead,
    "sender": sender.toJson(),
    "created_at": createdAt.toIso8601String(),
    "reactions": reactions,
  };
}

class UserMini {
  final String id;
  final String email;
  final String username;
  final String fullName;
  final String profilePic;
  final bool isMe; // client-only

  UserMini({
    required this.id,
    required this.email,
    required this.username,
    required this.fullName,
    required this.profilePic,
    this.isMe = false,
  });

  factory UserMini.fromJson(Map<String, dynamic> json) => UserMini(
    id: json["id"]?.toString() ?? "",
    email: json["email"] ?? "",
    username: json["username"] ?? "",
    fullName: json["full_name"] ?? "",
    profilePic: json["profile_pic"] ?? "",
  );

  UserMini copyWith({bool? isMe}) => UserMini(
    id: id,
    email: email,
    username: username,
    fullName: fullName,
    profilePic: profilePic,
    isMe: isMe ?? this.isMe,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "email": email,
    "username": username,
    "full_name": fullName,
    "profile_pic": profilePic,
    "is_me": isMe,
  };
}
