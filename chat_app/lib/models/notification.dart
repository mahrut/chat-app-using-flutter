class AppNotification {
  String id;
  String userId;
  String type;
  String title;
  String timestamp;
  bool _isRead; // Private field to store the value

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.timestamp,
    required bool isRead,
  }) : _isRead = isRead;

  // Getter for isRead
  bool get isRead => _isRead;

  // Setter for isRead
  set isRead(bool newValue) {
    _isRead = newValue;
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'].toString(),
      userId: json['userId'],
      type: json['type'],
      title: json['title'],
      timestamp: json['timestamp'],
      isRead: json['isRead'] ?? false, // Default to false if not provided
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'title': title,
      'timestamp': timestamp,
      'isRead': isRead,
    };
  }
}
