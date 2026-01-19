import 'package:flutter/material.dart';
import '../models/chat.dart';

class MessageDetailScreen extends StatelessWidget {
  final Chat chat;

  const MessageDetailScreen({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(chat.name),
        backgroundColor: const Color(0xFF6B5B95),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'From: ${chat.name}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Message: ${chat.message}',
              style: const TextStyle(color: Color(0xFFB0BEC5), fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Time: ${chat.time}',
              style: const TextStyle(color: Color(0xFFB0BEC5), fontSize: 14),
            ),
            if (chat.unread > 0)
              Text(
                'Unread: ${chat.unread}',
                style: const TextStyle(color: Color(0xFF6B5B95), fontSize: 14),
              ),
          ],
        ),
      ),
    );
  }
}
