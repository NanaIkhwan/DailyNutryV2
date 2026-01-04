import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'beranda_page.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  bool isLoading = true;
  List<dynamic> riwayat = [];

  @override
  void initState() {
    super.initState();
    fetchRiwayat();
  }

  // ================= API =================

  Future<void> fetchRiwayat() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(
        "https://june-chattable-tora.ngrok-free.dev/analysis/history",
      ));
      if (res.statusCode == 200) {
        riwayat = json.decode(res.body)["data"] ?? [];
      }
    } catch (_) {}
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> deleteRiwayat(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Riwayat"),
        content: const Text("Yakin ingin menghapus data ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus")),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await http.delete(Uri.parse(
        "https://june-chattable-tora.ngrok-free.dev/analysis/history/$id",
      ));
      fetchRiwayat();
    } catch (_) {}
  }

  // ================= HELPERS =================

  String formatDate(String? v) {
    if (v == null) return "-";
    try {
      return DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(v));
    } catch (_) {
      return v;
    }
  }

  BoxDecoration card(bool isDark, ThemeData theme) => BoxDecoration(
    color: isDark ? theme.colorScheme.surface : Colors.white,
    borderRadius: BorderRadius.circular(18),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
        blurRadius: 10,
        offset: const Offset(0, 4),
      )
    ],
  );

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? theme.colorScheme.background : Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Riwayat',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [
                theme.colorScheme.primary.withOpacity(0.9),
                theme.colorScheme.primary.withOpacity(0.7),
              ]
                  : [
                theme.colorScheme.primary,
                theme.colorScheme.primary.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const BerandaPage()),
            );
          },
        ),
        actions: [
          if (riwayat.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: "Refresh",
              onPressed: fetchRiwayat,
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : riwayat.isEmpty
          ? _emptyState(theme, isDark)
          : RefreshIndicator(
        onRefresh: fetchRiwayat,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: riwayat.length,
          itemBuilder: (_, i) {
            final item = riwayat[i];
            final id = item["upload_id"] ?? item["id"];

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: card(isDark, theme),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Hasil Scan",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteRiwayat(id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatDate(item["created_at"]),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _nutri("Gula", item["sugar"], Icons.cookie, theme.colorScheme.primary),
                      _nutri("Garam", item["salt"], Icons.grain, Colors.orange),
                      _nutri("Lemak", item["fat"], Icons.water_drop, Colors.red),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ================= WIDGET =================

  Widget _nutri(String label, dynamic val, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
        Text("$val g", style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _emptyState(ThemeData theme, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            "Belum ada riwayat",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Riwayat pemeriksaan akan muncul di sini",
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}