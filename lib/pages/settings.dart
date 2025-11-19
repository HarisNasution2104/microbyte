import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Constans.dart';
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Map<String, dynamic>? userData;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

Future<void> fetchUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    print("📦 user_id dari SharedPreferences: $userId");

    if (userId == null) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      return;
    }

    final url = Uri.parse(
      'https://ubuntu.seputar-it.eu.org/bytecom/Settings/get_user.php?id=$userId',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          if (!mounted) return;
          setState(() {
            userData = data['user'];
            isLoading = false;
          });
        } else {
          if (!mounted) return;
          setState(() {
            isLoading = false;
          });
          print('Error: ${data['message']}');
        }
      } else {
        print('Failed to fetch user data');
        if (!mounted) return;
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error: $e');
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }


  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Hapus semua data login

    // Arahkan kembali ke halaman login
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar('Profile', centerTitle: true),
      // body: isLoading
      //     ? const Center(child: CircularProgressIndicator())
      //     : SingleChildScrollView(
      body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card Profil Pengguna
                  Card(
                    margin: const EdgeInsets.only(bottom: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundImage:
                                userData?['profile_picture'] != null
                                ? NetworkImage(userData!['profile_picture'])
                                : const AssetImage(
                                        'assets/images/default_avatar.png',
                                      )
                                      as ImageProvider,
                          ),

                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userData?['username'] ?? 'Nama Pengguna',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                userData?['email'] ?? 'email@example.com',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              // Aksi untuk mengedit profil
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Card Pengaturan
                  Card(
                    margin: const EdgeInsets.only(bottom: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.account_circle),
                          title: const Text('My Account'),
                          onTap: () {
                            // Aksi untuk My Account
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.face),
                          title: const Text('Face ID'),
                          onTap: () {
                            // Aksi untuk Face ID
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.notifications),
                          title: const Text('Notifications'),
                          onTap: () {
                            // Aksi untuk Notifications
                          },
                        ),
                        // ListTile(
                        //   leading: Icon(Icons.lock),
                        //   title: Text('Privacy & Security'),
                        //   onTap: () {
                        //     Navigator.push(
                        //       context,
                        //       MaterialPageRoute(
                        //         builder: (context) =>
                        //             const ChangePasswordPage(),
                        //       ),
                        //     );
                        //   },
                        // ),
                        ListTile(
                          leading: Icon(Icons.logout),
                          title: Text('Logout'),
                          onTap: logout,
                        ),
                      ],
                    ),
                  ),
                  Text('More'),
                  SizedBox(height: 5),
                  Card(
                    margin: const EdgeInsets.only(bottom: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.account_circle),
                          title: const Text('Help'),
                          onTap: () {
                            // Aksi untuk My Account
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.face),
                          title: const Text('About'),
                          onTap: () {
                            // Aksi untuk Face ID
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
