import 'package:flutter/material.dart';
import '../models/notification.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = [];
  late WebSocketChannel channel;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    channel = WebSocketChannel.connect(Uri.parse('ws://192.168.1.108:5000'));
    channel.stream.listen(
      (message) {
        final data = jsonDecode(message);
        if (data['event'] == 'newNotification' &&
            data['data'].any((n) => n['userId'] == userProvider.email)) {
          setState(() {
            _fetchNotifications(); // Refresh notifications
          });
        }
      },
      onError: (error) => print('WebSocket error: $error'),
    );
  }

  @override
  void dispose() {
    channel.sink.close();
    super.dispose();
  }

  Future<void> _fetchNotifications() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final response = await http.get(Uri.parse(
        'http://192.168.1.108:5000/notifications')); // Replace with your IP
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      setState(() {
        _notifications = data
            .where((n) => n['userId'] == userProvider.email)
            .map((json) => AppNotification.fromJson(json))
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Dashboard'),
        backgroundColor: const Color(0xFF6B5B95),
      ),
      body: _notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return ListTile(
                  leading: Icon(
                    notification.isRead
                        ? Icons.check_circle
                        : Icons.notifications_active,
                    color: notification.isRead
                        ? Colors.grey
                        : const Color(0xFF6B5B95),
                  ),
                  title: Text(
                    notification.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: notification.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${notification.type} • ${notification.timestamp}',
                    style: const TextStyle(color: Color(0xFFB0BEC5)),
                  ),
                  onTap: () {
                    print(
                        'Marking notification as read: ${notification.title} (Instance: $notification)');
                    setState(() {
                      notification.isRead = true; // Instance-level access
                    });
                  },
                );
              },
            ),
    );
  }
}
