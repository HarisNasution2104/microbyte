import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Constans.dart';
import 'TransaksiChart.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool showPemasukan = false;
  bool showPengeluaran = false;

  String lokasi = 'Memuat lokasi...';
  String timestamp = '';

  Timer? _timer;

  // Dummy data
  int totalTransaksi = 150;
  int totalPenjualan = 12000000;
  int totalKeuntungan = 5000000;
  int totalProduk = 25;

  String username = '';
  String email = '';

  @override
  void initState() {
    super.initState();

    // Inisialisasi timestamp langsung, tanpa tunggu lokasi
    timestamp = DateFormat('EE, d MM y', 'id_ID').format(DateTime.now());

    _loadUserData();
    _loadLokasiDanWaktu();
    _loadRouters();
    // Update timestamp tiap menit
    _timer = Timer.periodic(Duration(minutes: 1), (timer) {
      if (!mounted) return;
      setState(() {
        timestamp = DateFormat('EE, d MM y', 'id_ID').format(DateTime.now());
      });
    });
  }

  // Fungsi untuk menampilkan daftar router dari SharedPreferences
  Future<void> _loadRouters() async {
    final prefs = await SharedPreferences.getInstance();
    String? routersJson = prefs.getString('routers');

    if (routersJson != null) {
      List<dynamic> routers = jsonDecode(routersJson);
      
      print("📦 Daftar router dari SharedPreferences:");
      print(jsonEncode(routers));
    } else {
      print("📦 Tidak ada router tersimpan.");
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('username');
    final savedEmail = prefs.getString('email');

    if (!mounted) return;
    setState(() {
      username = savedName ?? '';
      email = savedEmail ?? '';
    });
  }

  Future<void> _loadLokasiDanWaktu() async {
    try {
      // Cek izin lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // Kalau izin ditolak, jangan lanjut
        if (!mounted) return;
        setState(() {
          lokasi = 'Izin lokasi ditolak';
          timestamp = DateFormat(
            'EEEE, d MMMM y HH:mm',
            'id_ID',
          ).format(DateTime.now());
        });
        return;
      }

      // Ambil posisi
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );

      // Reverse geocoding
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks.first;

      if (!mounted) return;
      setState(() {
        // Gabungkan lokasi secara aman (cek null/empty)
        lokasi = [
          place.subAdministrativeArea, // contoh: Kabupaten/Majalingka
          place.locality, // contoh: Kota/Kecamatan/Cikijing
        ].where((e) => e != null && e.isNotEmpty).join(', ');

        timestamp = DateFormat('EE, d MM y', 'id_ID').format(DateTime.now());
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        lokasi = 'Lokasi tidak tersedia';
        timestamp = DateFormat('EE, d MM y', 'id_ID').format(DateTime.now());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    final List<Map<String, dynamic>> dashboardCards = [
      {
        'title': 'Transaksi',
        'value': totalTransaksi.toString(),
        'icon': FontAwesomeIcons.receipt,
      },
      {
        'title': 'Penjualan',
        'value': currencyFormatter.format(totalPenjualan),
        'icon': FontAwesomeIcons.scroll,
      },
      {
        'title': 'Keuntungan',
        'value': currencyFormatter.format(totalKeuntungan),
        'icon': FontAwesomeIcons.coins,
      },
      {
        'title': 'Total Produk',
        'value': totalProduk.toString(),
        'icon': FontAwesomeIcons.boxArchive,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: mainColor,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, size: 15, color: Colors.white70),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    lokasi,
                    style: const TextStyle(
                      fontSize: 18, // diperbesar
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.access_time, size: 13, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  timestamp,
                  style: const TextStyle(
                    fontSize: 15, // sedikit lebih besar
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                // aksi logout
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem(value: 'settings', child: Text('Settings')),
                PopupMenuItem(value: 'logout', child: Text('Logout')),
              ];
            },
            icon: Icon(Icons.more_vert, color: whiteColor),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: mainColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 30),
                    title: Text(
                      'Hai $username!',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                    ),
                    subtitle: Row(
                      children: [
                        Icon(Icons.email, color: Colors.white54, size: 18),
                        SizedBox(width: 8),
                        Text(
                          email,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: Colors.white54),
                        ),
                      ],
                    ),
                    trailing: const CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage(
                        'assets/images/default_avatar.png',
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        // Pemasukan
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pemasukan',
                              style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                SizedBox(
                                  width:
                                      120, // sesuaikan agar cukup menampung nilai terpanjang
                                  child: Text(
                                    showPemasukan
                                        ? currencyFormatter.format(8500000)
                                        : '*****',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      showPemasukan = !showPemasukan;
                                    });
                                  },
                                  child: Icon(
                                    showPemasukan
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    size: 18,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Pengeluaran
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengeluaran',
                              style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 120, // harus sama seperti di pemasukan
                                  child: Text(
                                    showPengeluaran
                                        ? currencyFormatter.format(3500000)
                                        : '*****',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      showPengeluaran = !showPengeluaran;
                                    });
                                  },
                                  child: Icon(
                                    showPengeluaran
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    size: 18,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
            // Horizontal Dashboard Cards
            SizedBox(
              height: size.height * .25,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: dashboardCards.length,
                itemBuilder: (context, index) {
                  final card = dashboardCards[index];
                  return Container(
                    width: 180,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 20,
                    ),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE76F51).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon (circle)
                        Container(
                          height: 50,
                          width: 50,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            card['icon'],
                            color: Color(0xFFE76F51),
                            size: 28,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card['title'],
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              card['value'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Tambahkan grafik transaksi
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: TransaksiChart(),
            ),
          ],
        ),
      ),
    );
  }
}
