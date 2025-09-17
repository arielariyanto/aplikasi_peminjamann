import 'package:flutter/material.dart';
import 'admin_equipment_list_screen.dart'; // ✅ import file baru

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      // HOME
      Scaffold(
        appBar: AppBar(title: const Text("Dashboard Admin")),
        body: const Center(child: Text("Halo Admin 👋")),
      ),

      // DAFTAR USER
      Scaffold(
        appBar: AppBar(title: const Text("Daftar User")),
        body: const Center(child: Text("Data user nanti ambil dari Firebase")),
      ),

      // DAFTAR ALAT (dipisah ke file baru)
      AdminEquipmentListScreen(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "User"),
          BottomNavigationBarItem(icon: Icon(Icons.devices), label: "Alat"),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class AdminDashboardScreen extends StatefulWidget {
//   const AdminDashboardScreen({super.key});

//   @override
//   State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
// }

// class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
//   int _currentIndex = 0;

//   // controller search
//   final TextEditingController _searchEquipCtrl = TextEditingController();
//   final TextEditingController _searchUserCtrl = TextEditingController();

//   // filter user
//   String _selectedRole = "All";

//   // ================= FIRESTORE FUNCTION =================
//   Future<void> _addEquipment() async {
//     String name = "";
//     String code = "";

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("Tambah Alat"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 decoration: const InputDecoration(labelText: "Nama Alat"),
//                 onChanged: (val) => name = val,
//               ),
//               TextField(
//                 decoration: const InputDecoration(labelText: "Kode Alat"),
//                 onChanged: (val) => code = val,
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               child: const Text("Batal"),
//               onPressed: () => Navigator.pop(context),
//             ),
//             ElevatedButton(
//               child: const Text("Simpan"),
//               onPressed: () async {
//                 if (name.isNotEmpty && code.isNotEmpty) {
//                   await FirebaseFirestore.instance
//                       .collection("daftar_alat")
//                       .add({
//                     "name": name,
//                     "code": code,
//                     "isAvailable": true,
//                   });
//                 }
//                 Navigator.pop(context);
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _toggleStatus(String id, bool currentStatus) async {
//     await FirebaseFirestore.instance
//         .collection("daftar_alat")
//         .doc(id)
//         .update({"isAvailable": !currentStatus});
//   }

//   Future<void> _deleteEquipment(String id) async {
//     await FirebaseFirestore.instance.collection("daftar_alat").doc(id).delete();
//   }

//   Future<void> _editEquipment(
//       String id, String currentName, String currentCode) async {
//     String name = currentName;
//     String code = currentCode;

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("Edit Alat"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: TextEditingController(text: name),
//                 decoration: const InputDecoration(labelText: "Nama Alat"),
//                 onChanged: (val) => name = val,
//               ),
//               TextField(
//                 controller: TextEditingController(text: code),
//                 decoration: const InputDecoration(labelText: "Kode Alat"),
//                 onChanged: (val) => code = val,
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               child: const Text("Batal"),
//               onPressed: () => Navigator.pop(context),
//             ),
//             ElevatedButton(
//               child: const Text("Simpan"),
//               onPressed: () async {
//                 await FirebaseFirestore.instance
//                     .collection("daftar_alat")
//                     .doc(id)
//                     .update({"name": name, "code": code});
//                 Navigator.pop(context);
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final pages = [
//       // ================= HOME =================
//       Scaffold(
//         appBar: AppBar(
//           title: const Text("Dashboard Admin"),
//           automaticallyImplyLeading: false,
//         ),
//         body: const Center(
//           child: Text("Halo Admin 👋"),
//         ),
//       ),

//       // ================= DAFTAR USER =================
//       Scaffold(
//         appBar: AppBar(title: const Text("Daftar User")),
//         body: const Center(
//           child: Text("Data user nanti ambil dari Firebase juga"),
//         ),
//       ),

//       // ================= DAFTAR ALAT (Firebase) =================
//       // ================= DAFTAR ALAT (Firebase) =================
//       Scaffold(
//         appBar: AppBar(title: const Text("Kelola Alat")),
//         body: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(8),
//               child: TextField(
//                 controller: _searchEquipCtrl,
//                 decoration: const InputDecoration(
//                   hintText: "Cari alat...",
//                   prefixIcon: Icon(Icons.search),
//                   border: OutlineInputBorder(),
//                 ),
//                 onChanged: (val) => setState(() {}),
//               ),
//             ),
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection("daftar_alat")
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (snapshot.hasError) {
//                     return const Center(child: Text("Error mengambil data"));
//                   }
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   // 👉 Debug: print jumlah dokumen
//                   print("Jumlah dokumen: ${snapshot.data!.docs.length}");
//                   for (var d in snapshot.data!.docs) {
//                     print("Dokumen: ${d.data()}");
//                   }

//                   final docs = snapshot.data!.docs.where((d) {
//                     final data = d.data() as Map<String, dynamic>;
//                     final nama = (data["nama"] ?? "").toString().toLowerCase();
//                     final kode = (data["kode"] ?? "").toString().toLowerCase();
//                     return nama.contains(_searchEquipCtrl.text.toLowerCase()) ||
//                         kode.contains(_searchEquipCtrl.text.toLowerCase());
//                   }).toList();

//                   if (docs.isEmpty) {
//                     return const Center(child: Text("Belum ada data alat"));
//                   }

//                   return ListView.builder(
//                     itemCount: docs.length,
//                     itemBuilder: (context, i) {
//                       final doc = docs[i];
//                       final data = doc.data() as Map<String, dynamic>;

//                       return Card(
//                         margin: const EdgeInsets.all(10),
//                         child: ListTile(
//                           leading: data["imageUrl"] != null
//                               ? Image.network(
//                                   data["imageUrl"],
//                                   width: 50,
//                                   height: 50,
//                                   fit: BoxFit.cover,
//                                 )
//                               : const Icon(Icons.image_not_supported),
//                           title: Text(data["nama"] ?? "Tanpa nama"),
//                           subtitle: Text(
//                             "Kode: ${data["kode"] ?? '-'}\n${data["keterangan"] ?? ''}",
//                           ),
//                           trailing: Text(
//                             data["tersedia"] == true ? "Tersedia" : "Dipinjam",
//                             style: TextStyle(
//                               color: data["tersedia"] == true
//                                   ? Colors.green
//                                   : Colors.red,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             )
//           ],
//         ),
//         floatingActionButton: FloatingActionButton(
//           onPressed: _addEquipment, // nanti kita update biar sesuai field baru
//           child: const Icon(Icons.add),
//         ),
//       ),
//     ];

//     return Scaffold(
//       body: pages[_currentIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           setState(() {
//             _currentIndex = index;
//           });
//         },
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
//           BottomNavigationBarItem(icon: Icon(Icons.people), label: "User"),
//           BottomNavigationBarItem(icon: Icon(Icons.devices), label: "Alat"),
//         ],
//       ),
//     );
//   }
// }
