import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class AdminEquipmentListScreen extends StatefulWidget {
  const AdminEquipmentListScreen({super.key});

  @override
  State<AdminEquipmentListScreen> createState() =>
      _AdminEquipmentListScreenState();
}

class _AdminEquipmentListScreenState extends State<AdminEquipmentListScreen> {
  final TextEditingController _searchEquipCtrl = TextEditingController();

  File? _selectedImageFile; // Android/iOS
  Uint8List? _selectedImageBytes; // Web
  String? _fileName;

  bool _isSaving = false; // status simpan/update
  bool _isUploadingImage = false; // status upload gambar
  double _uploadProgress = 0.0; // progres upload gambar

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
              onChanged: (_) => setState(() {}),
            ),
          ),

          // 📄 List Data
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("daftar_alat")
                  .orderBy("createdMillis", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                      child: Text("Gagal memuat data, cek Firestore."));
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
                    DateTime created = DateTime.fromMillisecondsSinceEpoch(
                        data["createdMillis"] ?? 0);
                    String formattedDate =
                        "${created.day}-${created.month}-${created.year} ${created.hour}:${created.minute}";

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: (data["imageUrl"] != null &&
                                (data["imageUrl"] as String).isNotEmpty)
                            ? Image.network(
                                data["imageUrl"],
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.image_not_supported),
                        title: Text(data["nama"] ?? "Tanpa nama"),
                        subtitle: Text(
                          "Kode: ${data["kode"] ?? '-'}\n${data["keterangan"] ?? ''}\nDitambahkan: $formattedDate",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: data["tersedia"] ?? true,
                              onChanged: (val) {
                                FirebaseFirestore.instance
                                    .collection("daftar_alat")
                                    .doc(docs[i].id)
                                    .update({"tersedia": val});
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  _showEditDialog(context, docs[i].id, data),
                            ),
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

  // 📌 Pilih gambar
  Future<void> _pickImage() async {
    if (kIsWeb) {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _selectedImageBytes = result.files.single.bytes!;
          _fileName = result.files.single.name;
        });
      }
    } else {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() {
          _selectedImageFile = File(picked.path);
        });
      }
    }
  }

  // 📌 Upload Gambar (sudah diperbaiki)
  Future<String?> _uploadImage() async {
    try {
      debugPrint("🔵 Mulai upload gambar...");

      Uint8List? compressedBytes;
      if (kIsWeb && _selectedImageBytes != null) {
        compressedBytes = _selectedImageBytes;
      } else if (_selectedImageFile != null) {
        final result = await FlutterImageCompress.compressWithFile(
          _selectedImageFile!.absolute.path,
          quality: 60,
        );
        compressedBytes = result ?? await _selectedImageFile!.readAsBytes();
      }

      if (compressedBytes == null || compressedBytes.isEmpty) {
        debugPrint("⚠️ Tidak ada gambar dipilih atau file kosong");
        return null;
      }

      debugPrint("📂 Siap upload, size: ${compressedBytes.lengthInBytes} bytes");

      final storageRef = FirebaseStorage.instance
          .ref()
          .child("alat/${DateTime.now().millisecondsSinceEpoch}.jpg");

      final uploadTask = storageRef.putData(compressedBytes);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        if (snapshot.totalBytes > 0) {
          setState(() {
            _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
          });
          debugPrint(
              "Progress: ${(_uploadProgress * 100).toStringAsFixed(1)}%");
        }
      });

      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      debugPrint("✅ Upload berhasil: $url");
      return url;
    } catch (e, st) {
      debugPrint("❌ Gagal upload gambar: $e\n$st");
      return null;
    }
  }

  // 📌 Hapus gambar lama di Storage
  Future<void> _deleteOldImage(String? imageUrl) async {
    if (imageUrl == null || imageUrl.isEmpty) return;
    try {
      final ref = FirebaseStorage.instance.refFromURL(imageUrl);
      await ref.delete();
      debugPrint("🗑️ Gambar lama dihapus dari Storage");
    } catch (e) {
      debugPrint("⚠️ Gagal hapus gambar lama: $e");
    }
  }

  // 📌 Tambah Alat
  void _showAddDialog(BuildContext context) {
    final namaCtrl = TextEditingController();
    final kodeCtrl = TextEditingController();
    final ketCtrl = TextEditingController();

    _resetImage();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Tambah Alat"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildImagePreview(),
                    TextButton.icon(
                      icon: const Icon(Icons.photo),
                      label: const Text("Pilih Gambar"),
                      onPressed: () async {
                        await _pickImage();
                        setStateDialog(() {});
                      },
                    ),
                    _isUploadingImage
                        ? Column(
                            children: [
                              const SizedBox(height: 10),
                              LinearProgressIndicator(value: _uploadProgress),
                              Text(
                                "Mengunggah: ${(_uploadProgress * 100).toStringAsFixed(0)}%",
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                    TextField(
                        controller: namaCtrl,
                        decoration:
                            const InputDecoration(labelText: "Nama Alat")),
                    TextField(
                        controller: kodeCtrl,
                        decoration:
                            const InputDecoration(labelText: "Kode Alat")),
                    TextField(
                        controller: ketCtrl,
                        decoration:
                            const InputDecoration(labelText: "Keterangan")),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Batal")),
                ElevatedButton(
                  onPressed: _isSaving || _isUploadingImage
                      ? null
                      : () async {
                          try {
                            setStateDialog(() => _isSaving = true);
                            debugPrint("🔵 Mulai simpan data baru...");

                            if (namaCtrl.text.isEmpty ||
                                kodeCtrl.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Nama & kode wajib diisi")),
                              );
                              setStateDialog(() => _isSaving = false);
                              return;
                            }

                            String? imageUrl;
                            if (_selectedImageFile != null ||
                                _selectedImageBytes != null) {
                              setStateDialog(() => _isUploadingImage = true);
                              imageUrl = await _uploadImage();
                              setStateDialog(() => _isUploadingImage = false);
                            }

                            await FirebaseFirestore.instance
                                .collection("daftar_alat")
                                .add({
                              "nama": namaCtrl.text,
                              "kode": kodeCtrl.text,
                              "keterangan": ketCtrl.text,
                              "tersedia": true,
                              "imageUrl": imageUrl,
                              "createdMillis":
                                  DateTime.now().millisecondsSinceEpoch,
                            });

                            debugPrint("✅ Data baru berhasil disimpan");
                            _resetImage();
                            Navigator.of(context).pop();
                          } catch (e) {
                            debugPrint("❌ Error tambah alat: $e");
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text("Gagal menambah alat: $e")),
                            );
                          } finally {
                            setStateDialog(() {
                              _isSaving = false;
                              _isUploadingImage = false;
                            });
                          }
                        },
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text("Simpan"),
                )
              ],
            );
          },
        );
      },
    );
  }

  // 📌 Edit Alat
  void _showEditDialog(
      BuildContext context, String id, Map<String, dynamic> data) {
    final namaCtrl = TextEditingController(text: data["nama"]);
    final kodeCtrl = TextEditingController(text: data["kode"]);
    final ketCtrl = TextEditingController(text: data["keterangan"]);
    final oldImageUrl = data["imageUrl"];

    _resetImage();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Edit Alat"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildImagePreview(existingUrl: oldImageUrl),
                    TextButton.icon(
                      icon: const Icon(Icons.photo),
                      label: const Text("Ganti Gambar"),
                      onPressed: () async {
                        await _pickImage();
                        setStateDialog(() {});
                      },
                    ),
                    _isUploadingImage
                        ? Column(
                            children: [
                              const SizedBox(height: 10),
                              LinearProgressIndicator(value: _uploadProgress),
                              Text(
                                "Mengunggah: ${(_uploadProgress * 100).toStringAsFixed(0)}%",
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                    TextField(
                        controller: namaCtrl,
                        decoration:
                            const InputDecoration(labelText: "Nama Alat")),
                    TextField(
                        controller: kodeCtrl,
                        decoration:
                            const InputDecoration(labelText: "Kode Alat")),
                    TextField(
                        controller: ketCtrl,
                        decoration:
                            const InputDecoration(labelText: "Keterangan")),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Batal")),
                ElevatedButton(
                  onPressed: _isSaving || _isUploadingImage
                      ? null
                      : () async {
                          try {
                            setStateDialog(() => _isSaving = true);
                            debugPrint("🔵 Mulai update data...");

                            final updatedData = {
                              "nama": namaCtrl.text,
                              "kode": kodeCtrl.text,
                              "keterangan": ketCtrl.text,
                            };

                            if (_selectedImageFile != null ||
                                _selectedImageBytes != null) {
                              setStateDialog(() => _isUploadingImage = true);
                              debugPrint("📤 Upload gambar baru...");
                              final newUrl = await _uploadImage();
                              setStateDialog(() => _isUploadingImage = false);

                              if (newUrl != null) {
                                updatedData["imageUrl"] = newUrl;
                                await _deleteOldImage(oldImageUrl);
                              }
                            }

                            await FirebaseFirestore.instance
                                .collection("daftar_alat")
                                .doc(id)
                                .update(updatedData);

                            debugPrint("✅ Data berhasil diupdate");
                            _resetImage();
                            Navigator.pop(context);
                          } catch (e) {
                            debugPrint("❌ Error edit alat: $e");
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Gagal update alat: $e")),
                            );
                          } finally {
                            setStateDialog(() {
                              _isSaving = false;
                              _isUploadingImage = false;
                            });
                          }
                        },
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text("Update"),
                )
              ],
            );
          },
        );
      },
    );
  }

  // 🔧 Widget preview gambar
  Widget _buildImagePreview({String? existingUrl}) {
    return Container(
      width: double.infinity,
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.grey.shade200,
      ),
      child: _selectedImageFile != null
          ? Image.file(_selectedImageFile!, fit: BoxFit.cover)
          : _selectedImageBytes != null
              ? Image.memory(_selectedImageBytes!, fit: BoxFit.cover)
              : (existingUrl != null && existingUrl.isNotEmpty)
                  ? Image.network(existingUrl, fit: BoxFit.cover)
                  : const Icon(Icons.image, size: 80),
    );
  }

  // reset gambar
  void _resetImage() {
    _selectedImageFile = null;
    _selectedImageBytes = null;
    _fileName = null;
  }
}
