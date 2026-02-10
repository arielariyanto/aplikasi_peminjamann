class Peminjaman {
  final int id;
  final int userId;
  final int alatId;
  final DateTime tanggalPinjam;
  final DateTime tanggalKembali;
  final String status; // dipinjam, selesai, ditolak
  final String? keterangan;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Data dari JOIN
  final String? namaUser;
  final String? email;
  final String? kelas;
  final String? namaAlat;
  final String? fotoAlat;

  Peminjaman({
    required this.id,
    required this.userId,
    required this.alatId,
    required this.tanggalPinjam,
    required this.tanggalKembali,
    required this.status,
    this.keterangan,
    this.createdAt,
    this.updatedAt,
    this.namaUser,
    this.email,
    this.kelas,
    this.namaAlat,
    this.fotoAlat,
  });

  factory Peminjaman.fromJson(Map<String, dynamic> json) {
    return Peminjaman(
      id: json['id'],
      userId: json['user_id'],
      alatId: json['alat_id'],
      tanggalPinjam: DateTime.parse(json['tanggal_pinjam']),
      tanggalKembali: DateTime.parse(json['tanggal_kembali']),
      status: json['status'],
      keterangan: json['keterangan'],
      createdAt: json['created_at'] != null 
        ? DateTime.parse(json['created_at']) 
        : null,
      updatedAt: json['updated_at'] != null 
        ? DateTime.parse(json['updated_at']) 
        : null,
      namaUser: json['nama_user'],
      email: json['email'],
      kelas: json['kelas'],
      namaAlat: json['nama_alat'],
      fotoAlat: json['foto_alat'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'alat_id': alatId,
      'tanggal_pinjam': tanggalPinjam.toIso8601String().split('T')[0],
      'tanggal_kembali': tanggalKembali.toIso8601String().split('T')[0],
      'status': status,
      'keterangan': keterangan,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  bool get isDipinjam => status == 'dipinjam';
  bool get isSelesai => status == 'selesai';
  bool get isDitolak => status == 'ditolak';
  
  bool get isTerlambat {
    if (status != 'dipinjam') return false;
    return DateTime.now().isAfter(tanggalKembali);
  }
  
  int get hariTersisa {
    if (status != 'dipinjam') return 0;
    return tanggalKembali.difference(DateTime.now()).inDays;
  }
}
