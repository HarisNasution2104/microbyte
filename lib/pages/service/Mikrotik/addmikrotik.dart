import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../Constans.dart';
import 'package:http/http.dart' as http;
import 'package:quickalert/quickalert.dart';
import 'package:router_os_client/router_os_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddMikrtotikPage extends StatefulWidget {
  final String connectionType;

  const AddMikrtotikPage({super.key, required this.connectionType});

  @override
  _AddMikrtotikPageState createState() => _AddMikrtotikPageState();
}

class _AddMikrtotikPageState extends State<AddMikrtotikPage> {
  late RouterOSClient client;
  String status = 'Not Connected';
  bool isConnected = false;
  bool isTesting = false;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController ipController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController portController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    ipController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    portController.dispose();
    try {
      client.close();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _connectToRouter({bool showDialogAfter = true}) async {
    String resultMessage;
    bool isSuccess = false;

    setState(() {
      isTesting = true;
      isConnected = false;
    });

    try {
      client = RouterOSClient(
        address: ipController.text,
        user: usernameController.text,
        password: passwordController.text,
        port: int.tryParse(portController.text) ?? 8728,
        useSsl: false,
        timeout: const Duration(seconds: 10),
        verbose: true,
      );

      bool loginSuccess = await client.login();

      if (!mounted) return;

      if (loginSuccess) {
        setState(() {
          status = '✅ Terhubung ke MikroTik';
          isConnected = true;
        });
        isSuccess = true;
        resultMessage = 'Berhasil terhubung ke MikroTik!';
      } else {
        setState(() {
          status = '❌ Login gagal';
          isConnected = false;
        });
        resultMessage = 'Login gagal, periksa username/password.';
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        status = '❌ Gagal koneksi: $e';
        isConnected = false;
      });
      resultMessage = 'Gagal koneksi ke MikroTik.\nError: $e';
    } finally {
      setState(() {
        isTesting = false;
      });
    }

    if (showDialogAfter && mounted) {
      _showQuickAlert(isSuccess, resultMessage);
    }
  }

  /// ✅ Kirim data ke API, lalu simpan balikan API (bukan input lokal)
  Future<void> _sendDataToApi() async {
    if (!isConnected) return;

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id') ?? 1;

    final data = {
      'user_id': userId,
      'ip': ipController.text,
      'name': nameController.text.isNotEmpty
          ? nameController.text
          : 'Koneksi ${ipController.text}',
      'username': usernameController.text,
      'password': passwordController.text,
      'port': int.tryParse(portController.text) ?? 8728,
      'status': isConnected ? 'online' : 'offline',
    };

    debugPrint("📤 Mengirim data ke API: $data");

    try {
      final response = await http.post(
        Uri.parse(
          'https://seputar-it.eu.org/MicroByte/Mikrotik/add_mikrotik.php',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      debugPrint("📥 Response: ${response.body}");

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);

        if (res['success'] == true) {
          // Ambil data router baru dari API (bukan dari form)
          final mikrotikData = res['mikrotik'];

          if (mikrotikData != null) {
            await prefs.setString('active_mikrotik', jsonEncode(mikrotikData));
            debugPrint("✅ Data mikrotik disimpan ke SharedPreferences:");
            debugPrint(jsonEncode(mikrotikData));
          }

          _showSuccessDialog();
        } else {
          _showQuickAlert(false, res['error'] ?? 'Gagal menambahkan router');
        }
      } else {
        _showQuickAlert(
          false,
          'Gagal kirim data ke server. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      _showQuickAlert(false, 'Terjadi error saat kirim data: $e');
    }
  }

  void _showQuickAlert(bool success, String message) {
    QuickAlert.show(
      context: context,
      type: success ? QuickAlertType.success : QuickAlertType.error,
      title: success ? 'Berhasil!' : 'Gagal!',
      text: message,
      confirmBtnText: 'Oke',
      confirmBtnColor: success ? Colors.green : Colors.red,
      backgroundColor: Colors.white,
      barrierDismissible: true,
    );
  }

  void _showSuccessDialog() {
    QuickAlert.show(
      context: context,
      type: QuickAlertType.success,
      title: 'Sukses!',
      text: 'Router berhasil disimpan!',
      confirmBtnText: 'Kembali',
      confirmBtnColor: Colors.green,
      onConfirmBtnTap: () {
        Navigator.pop(context);
        Navigator.pop(context, true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFE76F51), width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: mainColor,
        appBar: customAppBar(widget.connectionType),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama MikroTik',
                          prefixIcon: Icon(Icons.router),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Flexible(
                            flex: 5,
                            child: TextField(
                              controller: ipController,
                              decoration: const InputDecoration(
                                labelText: 'IP',
                                prefixIcon: Icon(Icons.public),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            flex: 3,
                            child: TextField(
                              controller: portController,
                              decoration: const InputDecoration(
                                labelText: 'Port',
                                prefixIcon: Icon(Icons.settings_input_antenna),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: usernameController,
                        decoration: const InputDecoration(
                          labelText: 'Username',
                          prefixIcon: Icon(Icons.person),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: passwordController,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Status: $status',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isTesting
                                  ? null
                                  : () =>
                                        _connectToRouter(showDialogAfter: true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isTesting
                                    ? Colors.grey
                                    : mainColor,
                                foregroundColor: whiteColor,
                              ),
                              child: isTesting
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Test Koneksi'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isConnected
                                  ? () {
                                      _sendDataToApi();
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isConnected
                                    ? mainColor
                                    : Colors.grey,
                                foregroundColor: whiteColor,
                              ),
                              child: const Text('Login & Simpan'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
