import 'package:flutter/material.dart';
import 'package:aplikasi_peminjamann/models/equipment.dart';
import 'package:aplikasi_peminjamann/screen/user/profile_screens.dart';
import 'package:aplikasi_peminjamann/screen/user/history_screens.dart';
import 'package:aplikasi_peminjamann/screen/user/equipment_list_screens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final total = equipments.length;
    final tersedia = equipments.where((e) => e.isAvailable).length;
    final dipinjam = total - tersedia;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard User"),
        leading: IconButton(
          icon: const Icon(Icons.person),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProfileScreen()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Halo, Selamat Datang 👋",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                _buildStatCard("Tersedia", tersedia, Colors.green),
                const SizedBox(width: 12),
                _buildStatCard("Dipinjam", dipinjam, Colors.red),
              ],
            ),
            const SizedBox(height: 20),

            Text("Fitur Cepat", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildMiniFeature(Icons.history, "Riwayat", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HistoryScreen()),
                  );
                }),
                _buildMiniFeature(Icons.pending_actions, "Status", () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Tidak ada peminjaman aktif")),
                  );
                }),
                _buildMiniFeature(Icons.list_alt, "Semua Alat", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EquipmentListScreen()),
                  );
                }),
                _buildMiniFeature(Icons.help, "Bantuan", () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Bantuan"),
                      content: const Text(
                          "Hubungi petugas untuk info lebih lanjut.\n"
                          "Atau cek peraturan di papan pengumuman."),
                      actions: [
                        TextButton(
                          child: const Text("Tutup"),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                "$count",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 6),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniFeature(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: const Color(0xFF7C3AED)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
