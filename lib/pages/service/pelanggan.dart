import 'dart:convert';
import 'package:flutter/material.dart';
import '../../Constans.dart';
import 'package:router_os_client/router_os_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PelangganPage extends StatefulWidget {
  const PelangganPage({super.key});

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> pelangganList = [];
  late RouterOSClient client;

  @override
  void initState() {
    super.initState();
    _fetchPelanggan();
  }

  Future<void> _fetchPelanggan() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final storedData = prefs.getString('active_mikrotik');

      if (storedData == null) {
        throw 'Data MikroTik belum tersedia.';
      }

      final mikrotik = jsonDecode(storedData);

final ip = mikrotik['ip']?.toString() ?? '';
      final username = mikrotik['username']?.toString() ?? '';
      final password = mikrotik['password']?.toString() ?? '';
      final port = mikrotik['port'] != null
          ? int.tryParse(mikrotik['port'].toString()) ?? 8728
          : 8728;

      debugPrint('Connecting to MikroTik: $ip:$port as $username password : $password');

      client = RouterOSClient(
        address: ip,
        user: username,
        password: password,
        port: port,
        useSsl: false,
        timeout: const Duration(seconds: 5),
        verbose: true,
      );

      final loginSuccess = await client.login();
      if (!loginSuccess) {
        throw 'Login gagal, cek username/password atau port API.';
      }

      debugPrint('Login berhasil, mengambil data pelanggan...');

      // Ambil Hotspot user
      final List<Map<String, dynamic>> hotspotUsers =
          List<Map<String, dynamic>>.from(
            await client.talk(['/ip/hotspot/user/print']),
          );

      // Ambil PPPoE user
      final List<Map<String, dynamic>> pppoeUsers =
          List<Map<String, dynamic>>.from(
            await client.talk(['/ppp/secret/print']),
          );

      // Tambahkan label type supaya mudah dibedakan
      final hotspotLabeled = hotspotUsers
          .map((e) => {...e, 'type': 'Hotspot'})
          .toList();
      final pppoeLabeled = pppoeUsers
          .map((e) => {...e, 'type': 'PPPoE'})
          .toList();

      setState(() {
        pelangganList = [...hotspotLabeled, ...pppoeLabeled];
      });

      debugPrint('Jumlah pelanggan: ${pelangganList.length}');

      client.close();
    } catch (e, st) {
      debugPrint('Error fetching pelanggan: $e');
      debugPrint('StackTrace: $st');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal mengambil data: $e')));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar('Pelanggan'),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : pelangganList.isEmpty
          ? const Center(child: Text("Belum ada pelanggan"))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: pelangganList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final pelanggan = pelangganList[index];
                final isDisabled = pelanggan['disabled']?.toString() == 'true';
                final ip =
                    pelanggan['address']?.toString() ??
                    pelanggan['remote-address']?.toString() ??
                    '-';
                final type = pelanggan['type']?.toString() ?? '-';
                final name = pelanggan['name']?.toString() ?? '-';

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      isDisabled ? Icons.wifi_off : Icons.wifi,
                      color: isDisabled ? Colors.red : Colors.green,
                    ),
                    title: Text(name),
                    subtitle: Text('IP: $ip\nType: $type'),
                    trailing: Text(
                      isDisabled ? 'Offline' : 'Online',
                      style: TextStyle(
                        color: isDisabled ? Colors.red : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
