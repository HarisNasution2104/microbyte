import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../Constans.dart';
import 'Mikrotik/detail_mikrotik.dart';
import 'Mikrotik/addmikrotik.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MikrotikPage extends StatefulWidget {
  const MikrotikPage({super.key});

  @override
  State<MikrotikPage> createState() => _MikrotikPageState();
}

class _MikrotikPageState extends State<MikrotikPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> routers = [];
  bool isLoading = true;
  int userId = 1;

  @override
  void initState() {
    super.initState();
    fetchMikrotik();
    _printActiveRouter();
  }

  Future<void> fetchMikrotik() async {
    if (!mounted) return; // tambahan
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(
          'https://seputar-it.eu.org/MicroByte/Mikrotik/get_mikrotik.php',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId}),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          routers = List<Map<String, dynamic>>.from(data['routers']);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['error'] ?? 'Gagal memuat data')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _printActiveRouter() async {
    final prefs = await SharedPreferences.getInstance();
    final activeRouter = prefs.getString('active_mikrotik');
    if (activeRouter != null) {
      final routerData = jsonDecode(activeRouter);
      print('Router aktif saat ini: $routerData');
      print('Password: ${routerData['password']}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredRouters = routers
        .where(
          (r) => r['name'].toString().toLowerCase().contains(
            _searchController.text.toLowerCase(),
          ),
        )
        .toList();

    return Scaffold(
      appBar: customAppBar('My Mikrotik'),
      body: RefreshIndicator(
        onRefresh: fetchMikrotik,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Cari Router...',
                  prefixIcon: const Icon(
                    FontAwesomeIcons.searchengin,
                    color: mainColor,
                  ),
                  border: OutlineInputBorder(
                    borderSide: const BorderSide(color: mainColor),
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onChanged: (value) => setState(() {}),
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredRouters.isEmpty
                  ? const Center(child: Text('Belum ada router'))
                  : ListView.builder(
                      itemCount: filteredRouters.length,
                      itemBuilder: (context, index) {
                        final router = filteredRouters[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: router['status'] == 'online'
                                  ? Colors.green
                                  : Colors.red,
                              child: const Icon(
                                Icons.router,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(router['name']),
                            subtitle: Text(
                              '${router['ip']} : ${router['port']}',
                            ),
                            trailing: Text(router['status']),
                            onTap: () async {
                              // Kirim data router lengkap ke halaman detail
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      RouterDetailPage(router: router),
                                ),
                              );
                              fetchMikrotik();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text(
                'Pilih Tipe Koneksi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddMikrtotikPage(
                            connectionType: 'IP Publik',
                          ),
                        ),
                      );
                      if (result == true) fetchMikrotik();
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.blue,
                          child: Icon(
                            Icons.public,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('IP Publik'),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const AddMikrtotikPage(connectionType: 'VPN'),
                        ),
                      );
                      if (result == true) fetchMikrotik();
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.green,
                          child: Icon(
                            Icons.vpn_lock,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('VPN'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        backgroundColor: mainColor,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
