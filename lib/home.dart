import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Login.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'Constans.dart';
import 'pages/dashboard.dart';
import 'pages/settings.dart';
import 'pages/services.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final items = const [
    Icon(FontAwesomeIcons.layerGroup, size: 25, color: Colors.white),
    Icon(FontAwesomeIcons.solidFileLines, size: 25, color: Colors.white),
    Icon(FontAwesomeIcons.houseChimney, size: 25, color: Colors.white),
    Icon(FontAwesomeIcons.wrench, size: 25, color: Colors.white),
    Icon(FontAwesomeIcons.gear, size: 25, color: Colors.white),
  ];

  int index = 2;
  String? userEmail;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userEmail = prefs.getString('email');
    });

    if (userEmail == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CurvedNavigationBar(
        items: items,
        index: index,
        onTap: (selectedIndex) {
          setState(() {
            index = selectedIndex;
          });
        },
        height: 75,
        color: mainColor,
        backgroundColor: Colors.transparent,
        animationDuration: const Duration(milliseconds: 300),
      ),
      body: Container(
        color: whiteColor,
        width: double.infinity,
        height: double.infinity,
        alignment: Alignment.center,
        child: getSelectedWidget(index: index),
      ),
    );
  }

  Widget getSelectedWidget({required int index}) {
    switch (index) {
      case 0:
        return const ServicesPage();
      case 1:
        return const DashboardPage();
      case 2:
        return const DashboardPage();
      case 3:
        return const DashboardPage();
      case 4:
        return const SettingsPage();
      default:
        return const DashboardPage();
    }
  }
}

