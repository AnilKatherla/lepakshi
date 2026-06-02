import 'package:flutter/material.dart';
// ...existing code...
import 'home_screen.dart';
import 'categories_screen.dart';
import 'add_banner_screen.dart';
import 'add_category_screen.dart';
import 'add_product_screen.dart';
import 'profile_page.dart';

class MainTabsScreen extends StatefulWidget {
  const MainTabsScreen({Key? key}) : super(key: key);

  @override
  _MainTabsScreenState createState() => _MainTabsScreenState();
}

class _MainTabsScreenState extends State<MainTabsScreen> {
  int _selectedIndex = 0;

  final List<Widget> _tabs = [
    HomeScreen(),
    CategoriesScreen(),
    AddBannerScreen(),
    AddCategoryScreen(),
    AddProductScreen(),
    ProfilePage(),
  ];

  void _onTap(int idx) {
    setState(() => _selectedIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.photo_library), label: 'Add Banner'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'Add Category'),
          BottomNavigationBarItem(icon: Icon(Icons.production_quantity_limits), label: 'Add Product'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
