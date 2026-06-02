import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  final bool fromHomeTab; // <-- flag to hide back button
  const ProfilePage({Key? key, this.fromHomeTab = false}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isGuest = true;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userJson = prefs.getString('user_data');
    setState(() {
      _isGuest = token == null || token.isEmpty;
      _userData = userJson != null ? jsonDecode(userJson) : null;
    });
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red[100],
          child: Icon(icon, color: Colors.red[700]),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          backgroundColor: const Color(0xFF7B1E1E),
          //automaticallyImplyLeading: !widget.fromHomeTab, // <-- hide back button if from tab
        ),
        body: _isGuest
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.person_outline, size: 80, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Guest Mode',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Login to access full features'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7B1E1E),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      ),
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      child: const Text('Login'),
                    )
                  ],
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[300],
                          child: const Icon(Icons.person, size: 50, color: Colors.white),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/edit_profile');
                            },
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.red[700],
                              child: const Icon(Icons.edit, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _userData?['name'] ?? 'User Name',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _userData?['phone'] ?? '+91 9876543210',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    // Sections
                    _buildSectionCard(
                      title: 'My Addresses',
                      icon: Icons.location_on,
                      onTap: () => Navigator.pushNamed(context, '/addresses'),
                    ),
                    _buildSectionCard(
                      title: 'My Orders',
                      icon: Icons.shopping_bag,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/orders',
                        arguments: {'fromHomeTab': true}, // optional
                      ),
                    ),
                    _buildSectionCard(
                      title: 'Account Settings',
                      icon: Icons.settings,
                      onTap: () => Navigator.pushNamed(context, '/account_settings'),
                    ),
                    _buildSectionCard(
                      title: 'Logout',
                      icon: Icons.logout,
                      onTap: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.remove('token');
                        await prefs.remove('user_data');
                        setState(() {
                          _isGuest = true;
                          _userData = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
      ),
    );
  }
}
