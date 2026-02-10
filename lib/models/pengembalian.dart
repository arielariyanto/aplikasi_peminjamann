class Pengembalian {
  final int id;
  final int peminjamanId;
  final DateTime tanggalDikembalikan;
  final String? kondisiSaatDikembalikan;
  final double denda;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Data dari JOIN
  final DateTime? tanggalPinjam;
  final DateTime? tanggalKembali;
  final String? keteranganPinjam;
  final String? namaUser;
  final String? email;
  final String? kelas;
  final String? namaAlat;
  final String? fotoAlat;

  Pengembalian({
    required this.id,
    required this.peminjamanId,
    required this.tanggalDikembalikan,
    this.kondisiSaatDikembalikan,
    required this.denda,
    this.createdAt,
    this.updatedAt,
    this.tanggalPinjam,
    this.tanggalKembali,
    this.keteranganPinjam,
    this.namaUser,
    this.email,
    this.kelas,
    this.namaAlat,
    this.fotoAlat,
  });

  factory Pengembalian.fromJson(Map<String, dynamic> json) {
    return Pengembalian(
      id: json['id'],
      peminjamanId: json['peminjaman_id'],
      tanggalDikembalikan: DateTime.parse(json['tanggal_dikembalikan']),
      kondisiSaatDikembalikan: json['kondisi_saat_dikembalikan'],
      denda: (json['denda'] ?? 0).toDouble(),
      createdAt: json['created_at'] != null 
        ? DateTime.parse(json['created_at']) 
        : null,
      updatedAt: json['updated_at'] != null 
        ? DateTime.parse(json['updated_at']) 
        : null,
      tanggalPinjam: json['tanggal_pinjam'] != null 
        ? DateTime.parse(json['tanggal_pinjam']) 
        : null,
      tanggalKembali: json['tanggal_kembali'] != null 
        ? DateTime.parse(json['tanggal_kembali']) 
        : null,
      keteranganPinjam: json['keterangan_pinjam'],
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
      'peminjaman_id': peminjamanId,
      'tanggal_dikembalikan': tanggalDikembalikan.toIso8601String().split('T')[0],
      'kondisi_saat_dikembalikan': kondisiSaatDikembalikan,
      'denda': denda,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  bool get hasDenda => denda > 0;
  
  String get kondisiDisplay => kondisiSaatDikembalikan ?? 'Baik';
  
  int? get hariTerlambat {
    if (tanggalKembali == null) return null;
    final diff = tanggalDikembalikan.difference(tanggalKembali).inDays;
    return diff > 0 ? diff : 0;
  }
}
