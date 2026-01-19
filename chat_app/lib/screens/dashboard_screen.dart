// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/user_provider.dart';
// import 'chat_screen.dart';
// import 'announcements_screen.dart';
// import 'notifications_screen.dart';

// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({super.key});

//   @override
//   _DashboardScreenState createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen> {
//   int _selectedIndex = 0;

//   static List<Widget> _getWidgetOptions(String role) {
//     return [
//       ChatScreen(role: role),
//       AnnouncementsScreen(),
//       NotificationsScreen(),
//     ];
//   }

//   void _onItemTapped(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final userProvider = Provider.of<UserProvider>(context);
//     final String role = userProvider.role ?? 'Student';

//     return Scaffold(
//       appBar: _selectedIndex == 0
//           ? null
//           : AppBar(
//               title: Text(_selectedIndex == 1
//                   ? 'Announcement Dashboard'
//                   : 'Notification Dashboard'),
//               backgroundColor: const Color(0xFF6B5B95),
//             ),
//       drawer: Drawer(
//         child: ListView(
//           children: [
//             DrawerHeader(
//               decoration: const BoxDecoration(color: Color(0xFF6B5B95)),
//               child:
//                   Text('$role Profile', style: TextStyle(color: Colors.white)),
//             ),
//             ListTile(
//               title:
//                   const Text('Settings', style: TextStyle(color: Colors.white)),
//               onTap: () {},
//             ),
//             ListTile(
//               title:
//                   const Text('Logout', style: TextStyle(color: Colors.white)),
//               onTap: () {
//                 userProvider.logout();
//                 Navigator.pushReplacementNamed(context, '/');
//               },
//             ),
//           ],
//         ),
//       ),
//       body: _getWidgetOptions(role)[_selectedIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         backgroundColor: const Color(0xFF1C2526),
//         selectedItemColor: const Color(0xFF6B5B95),
//         unselectedItemColor: const Color(0xFFB0BEC5),
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
//           BottomNavigationBarItem(
//               icon: Icon(Icons.announcement), label: 'Announcements'),
//           BottomNavigationBarItem(
//               icon: Icon(Icons.notifications), label: 'Notifications'),
//         ],
//         currentIndex: _selectedIndex,
//         onTap: _onItemTapped,
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../screens/chat_screen.dart';
import '../screens/announcements_screen.dart';
import '../screens/notifications_screen.dart';
import 'create_announcement_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final String role = userProvider.role ?? 'Unknown';

    final List<Widget> screens = [
      ChatScreen(role: role),
      AnnouncementsScreen(),
      NotificationsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: const Color(0xFF6B5B95),
        actions: role == 'Admin'
            ? [
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white),
                  onPressed: () =>
                      Navigator.pushNamed(context, '/create-announcement'),
                )
              ]
            : [],
      ),
      drawer: Drawer(
        child: Container(
          color: const Color(0xFF2E3B3E),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6B5B95), Color(0xFFD7BDE2)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: Color(0xFF6B5B95),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Role: $role',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.person, color: Color(0xFFB0BEC5)),
                title: const Text(
                  'Profile',
                  style: TextStyle(color: Color(0xFFB0BEC5)),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Color(0xFFB0BEC5)),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Color(0xFFB0BEC5)),
                ),
                onTap: () {
                  userProvider.logout();
                  Navigator.pushReplacementNamed(context, '/');
                },
              ),
            ],
          ),
        ),
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.announcement),
            label: 'Announcements',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF6B5B95),
        unselectedItemColor: const Color(0xFFB0BEC5),
        backgroundColor: const Color(0xFF2E3B3E),
        onTap: _onItemTapped,
      ),
    );
  }
}
