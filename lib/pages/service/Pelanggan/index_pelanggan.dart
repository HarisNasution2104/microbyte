import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../Constans.dart';

class PelangganPage extends StatefulWidget {
  final int routerId;
  final String routerName;

  const PelangganPage({
    super.key,
    required this.routerId,
    required this.routerName,
  });

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> pelanggan = [];

  @override
  void initState() {
    super.initState();
    _getPelanggan();
  }

  Future<void> _getPelanggan() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(
          "https://seputar-it.eu.org/MicroByte/Mikrotik/get_pelanggan.php",
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'router_id': widget.routerId}),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          pelanggan = List<Map<String, dynamic>>.from(data['pelanggan']);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['error'] ?? 'Gagal memuat pelanggan')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Color _statusColor(String status) {
    return status == 'online' ? Colors.green : Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar('Pelanggan ${widget.routerName}'),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _getPelanggan,
              child: pelanggan.isEmpty
                  ? const Center(child: Text('Tidak ada pelanggan'))
                  : ListView.builder(
                      itemCount: pelanggan.length,
                      itemBuilder: (context, index) {
                        final user = pelanggan[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _statusColor(user['status']),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(user['name']),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Profile: ${user['profile']}'),
                                Text('Limit: ${user['uptime_limit']}'),
                              ],
                            ),
                            trailing: Text(
                              user['status'].toUpperCase(),
                              style: TextStyle(
                                color: _statusColor(user['status']),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
