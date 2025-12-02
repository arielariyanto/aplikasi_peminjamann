import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

const primaryColor = Color(0xFF7C3AED);

class ProfileScreen extends StatefulWidget {
  // final String uid;
  final dynamic uid;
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

  Future<void> _signUpStep2() async {
  if (nameCtrl.text.isEmpty ||
      phoneCtrl.text.isEmpty ||
      roleSelected == null ||
      (roleSelected == "siswa" && kelasSelected == null)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Semua data harus diisi!")),
    );
    return;
  }

  setState(() => isLoading = true);

  final url = Uri.parse("http://localhost:3000/auth/signUpStep2");

  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "userId": widget.uid,       // dikirim dari Step1
      "nama": nameCtrl.text,
      "kelas": kelasSelected,
      "role": roleSelected,
      "no_telepon": phoneCtrl.text,
    }),
  );

  final data = jsonDecode(response.body);
  setState(() => isLoading = false);

  if (data["status"] == true) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Akun selesai dibuat!")));
    Navigator.pushNamed(context, "/signIn");
  } else {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(data["message"])));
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
                          onPressed: _signUpStep2,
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