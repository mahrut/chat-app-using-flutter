// import 'package:flutter/material.dart';
// import '../models/chat.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:web_socket_channel/web_socket_channel.dart';
// import 'package:provider/provider.dart';
// import '../providers/user_provider.dart';
// import 'message_detail_screen.dart';

// class ChatScreen extends StatefulWidget {
//   final String role;
//   ChatScreen({required this.role});

//   @override
//   _ChatScreenState createState() => _ChatScreenState();
// }

// class _ChatScreenState extends State<ChatScreen>
//     with SingleTickerProviderStateMixin {
//   TabController? _tabController;
//   List<Chat> _chats = [];
//   late WebSocketChannel channel;
//   final _messageController = TextEditingController();
//   String? _selectedReceiver;
//   String _searchQuery = '';

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//     _fetchChats();
//     final userProvider = Provider.of<UserProvider>(context, listen: false);
//     channel = WebSocketChannel.connect(
//         Uri.parse('ws://192.168.0.5:5000')); // Replace with your IP
//     channel.stream.listen(
//       (message) {
//         final data = jsonDecode(message);
//         print('WebSocket received: $data'); // Debug log
//         if (data['event'] == 'newMessage' &&
//             data['receiver'] == userProvider.email) {
//           setState(() {
//             _chats.add(Chat.fromJson(data['data']));
//           });
//         }
//       },
//       onError: (error) => print('WebSocket error: $error'),
//     );
//   }

//   @override
//   void dispose() {
//     _tabController?.dispose();
//     channel.sink.close();
//     _messageController.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchChats() async {
//     final userProvider = Provider.of<UserProvider>(context, listen: false);
//     final response = await http
//         .get(Uri.parse('192.168.0.5:5000/chats')); // Replace with your IP
//     if (response.statusCode == 200) {
//       final List<dynamic> data = jsonDecode(response.body);
//       setState(() {
//         _chats = data
//             .map((json) => Chat.fromJson(json))
//             .where((chat) =>
//                 chat.receiver == userProvider.email ||
//                 chat.sender == userProvider.email)
//             .toList();
//       });
//     }
//   }

//   void _sendMessage() async {
//     final userProvider = Provider.of<UserProvider>(context, listen: false);
//     if (_messageController.text.isNotEmpty && _selectedReceiver != null) {
//       final messageData = {
//         'sender': userProvider.email,
//         'receiver': _selectedReceiver,
//         'content': _messageController.text,
//       };
//       print('Sending message: $messageData'); // Debug log
//       final response = await http.post(
//         Uri.parse('192.168.0.5:5000/send-message'), // Replace with your IP
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(messageData),
//       );
//       print(
//           'Response from /send-message: ${response.statusCode} ${response.body}'); // Debug log
//       if (response.statusCode == 200) {
//         final responseData = jsonDecode(response.body);
//         if (responseData['success']) {
//           setState(() {
//             _chats.add(Chat.fromJson(responseData['message']));
//           });
//           _messageController.clear();
//         } else {
//           print('Failed to send message: ${responseData['message']}');
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//                 content:
//                     Text('Failed to send message: ${responseData['message']}')),
//           );
//         }
//       } else {
//         print('HTTP error: ${response.statusCode}');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to send message')),
//         );
//       }
//     } else {
//       print(
//           'Validation failed: text=${_messageController.text}, receiver=$_selectedReceiver');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please select a receiver and enter a message')),
//       );
//     }
//   }

//   List<Chat> get _filteredChats {
//     final userProvider = Provider.of<UserProvider>(context, listen: false);
//     List<Chat> filtered = Chat.filterChats(_chats, widget.role)
//         .where((chat) =>
//             chat.receiver == userProvider.email ||
//             chat.sender == userProvider.email)
//         .toList();
//     if (_searchQuery.isEmpty) return filtered;
//     return filtered
//         .where((chat) =>
//             chat.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
//             chat.message.toLowerCase().contains(_searchQuery.toLowerCase()))
//         .toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final filteredChats = _filteredChats;

//     return Column(
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF6B5B95), Color(0xFFD7BDE2)],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//           ),
//           child: Column(
//             children: [
//               SizedBox(height: 16),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   IconButton(
//                     icon: Icon(Icons.menu, color: Colors.white),
//                     onPressed: () {
//                       Scaffold.of(context).openDrawer();
//                     },
//                   ),
//                   CircleAvatar(
//                     radius: 20,
//                     backgroundColor: Colors.white,
//                     child: Icon(Icons.person, color: Color(0xFF6B5B95)),
//                   ),
//                 ],
//               ),
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 child: TextField(
//                   decoration: InputDecoration(
//                     hintText: 'Search message',
//                     hintStyle: TextStyle(color: Color(0xFFB0BEC5)),
//                     prefixIcon: Icon(Icons.search, color: Color(0xFFB0BEC5)),
//                     filled: true,
//                     fillColor: Colors.white.withOpacity(0.2),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(30),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: TextStyle(color: Colors.white),
//                   onChanged: (value) {
//                     setState(() {
//                       _searchQuery = value;
//                       print('Search query updated: $_searchQuery'); // Debug log
//                     });
//                   },
//                 ),
//               ),
//               TabBar(
//                 controller: _tabController,
//                 labelColor: Colors.white,
//                 unselectedLabelColor: Color(0xFFB0BEC5),
//                 indicatorColor: Colors.white,
//                 tabs: [
//                   Tab(text: 'Message'),
//                   Tab(
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text('Active'),
//                         SizedBox(width: 4),
//                         Container(
//                           width: 8,
//                           height: 8,
//                           decoration: BoxDecoration(
//                             color: Color(0xFF00C853),
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         Expanded(
//           child: TabBarView(
//             controller: _tabController,
//             children: [
//               ListView.builder(
//                 itemCount: filteredChats.length,
//                 itemBuilder: (context, index) {
//                   final chat = filteredChats[index];
//                   return ListTile(
//                     leading: Stack(
//                       children: [
//                         CircleAvatar(
//                           radius: 25,
//                           backgroundColor: Colors.grey,
//                           child: Text(
//                             chat.name[0],
//                             style: TextStyle(color: Colors.white, fontSize: 20),
//                           ),
//                         ),
//                         if (chat.isActive)
//                           Positioned(
//                             right: 0,
//                             bottom: 0,
//                             child: Container(
//                               width: 16,
//                               height: 16,
//                               decoration: BoxDecoration(
//                                 color: Color(0xFF00C853),
//                                 shape: BoxShape.circle,
//                                 border:
//                                     Border.all(color: Colors.white, width: 2),
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                     title: Text(chat.name,
//                         style: TextStyle(
//                             color: Colors.white, fontWeight: FontWeight.bold)),
//                     subtitle: Text(chat.message,
//                         style: TextStyle(color: Color(0xFFB0BEC5))),
//                     trailing: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(chat.time,
//                             style: TextStyle(
//                                 color: Color(0xFFB0BEC5), fontSize: 12)),
//                         if (chat.unread > 0)
//                           Container(
//                             margin: EdgeInsets.only(top: 4),
//                             padding: EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: Color(0xFF6B5B95),
//                               shape: BoxShape.circle,
//                             ),
//                             child: Text(
//                               chat.unread.toString(),
//                               style:
//                                   TextStyle(color: Colors.white, fontSize: 12),
//                             ),
//                           ),
//                       ],
//                     ),
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => MessageDetailScreen(chat: chat),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//               ListView.builder(
//                 itemCount: filteredChats.where((chat) => chat.isActive).length,
//                 itemBuilder: (context, index) {
//                   final activeChats =
//                       filteredChats.where((chat) => chat.isActive).toList();
//                   final chat = activeChats[index];
//                   return ListTile(
//                     leading: Stack(
//                       children: [
//                         CircleAvatar(
//                           radius: 25,
//                           backgroundColor: Colors.grey,
//                           child: Text(
//                             chat.name[0],
//                             style: TextStyle(color: Colors.white, fontSize: 20),
//                           ),
//                         ),
//                         Positioned(
//                           right: 0,
//                           bottom: 0,
//                           child: Container(
//                             width: 16,
//                             height: 16,
//                             decoration: BoxDecoration(
//                               color: Color(0xFF00C853),
//                               shape: BoxShape.circle,
//                               border: Border.all(color: Colors.white, width: 2),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     title: Text(chat.name,
//                         style: TextStyle(
//                             color: Colors.white, fontWeight: FontWeight.bold)),
//                     subtitle: Text(chat.message,
//                         style: TextStyle(color: Color(0xFFB0BEC5))),
//                     trailing: Text(chat.time,
//                         style:
//                             TextStyle(color: Color(0xFFB0BEC5), fontSize: 12)),
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => MessageDetailScreen(chat: chat),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//         Padding(
//           padding: EdgeInsets.all(8.0),
//           child: Row(
//             children: [
//               DropdownButton<String>(
//                 value: _selectedReceiver,
//                 hint: Text('Select Receiver Role',
//                     style: TextStyle(color: Colors.white)),
//                 items: ['Teacher', 'Parent', 'Student', 'Admin']
//                     .where((role) => role != widget.role)
//                     .map((role) => DropdownMenuItem(
//                           value: role,
//                           child:
//                               Text(role, style: TextStyle(color: Colors.white)),
//                         ))
//                     .toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedReceiver = value;
//                   });
//                 },
//                 dropdownColor: Color(0xFF2E3B3E),
//               ),
//               Expanded(
//                 child: TextField(
//                   controller: _messageController,
//                   decoration: InputDecoration(
//                     hintText: 'Type a message',
//                     hintStyle: TextStyle(color: Color(0xFFB0BEC5)),
//                     border: OutlineInputBorder(),
//                   ),
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//               IconButton(
//                 icon: Icon(Icons.send, color: Color(0xFF6B5B95)),
//                 onPressed: _sendMessage,
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import '../models/chat.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:web_socket_channel/web_socket_channel.dart';
// import 'package:provider/provider.dart';
// import '../providers/user_provider.dart';
// import 'message_detail_screen.dart';

// class ChatScreen extends StatefulWidget {
//   final String role;
//   ChatScreen({required this.role});

//   @override
//   _ChatScreenState createState() => _ChatScreenState();
// }

// class _ChatScreenState extends State<ChatScreen>
//     with SingleTickerProviderStateMixin {
//   TabController? _tabController;
//   List<Chat> _chats = [];
//   late WebSocketChannel channel;
//   final _messageController = TextEditingController();
//   String? _selectedReceiver;
//   String _searchQuery = '';

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//     _fetchChats();
//     final userProvider = Provider.of<UserProvider>(context, listen: false);
//     channel = WebSocketChannel.connect(
//         Uri.parse('ws://192.168.0.5:5000')); // Replace with your IP
//     channel.stream.listen(
//       (message) {
//         final data = jsonDecode(message);
//         print('WebSocket received: $data'); // Debug log
//         if (data['event'] == 'newMessage' &&
//             data['data']['receiver'] == userProvider.email) {
//           setState(() {
//             _chats.add(Chat.fromJson(data['data']));
//             print('Added new message to _chats: ${data['data']}'); // Debug log
//           });
//         }
//       },
//       onError: (error) => print('WebSocket error: $error'),
//     );
//   }

//   @override
//   void dispose() {
//     _tabController?.dispose();
//     channel.sink.close();
//     _messageController.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchChats() async {
//     final userProvider = Provider.of<UserProvider>(context, listen: false);
//     try {
//       final response = await http.get(
//           Uri.parse('http://192.168.0.5:5000/chats')); // Replace with your IP
//       print(
//           'Response from /chats: ${response.statusCode} ${response.body}'); // Debug log
//       if (response.statusCode == 200) {
//         final List<dynamic> data = jsonDecode(response.body);
//         setState(() {
//           _chats = data
//               .map((json) => Chat.fromJson(json))
//               .where((chat) =>
//                   chat.receiver == userProvider.email ||
//                   chat.sender == userProvider.email)
//               .toList();
//           print('Fetched chats: $_chats'); // Debug log
//         });
//       } else {
//         print('Failed to fetch chats: ${response.statusCode}');
//       }
//     } catch (error) {
//       print('Error fetching chats: $error');
//     }
//   }

//   void _sendMessage() async {
//     final userProvider = Provider.of<UserProvider>(context, listen: false);
//     if (_messageController.text.isNotEmpty) {
//       // Hardcode receiver for now (replace with role-based logic later)
//       final receiverEmail = 'teacher@andinet.com'; // Example receiver email
//       final messageData = {
//         'sender': userProvider.email,
//         'receiver': receiverEmail,
//         'content': _messageController.text,
//       };
//       print('Sending message: $messageData'); // Debug log
//       try {
//         final response = await http.post(
//           Uri.parse(
//               'http://192.168.0.5:5000/send-message'), // Replace with your IP
//           headers: {'Content-Type': 'application/json'},
//           body: jsonEncode(messageData),
//         );
//         print(
//             'Response from /send-message: ${response.statusCode} ${response.body}'); // Debug log
//         if (response.statusCode == 200) {
//           final responseData = jsonDecode(response.body);
//           if (responseData['success']) {
//             setState(() {
//               _chats.add(Chat.fromJson(responseData['message']));
//               print(
//                   'Added sent message to _chats: ${responseData['message']}'); // Debug log
//             });
//             _messageController.clear();
//           } else {
//             print('Failed to send message: ${responseData['message']}');
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                   content: Text(
//                       'Failed to send message: ${responseData['message']}')),
//             );
//           }
//         } else {
//           print('HTTP error: ${response.statusCode}');
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Failed to send message')),
//           );
//         }
//       } catch (error) {
//         print('Error sending message: $error');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error sending message: $error')),
//         );
//       }
//     } else {
//       print('Validation failed: text=${_messageController.text}');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please enter a message')),
//       );
//     }
//   }

//   List<Chat> get _filteredChats {
//     final userProvider = Provider.of<UserProvider>(context, listen: false);
//     List<Chat> filtered = _chats
//         .where((chat) =>
//             chat.receiver == userProvider.email ||
//             chat.sender == userProvider.email)
//         .toList();
//     if (_searchQuery.isEmpty) return filtered;
//     return filtered
//         .where((chat) =>
//             chat.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
//             chat.message.toLowerCase().contains(_searchQuery.toLowerCase()))
//         .toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final filteredChats = _filteredChats;

//     return Column(
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF6B5B95), Color(0xFFD7BDE2)],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//           ),
//           child: Column(
//             children: [
//               SizedBox(height: 16),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   IconButton(
//                     icon: Icon(Icons.menu, color: Colors.white),
//                     onPressed: () {
//                       Scaffold.of(context).openDrawer();
//                     },
//                   ),
//                   CircleAvatar(
//                     radius: 20,
//                     backgroundColor: Colors.white,
//                     child: Icon(Icons.person, color: Color(0xFF6B5B95)),
//                   ),
//                 ],
//               ),
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 child: TextField(
//                   decoration: InputDecoration(
//                     hintText: 'Search message',
//                     hintStyle: TextStyle(color: Color(0xFFB0BEC5)),
//                     prefixIcon: Icon(Icons.search, color: Color(0xFFB0BEC5)),
//                     filled: true,
//                     fillColor: Colors.white.withOpacity(0.2),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(30),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: TextStyle(color: Colors.white),
//                   onChanged: (value) {
//                     setState(() {
//                       _searchQuery = value;
//                       print('Search query updated: $_searchQuery'); // Debug log
//                     });
//                   },
//                 ),
//               ),
//               TabBar(
//                 controller: _tabController,
//                 labelColor: Colors.white,
//                 unselectedLabelColor: Color(0xFFB0BEC5),
//                 indicatorColor: Colors.white,
//                 tabs: [
//                   Tab(text: 'Message'),
//                   Tab(
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text('Active'),
//                         SizedBox(width: 4),
//                         Container(
//                           width: 8,
//                           height: 8,
//                           decoration: BoxDecoration(
//                             color: Color(0xFF00C853),
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         Expanded(
//           child: TabBarView(
//             controller: _tabController,
//             children: [
//               ListView.builder(
//                 itemCount: filteredChats.length,
//                 itemBuilder: (context, index) {
//                   final chat = filteredChats[index];
//                   return ListTile(
//                     leading: Stack(
//                       children: [
//                         CircleAvatar(
//                           radius: 25,
//                           backgroundColor: Colors.grey,
//                           child: Text(
//                             chat.name[0],
//                             style: TextStyle(color: Colors.white, fontSize: 20),
//                           ),
//                         ),
//                         if (chat.isActive)
//                           Positioned(
//                             right: 0,
//                             bottom: 0,
//                             child: Container(
//                               width: 16,
//                               height: 16,
//                               decoration: BoxDecoration(
//                                 color: Color(0xFF00C853),
//                                 shape: BoxShape.circle,
//                                 border:
//                                     Border.all(color: Colors.white, width: 2),
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                     title: Text(chat.name,
//                         style: TextStyle(
//                             color: Colors.white, fontWeight: FontWeight.bold)),
//                     subtitle: Text(chat.message,
//                         style: TextStyle(color: Color(0xFFB0BEC5))),
//                     trailing: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(chat.time,
//                             style: TextStyle(
//                                 color: Color(0xFFB0BEC5), fontSize: 12)),
//                         if (chat.unread > 0)
//                           Container(
//                             margin: EdgeInsets.only(top: 4),
//                             padding: EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: Color(0xFF6B5B95),
//                               shape: BoxShape.circle,
//                             ),
//                             child: Text(
//                               chat.unread.toString(),
//                               style:
//                                   TextStyle(color: Colors.white, fontSize: 12),
//                             ),
//                           ),
//                       ],
//                     ),
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => MessageDetailScreen(chat: chat),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//               ListView.builder(
//                 itemCount: filteredChats.where((chat) => chat.isActive).length,
//                 itemBuilder: (context, index) {
//                   final activeChats =
//                       filteredChats.where((chat) => chat.isActive).toList();
//                   final chat = activeChats[index];
//                   return ListTile(
//                     leading: Stack(
//                       children: [
//                         CircleAvatar(
//                           radius: 25,
//                           backgroundColor: Colors.grey,
//                           child: Text(
//                             chat.name[0],
//                             style: TextStyle(color: Colors.white, fontSize: 20),
//                           ),
//                         ),
//                         Positioned(
//                           right: 0,
//                           bottom: 0,
//                           child: Container(
//                             width: 16,
//                             height: 16,
//                             decoration: BoxDecoration(
//                               color: Color(0xFF00C853),
//                               shape: BoxShape.circle,
//                               border: Border.all(color: Colors.white, width: 2),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     title: Text(chat.name,
//                         style: TextStyle(
//                             color: Colors.white, fontWeight: FontWeight.bold)),
//                     subtitle: Text(chat.message,
//                         style: TextStyle(color: Color(0xFFB0BEC5))),
//                     trailing: Text(chat.time,
//                         style:
//                             TextStyle(color: Color(0xFFB0BEC5), fontSize: 12)),
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => MessageDetailScreen(chat: chat),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//         Padding(
//           padding: EdgeInsets.all(8.0),
//           child: Row(
//             children: [
//               // Temporarily remove DropdownButton to simplify
//               Expanded(
//                 child: TextField(
//                   controller: _messageController,
//                   decoration: InputDecoration(
//                     hintText: 'Type a message',
//                     hintStyle: TextStyle(color: Color(0xFFB0BEC5)),
//                     border: OutlineInputBorder(),
//                   ),
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//               IconButton(
//                 icon: Icon(Icons.send, color: Color(0xFF6B5B95)),
//                 onPressed: _sendMessage,
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../models/chat.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'message_detail_screen.dart';

class ChatScreen extends StatefulWidget {
  final String role;
  const ChatScreen({super.key, required this.role});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  List<Chat> _chats = [];
  late WebSocketChannel channel;
  final _messageController = TextEditingController();
  String? _selectedReceiver;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchChats();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    channel = WebSocketChannel.connect(Uri.parse('ws://192.168.1.108:5000'));

    ///192.168.0.5
    channel.stream.listen(
      (message) {
        final data = jsonDecode(message);
        print('WebSocket received: $data');
        if (data['event'] == 'newMessage' &&
            data['data']['receiver'] == userProvider.email) {
          setState(() {
            _chats.add(Chat.fromJson(data['data']));
            print('Added new message to _chats: ${data['data']}'); 
          });
        }
      },
      onError: (error) => print('WebSocket error: $error'),
    );
  }

  @override
  void dispose() {
    _tabController?.dispose();
    channel.sink.close();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _fetchChats() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    try {
      final response = await http.get(
          Uri.parse('http://192.168.1.108:5000/chats')); // Replace with your IP
      print(
          'Response from /chats: ${response.statusCode} ${response.body}'); // Debug log
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _chats = data
              .map((json) => Chat.fromJson(json))
              .where((chat) =>
                  chat.receiver == userProvider.email ||
                  chat.sender == userProvider.email)
              .toList();
          print('Fetched chats: $_chats'); // Debug log
        });
      } else {
        print('Failed to fetch chats: ${response.statusCode}');
      }
    } catch (error) {
      print('Error fetching chats: $error');
    }
  }

  void _sendMessage() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (_messageController.text.isNotEmpty && _selectedReceiver != null) {
      final messageData = {
        'sender': userProvider.email,
        'receiver': _selectedReceiver, // Send the selected role
        'content': _messageController.text,
      };
      print('Sending message: $messageData'); 
      try {
        final response = await http.post(
          Uri.parse(
              'http://192.168.1.108:5000/send-message'), // Replace with your IP
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(messageData),
        );
        print(
            'Response from /send-message: ${response.statusCode} ${response.body}'); // Debug log
        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          if (responseData['success']) {
            setState(() {
              _chats.add(Chat.fromJson(responseData['message']));
              print(
                  'Added sent message to _chats: ${responseData['message']}'); // Debug log
            });
            _messageController.clear();
            _selectedReceiver = null; // Reset the dropdown after sending
          } else {
            print('Failed to send message: ${responseData['message']}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(
                      'Failed to send message: ${responseData['message']}')),
            );
          }
        } else {
          print('HTTP error: ${response.statusCode}');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to send message')),
          );
        }
      } catch (error) {
        print('Error sending message: $error');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending message: $error')),
        );
      }
    } else {
      print(
          'Validation failed: text=${_messageController.text}, receiver=$_selectedReceiver');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a receiver role and enter a message')),
      );
    }
  }

  List<Chat> get _filteredChats {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    List<Chat> filtered = _chats
        .where((chat) =>
            chat.receiver == userProvider.email ||
            chat.sender == userProvider.email)
        .toList();
    if (_searchQuery.isEmpty) return filtered;
    return filtered
        .where((chat) =>
            chat.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            chat.message.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredChats = _filteredChats;

    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6B5B95), Color(0xFFD7BDE2)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                  ),
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Color(0xFF6B5B95)),
                  ),
                ],
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search message',
                    hintStyle: const TextStyle(color: Color(0xFFB0BEC5)),
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFFB0BEC5)),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      print('Search query updated: $_searchQuery'); // Debug log
                    });
                  },
                ),
              ),
              TabBar(
                controller: _tabController,
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFFB0BEC5),
                indicatorColor: Colors.white,
                tabs: [
                  const Tab(text: 'Message'),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Active'),
                        const SizedBox(width: 4),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF00C853),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              ListView.builder(
                itemCount: filteredChats.length,
                itemBuilder: (context, index) {
                  final chat = filteredChats[index];
                  return ListTile(
                    leading: Stack(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.grey,
                          child: Text(
                            chat.name[0],
                            style: const TextStyle(
                                color: Colors.white, fontSize: 20),
                          ),
                        ),
                        if (chat.isActive)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: const Color(0xFF00C853),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    title: Text(chat.name,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Text(chat.message,
                        style: const TextStyle(color: Color(0xFFB0BEC5))),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(chat.time,
                            style: const TextStyle(
                                color: Color(0xFFB0BEC5), fontSize: 12)),
                        if (chat.unread > 0)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFF6B5B95),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              chat.unread.toString(),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MessageDetailScreen(chat: chat),
                        ),
                      );
                    },
                  );
                },
              ),
              ListView.builder(
                itemCount: filteredChats.where((chat) => chat.isActive).length,
                itemBuilder: (context, index) {
                  final activeChats =
                      filteredChats.where((chat) => chat.isActive).toList();
                  final chat = activeChats[index];
                  return ListTile(
                    leading: Stack(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.grey,
                          child: Text(
                            chat.name[0],
                            style: const TextStyle(
                                color: Colors.white, fontSize: 20),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00C853),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    title: Text(chat.name,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Text(chat.message,
                        style: const TextStyle(color: Color(0xFFB0BEC5))),
                    trailing: Text(chat.time,
                        style: const TextStyle(
                            color: Color(0xFFB0BEC5), fontSize: 12)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MessageDetailScreen(chat: chat),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              DropdownButton<String>(
                value: _selectedReceiver,
                hint: const Text('Select Receiver Role',
                    style: TextStyle(color: Colors.white)),
                items: ['Teacher', 'Parent', 'Student', 'Admin']
                    .where(
                        (role) => role != widget.role) // Exclude sender's role
                    .map((role) => DropdownMenuItem(
                          value: role,
                          child: Text(role,
                              style: const TextStyle(color: Colors.white)),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedReceiver = value;
                    print(
                        'Selected receiver role: $_selectedReceiver'); // Debug log
                  });
                },
                dropdownColor: const Color(0xFF2E3B3E),
              ),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'Type a message',
                    hintStyle: TextStyle(color: Color(0xFFB0BEC5)),
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Color(0xFF6B5B95)),
                onPressed: _sendMessage,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
