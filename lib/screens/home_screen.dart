import 'package:flutter/material.dart';
import 'hike_list_screen.dart';
import 'add_hike_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const HikeListScreen(),
    const AddHikeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hiking Tracker'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'My Hikes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Add Hike',
          ),
        ],
        selectedItemColor: Colors.brown,
      ),
    );
  }
}