import 'package:flutter/material.dart';
import 'package:aplikasi_peminjamann/models/equipment.dart';

class LoanFormScreen extends StatefulWidget {
  final Equipment eq;
  LoanFormScreen({required this.eq});

  @override
  State<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends State<LoanFormScreen> {
  DateTimeRange? range;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pinjam ${widget.eq.name}")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              title: Text(range == null
                  ? 'Pilih tanggal pinjam & kembali'
                  : '${range!.start.day}/${range!.start.month}/${range!.start.year} → ${range!.end.day}/${range!.end.month}/${range!.end.year}'),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: now,
                  lastDate: now.add(const Duration(days: 365)),
                );
                if (picked != null) setState(() => range = picked);
              },
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: range != null
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Peminjaman ${widget.eq.name} berhasil diajukan!')),
                      );
                      Navigator.pop(context);
                    }
                  : null,
              icon: const Icon(Icons.send),
              label: const Text("Ajukan Peminjaman"),
            )
          ],
        ),
      ),
    );
  }
}
