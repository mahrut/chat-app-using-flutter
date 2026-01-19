class Announcement {
  String id;
  String title;
  String content;
  String postedBy;
  String timestamp;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.postedBy,
    required this.timestamp,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'].toString(),
      title: json['title'],
      content: json['content'],
      postedBy: json['postedBy'],
      timestamp: json['timestamp'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'postedBy': postedBy,
      'timestamp': timestamp,
    };
  }
}
