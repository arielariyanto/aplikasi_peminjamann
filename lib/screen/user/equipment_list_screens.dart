import 'package:flutter/material.dart';
import 'package:aplikasi_peminjamann/models/equipment.dart';
import 'package:aplikasi_peminjamann/screen/user/loan_form_screens.dart';

class EquipmentListScreen extends StatelessWidget {
  const EquipmentListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final categories = equipments.map((e) => e.category).toSet().toList();

    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Daftar Alat'),
          bottom: TabBar(
            isScrollable: true,
            labelPadding:
                const EdgeInsets.symmetric(horizontal: 24.0), // atur jarak
            tabs: categories.map((c) => Tab(text: c)).toList(),
          ),
        ),
        body: TabBarView(
          children: categories.map((category) {
            final filtered =
                equipments.where((e) => e.category == category).toList();
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final eq = filtered[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(eq.image,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(eq.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text("Kode: ${eq.code}"),
                            const SizedBox(height: 4),
                            Text(
                              eq.isAvailable ? "Tersedia" : "Dipinjam",
                              style: TextStyle(
                                color:
                                    eq.isAvailable ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed: eq.isAvailable
                                    ? () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                LoanFormScreen(eq: eq),
                                          ),
                                        );
                                      }
                                    : null,
                                child: const Text("Pinjam"),
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
