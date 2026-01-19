class Chat {
  final String name;
  final String message;
  final String time;
  final int unread;
  final bool isActive;
  final String role;
  final String sender;
  final String receiver;

  Chat({
    required this.name,
    required this.message,
    required this.time,
    required this.unread,
    required this.isActive,
    required this.role,
    required this.sender,
    required this.receiver,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'message': message,
      'time': time,
      'unread': unread,
      'isActive': isActive,
      'role': role,
    };
  }

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      name: json['name'],
      message: json['message'],
      time: json['time'],
      unread: json['unread'],
      isActive: json['isActive'],
      role: json['role'],
      sender: json['sender'],
      receiver: json['receiver'],
    );
  }

  static List<Chat> filterChats(List<Chat> chats, String userRole) {
    if (userRole == 'Student') {
      return chats
          .where((chat) =>
              chat.role.contains('Teacher') || chat.role.contains('Admin'))
          .toList();
    } else if (userRole == 'Parent') {
      return chats
          .where((chat) =>
              chat.role.contains('Teacher') ||
              chat.role.contains('Parent') ||
              chat.role.contains('Admin'))
          .toList();
    }
    return chats;
  }
}
