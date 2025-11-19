import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../Constans.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:router_os_client/router_os_client.dart';

class RouterDetailPage extends StatefulWidget {
  final Map<String, dynamic> router;
  const RouterDetailPage({super.key, required this.router});

  @override
  State<RouterDetailPage> createState() => _RouterDetailPageState();
}

class _RouterDetailPageState extends State<RouterDetailPage> {
  bool isTesting = false;
  String status = 'Belum terhubung';

  /// Fungsi untuk menghubungkan router dan menyimpan sebagai router aktif
  Future<void> _connectAndSetActive() async {
    if (isTesting) return;

    setState(() {
      isTesting = true;
      status = '🔄 Menguji koneksi ke MikroTik...';
    });

    String resultStatus = '❌ Gagal koneksi';

    try {
      final ip = widget.router['ip'] ?? widget.router['ip_address'] ?? '';
      final username = widget.router['username'] ?? '';
      final password = widget.router['password'] ?? '';
      final port =
          int.tryParse(widget.router['port']?.toString() ?? '') ??
          int.tryParse(widget.router['api_port']?.toString() ?? '') ??
          8728;

      debugPrint("🔌 Mencoba konek ke: $ip:$port user:$username");

      // Koneksi ke router nyata
      final client = RouterOSClient(
        address: ip,
        user: username,
        password: password,
        port: port,
        useSsl: false,
        timeout: const Duration(seconds: 15),
      );

      final connected = await client.login();
      if (connected) {
        resultStatus = '✅ Terhubung ke MikroTik';
        client.close();

        // Simpan router ini sebagai router aktif
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('active_mikrotik', jsonEncode(widget.router));

        debugPrint("💾 Router aktif tersimpan: ${jsonEncode(widget.router)}");

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Router ini sekarang menjadi router aktif 🎉'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        resultStatus =
            '❌ Login gagal, periksa username/password atau port API.';
      }
    } catch (e) {
      resultStatus = '❌ Terjadi kesalahan: $e';
      debugPrint(resultStatus);
    } finally {
      if (mounted) {
        setState(() {
          status = resultStatus;
          isTesting = false;
        });
      }
    }
  }

  /// Dialog konfirmasi sebelum ganti router aktif
  void _confirmSwitchRouter() {
    QuickAlert.show(
      context: context,
      type: QuickAlertType.confirm,
      title: 'Ganti Router Aktif?',
      text:
          'Apakah Anda yakin ingin menjadikan "${widget.router['name']}" sebagai MikroTik utama?',
      confirmBtnText: 'Ya, Hubungkan',
      cancelBtnText: 'Batal',
      confirmBtnColor: Colors.green,
      onConfirmBtnTap: () {
        Navigator.pop(context);
        _connectAndSetActive();
      },
      onCancelBtnTap: () => Navigator.pop(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    print(widget.router);
    return Scaffold(
      appBar: customAppBar(widget.router['name'] ?? 'Detail Router'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.router, color: Colors.blue),
                      title: Text(
                        widget.router['name'] ?? '-',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text('Nama Router'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.public, color: Colors.green),
                      title: Text(
                        widget.router['ip'] ??
                            widget.router['ip_address'] ??
                            '-',
                        style: const TextStyle(fontSize: 16),
                      ),
                      subtitle: const Text('IP Address'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(
                        Icons.settings_input_antenna,
                        color: Colors.orange,
                      ),
                      title: Text(
                        widget.router['port']?.toString() ??
                            widget.router['api_port']?.toString() ??
                            '-',
                        style: const TextStyle(fontSize: 16),
                      ),
                      subtitle: const Text('Port API'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        status.contains('✅')
                            ? Icons.check_circle
                            : status.contains('❌')
                            ? Icons.error
                            : Icons.hourglass_top,
                        color: status.contains('✅')
                            ? Colors.green
                            : status.contains('❌')
                            ? Colors.red
                            : Colors.orange,
                      ),
                      title: Text(
                        status,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: status.contains('✅')
                              ? Colors.green
                              : status.contains('❌')
                              ? Colors.red
                              : Colors.orange,
                        ),
                      ),
                      subtitle: const Text('Status Koneksi'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isTesting ? null : _confirmSwitchRouter,
                icon: isTesting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.swap_horiz),
                label: Text(
                  isTesting ? 'Menguji Koneksi...' : 'Jadikan Router Aktif',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainColor,
                  foregroundColor: whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
