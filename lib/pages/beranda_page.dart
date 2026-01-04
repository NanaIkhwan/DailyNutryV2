import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dailynutryapp/utils/rekomendasi_nutrisi.dart';

import 'chatbotpage.dart';
import 'riwayat_page.dart';
import 'package:dailynutryapp/upload_page.dart';
import 'edukasi_page.dart';
import 'profil_page.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

// =========================================================
//                    BERANDA PAGE
// =========================================================

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int _index = 0;

  final List<Widget> _pages = const [
    BerandaUtama(),
    RiwayatPage(),
    UploadPage(),
    EdukasiPage(),
    ProfilPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: _pages[_index],
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        child: const Icon(Icons.chat_rounded),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChatbotPage()),
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? theme.colorScheme.surface : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor:
          isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          onTap: (i) {
            if (i == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UploadPage()),
              );
            } else {
              setState(() => _index = i);
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Beranda"),
            BottomNavigationBarItem(icon: Icon(Icons.history), label: "Riwayat"),
            BottomNavigationBarItem(icon: Icon(Icons.upload), label: "Upload"),
            BottomNavigationBarItem(icon: Icon(Icons.school), label: "Edukasi"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
          ],
        ),
      ),
    );
  }
}

// =========================================================
//                    BERANDA UTAMA
// =========================================================

class BerandaUtama extends StatefulWidget {
  const BerandaUtama({super.key});

  @override
  State<BerandaUtama> createState() => _BerandaUtamaState();
}

class _BerandaUtamaState extends State<BerandaUtama> {
  final List<String> namaHari = [
    "Sen",
    "Sel",
    "Rab",
    "Kam",
    "Jum",
    "Sab",
    "Min"
  ];

  // Dummy fallback
  final List<FlSpot> dataGula =
  const [
    FlSpot(1, 40),
    FlSpot(2, 60),
    FlSpot(3, 45),
    FlSpot(4, 80),
    FlSpot(5, 70),
    FlSpot(6, 50),
    FlSpot(7, 60)
  ];
  final List<FlSpot> dataGaram =
  const [
    FlSpot(1, 20),
    FlSpot(2, 30),
    FlSpot(3, 25),
    FlSpot(4, 40),
    FlSpot(5, 35),
    FlSpot(6, 30),
    FlSpot(7, 32)
  ];
  final List<FlSpot> dataLemak =
  const [
    FlSpot(1, 55),
    FlSpot(2, 65),
    FlSpot(3, 60),
    FlSpot(4, 75),
    FlSpot(5, 72),
    FlSpot(6, 68),
    FlSpot(7, 70)
  ];

  List<FlSpot> weeklySugar = [];
  List<FlSpot> weeklySalt = [];
  List<FlSpot> weeklyFat = [];
  bool isLoadingWeekly = true;

  double sugar = 0,
      salt = 0,
      fat = 0;
  bool isLoadingDaily = true;

  // ================= API =================

  Future<void> fetchDailySummary() async {
    try {
      final res = await http.get(Uri.parse(
          "https://june-chattable-tora.ngrok-free.dev/analysis/summary/daily"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          sugar = (data["total"]["sugar"] ?? 0).toDouble();
          salt = (data["total"]["salt"] ?? 0).toDouble();
          fat = (data["total"]["fat"] ?? 0).toDouble();
          isLoadingDaily = false;
        });
      }
    } catch (_) {
      isLoadingDaily = false;
    }
  }

  Future<void> fetchWeeklySummary() async {
    try {
      final res = await http.get(Uri.parse(
          "https://june-chattable-tora.ngrok-free.dev/analysis/summary/weekly"));
      if (res.statusCode == 200) {
        final List list = json.decode(res.body)["data"];
        setState(() {
          weeklySugar =
              List.generate(list.length, (i) =>
                  FlSpot(i + 1, list[i]["sugar_pct"].toDouble()));
          weeklySalt =
              List.generate(list.length, (i) =>
                  FlSpot(i + 1, list[i]["salt_pct"].toDouble()));
          weeklyFat =
              List.generate(list.length, (i) =>
                  FlSpot(i + 1, list[i]["fat_pct"].toDouble()));
          isLoadingWeekly = false;
        });
      }
    } catch (_) {
      isLoadingWeekly = false;
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDailySummary();
    fetchWeeklySummary();
  }

  // ================= UI HELPERS =================

  BoxDecoration cardDecoration(ThemeData theme, bool isDark) =>
      BoxDecoration(
        color: isDark ? theme.colorScheme.surface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      );

  Widget sectionTitle(IconData icon, String text, ThemeData theme,
      bool isDark) {
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(text,
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black)),
      ],
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      color: isDark ? theme.colorScheme.background : Colors.grey.shade50,
      child: Column(
        children: [
          _buildHeader(theme),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                sectionTitle(
                    Icons.restaurant, "Konsumsi Harian Anda", theme, isDark),
                const SizedBox(height: 16),
                _buildDailyCard(theme, isDark),
                const SizedBox(height: 32),
                sectionTitle(
                    Icons.analytics, "Konsumsi Mingguan (%)", theme, isDark),
                const SizedBox(height: 16),
                _buildWeeklyChart(theme, isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          theme.colorScheme.primary,
          theme.colorScheme.primary.withOpacity(0.8),
        ]),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Halo! 👋", style: TextStyle(color: Colors.white70)),
              Text(
                FirebaseAuth.instance.currentUser?.displayName ?? "User",
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ]),
            const Icon(Icons.notifications, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(ThemeData theme, bool isDark) {
    return Container(
      decoration: cardDecoration(theme, isDark),
      height: 280,
      clipBehavior: Clip.antiAlias, // ⬅️ PENTING: POTONG CHART
      child: isLoadingWeekly
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 24, 12),
        child: LineChart(
          LineChartData(
            minX: 1,
            maxX: 7,
            minY: 0,
            maxY: 110,

            clipData: FlClipData.all(), // ⬅️ WAJIB

            borderData: FlBorderData(show: false),

            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1, // ⬅️ CEGAH HARI DOBEL
                  reservedSize: 28, // ⬅️ RUANG LABEL
                  getTitlesWidget: (value, _) {
                    final index = value.toInt() - 1;
                    if (index >= 0 && index < namaHari.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          namaHari[index],
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                ),
              ),
              topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),

            lineBarsData: [
              _line(
                theme.colorScheme.primary,
                weeklySugar.isEmpty ? dataGula : weeklySugar,
              ),
              _line(
                Colors.orange,
                weeklySalt.isEmpty ? dataGaram : weeklySalt,
              ),
              _line(
                Colors.red,
                weeklyFat.isEmpty ? dataLemak : weeklyFat,
              ),
            ],
          ),
        ),
      ),
    );
  }

  LineChartBarData _line(Color color, List<FlSpot> data) {
    return LineChartBarData(
      isCurved: true,
      color: color,
      barWidth: 3,
      dotData: FlDotData(show: true),
      spots: data,
    );
  }

  Widget _buildDailyCard(ThemeData theme, bool isDark) {
    if (isLoadingDaily) {
      return Container(
        height: 200,
        decoration: cardDecoration(theme, isDark),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      decoration: cardDecoration(theme, isDark),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildItem("Gula", sugar, 50, theme),
          const Divider(),
          _buildItem("Garam", salt, 5, theme),
          const Divider(),
          _buildItem("Lemak", fat, 70, theme),
        ],
      ),
    );
  }

  Widget _buildItem(String nama, double val, double max, ThemeData theme) {
    final double percent = (val / max).clamp(0.0, 1.0).toDouble();

    final rec = getNutritionRecommendation(
      type: nama.toLowerCase(),
      current: val,
      max: max,
    );

    Color barColor = theme.colorScheme.primary;
    if (percent > 0.9) {
      barColor = Colors.red;
    } else if (percent > 0.7) {
      barColor = Colors.orange;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ====== TITLE ======
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              nama,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              "${(percent * 100).toStringAsFixed(0)}%",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: barColor,
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),

        Text(
          "${val.toStringAsFixed(1)} g / $max g",
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 8),

        // ====== PROGRESS ======
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 8,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(barColor),
          ),
        ),

        // ====== REKOMENDASI ======
        if (rec != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: rec.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: rec.color.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: rec.color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    rec.message,
                    style: TextStyle(
                      fontSize: 12,
                      color: rec.color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}