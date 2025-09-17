import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TesFirestore extends StatelessWidget {
  const TesFirestore({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tes Firestore")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection("daftar_alat").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error ambil data"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Data kosong"));
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              return ListTile(
                title: Text(doc["nama"] ?? "Tanpa nama"),
                subtitle: Text(doc["keterangan"] ?? "Tanpa keterangan"),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
