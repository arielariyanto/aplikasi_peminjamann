import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminEquipmentListScreen extends StatelessWidget {
  final TextEditingController _searchEquipCtrl = TextEditingController();

  AdminEquipmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelola Alat")),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchEquipCtrl,
              decoration: const InputDecoration(
                hintText: "Cari alat...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) {
                (context as Element).markNeedsBuild();
              },
            ),
          ),

          // 📄 List Data
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("daftar_alat")
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("Error mengambil data"));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  final nama = (data["nama"] ?? "").toString().toLowerCase();
                  final kode = (data["kode"] ?? "").toString().toLowerCase();
                  return nama.contains(_searchEquipCtrl.text.toLowerCase()) ||
                      kode.contains(_searchEquipCtrl.text.toLowerCase());
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text("Belum ada data alat"));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: data["imageUrl"] != null
                            ? Image.network(
                                data["imageUrl"],
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.image_not_supported),
                        title: Text(data["nama"] ?? "Tanpa nama"),
                        subtitle: Text(
                          "Kode: ${data["kode"] ?? '-'}\n${data["keterangan"] ?? ''}",
                        ),

                        // 🔘 Status + Edit/Delete
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ✅ Switch Tersedia/Dipinjam
                            Switch(
                              value: data["tersedia"] ?? true,
                              onChanged: (val) {
                                FirebaseFirestore.instance
                                    .collection("daftar_alat")
                                    .doc(docs[i].id)
                                    .update({"tersedia": val});
                              },
                            ),

                            // ✏️ Edit
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  _showEditDialog(context, docs[i].id, data),
                            ),

                            // 🗑️ Delete
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection("daftar_alat")
                                    .doc(docs[i].id)
                                    .delete();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ➕ Tambah Alat
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  // 📌 Tambah Alat
  void _showAddDialog(BuildContext context) {
    final TextEditingController namaCtrl = TextEditingController();
    final TextEditingController kodeCtrl = TextEditingController();
    final TextEditingController ketCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Tambah Alat"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: "Nama Alat")),
              TextField(
                  controller: kodeCtrl,
                  decoration: const InputDecoration(labelText: "Kode Alat")),
              TextField(
                  controller: ketCtrl,
                  decoration: const InputDecoration(labelText: "Keterangan")),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Batal")),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection("daftar_alat").add({
                  "nama": namaCtrl.text,
                  "kode": kodeCtrl.text,
                  "keterangan": ketCtrl.text,
                  "tersedia": true,
                });
                Navigator.pop(context);
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  // 📌 Edit Alat
  void _showEditDialog(
      BuildContext context, String id, Map<String, dynamic> data) {
    final TextEditingController namaCtrl =
        TextEditingController(text: data["nama"]);
    final TextEditingController kodeCtrl =
        TextEditingController(text: data["kode"]);
    final TextEditingController ketCtrl =
        TextEditingController(text: data["keterangan"]);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Alat"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: "Nama Alat")),
              TextField(
                  controller: kodeCtrl,
                  decoration: const InputDecoration(labelText: "Kode Alat")),
              TextField(
                  controller: ketCtrl,
                  decoration: const InputDecoration(labelText: "Keterangan")),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Batal")),
            ElevatedButton(
              onPressed: () async {
                final Map<String, dynamic> updatedData = {};

                if (namaCtrl.text.isNotEmpty) {
                  updatedData["nama"] = namaCtrl.text;
                }
                if (kodeCtrl.text.isNotEmpty) {
                  updatedData["kode"] = kodeCtrl.text;
                }
                if (ketCtrl.text.isNotEmpty) {
                  updatedData["keterangan"] = ketCtrl.text;
                }

                if (updatedData.isNotEmpty) {
                  await FirebaseFirestore.instance
                      .collection("daftar_alat")
                      .doc(id)
                      .update(updatedData);
                }

                Navigator.pop(context);
              },
              child: const Text("Update"),
            )
          ],
        );
      },
    );
  }
}
