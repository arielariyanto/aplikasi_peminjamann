import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const primaryColor = Color(0xFF7C3AED);

class ProfileScreen extends StatefulWidget {
  final String uid;
  const ProfileScreen({super.key, required this.uid});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  String? roleSelected;
  String? kelasSelected;
  bool isLoading = false;

  Future<void> _saveProfile() async {
    try {
      setState(() => isLoading = true);

      await FirebaseFirestore.instance.collection("users").doc(widget.uid).update({
        "nama": nameCtrl.text.trim(),
        "telepon": phoneCtrl.text.trim(),
        "role": roleSelected,
        "kelas": roleSelected == "siswa" ? kelasSelected : null,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profil berhasil disimpan")),
      );

      Navigator.pop(context); // balik ke SignIn / Dashboard
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 80),
            const Text(
              "Profile Setup",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            const Text(
              "Lengkapi data profil kamu",
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: "Nama Lengkap",
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: "No Telepon",
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: roleSelected,
                    decoration: InputDecoration(
                      labelText: "Pilih Role",
                      prefixIcon: const Icon(Icons.work_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: ["Siswa", "Guru"].map((role) {
                      return DropdownMenuItem(
                        value: role.toLowerCase(),
                        child: Text(role),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => roleSelected = val),
                  ),
                  if (roleSelected == "siswa") ...[
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: kelasSelected,
                      decoration: InputDecoration(
                        labelText: "Pilih Kelas",
                        prefixIcon: const Icon(Icons.school_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: ["X", "XI", "XII"].map((kelas) {
                        return DropdownMenuItem(
                          value: kelas,
                          child: Text(kelas),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => kelasSelected = val),
                    ),
                  ],
                  const SizedBox(height: 20),
                  isLoading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _saveProfile,
                          child: const Text("Simpan"),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}