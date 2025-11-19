import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../Constans.dart';
import 'service/pelanggan.dart';
import 'service/router.dart';
import 'service/mikrotik.dart';
import 'service/pembukuan.dart';
import 'service/maps.dart';
import 'service/tugasteknisi.dart';
import 'service/isolasi.dart';
import 'service/logs.dart';
class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {"icon": FontAwesomeIcons.userGroup, "label": "Pelanggan"},
      {"icon": FontAwesomeIcons.satelliteDish, "label": "Router"},
      {"icon": FontAwesomeIcons.server, "label": "Mikrotik"},
      {"icon": FontAwesomeIcons.solidNoteSticky, "label": "Pembukuan"},
      {"icon": FontAwesomeIcons.mapLocationDot, "label": "Maps"},
      {"icon": FontAwesomeIcons.thumbtack, "label": "Tugas Teknisi"},
      {"icon": FontAwesomeIcons.xmark, "label": "Isolasi"},
      {"icon": FontAwesomeIcons.clockRotateLeft, "label": "Logs Aktivitas"},
      // Tambah di sini jika ada menu lain
    ];

    return Scaffold(
      appBar: customAppBar('Manajemen', centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Menu",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 20,
            children: menuItems.map((item) {
              return KategoriIcon(
                icon: item['icon'],
                label: item['label'],
                onTap: () {
                  switch (item['label']) {
                    case "Pelanggan":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PelangganPage(),
                        ),
                      );
                      break;
                    case "Router":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RouterPage(),
                        ),
                      );
                      break;
                    case "Mikrotik":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MikrotikPage(),
                        ),
                      );
                      break;
                    case "Pembukuan":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PembukuanPage(),
                        ),
                      );
                      break;
                    case "Maps":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MapsPage(),
                        ),
                      );
                      break;
                    case "Tugas Teknisi":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TugasTeknisiPage(),
                        ),
                      );
                      break;
                    case "Isolasi":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const IsolasiPage(),
                        ),
                      );
                      break;
                    case "Logs Aktivitas":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LogsPage(),
                        ),
                      );
                      break;
                    default:
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Halaman belum tersedia')),
                      );
                  }
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class KategoriIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap; // ← tambahkan ini

  const KategoriIcon({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap, // ← aksi saat diklik
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFFE76F51).withOpacity(0.1),
            child: Icon(icon, size: 26, color: const Color(0xFFE76F51)),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
