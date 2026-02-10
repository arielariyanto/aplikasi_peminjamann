class Alat {
  final int id;
  final String namaAlat;
  final int kategoriId;
  final String? namaKategori; // dari JOIN
  final String? deskripsi;
  final int stok;
  final String? kondisi;
  final String? foto;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Alat({
    required this.id,
    required this.namaAlat,
    required this.kategoriId,
    this.namaKategori,
    this.deskripsi,
    required this.stok,
    this.kondisi,
    this.foto,
    this.createdAt,
    this.updatedAt,
  });

  factory Alat.fromJson(Map<String, dynamic> json) {
    return Alat(
      id: json['id'],
      namaAlat: json['nama_alat'],
      kategoriId: json['kategori_id'],
      namaKategori: json['nama_kategori'],
      deskripsi: json['deskripsi'],
      stok: json['stok'],
      kondisi: json['kondisi'],
      foto: json['foto'],
      createdAt: json['created_at'] != null 
        ? DateTime.parse(json['created_at']) 
        : null,
      updatedAt: json['updated_at'] != null 
        ? DateTime.parse(json['updated_at']) 
        : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_alat': namaAlat,
      'kategori_id': kategoriId,
      'deskripsi': deskripsi,
      'stok': stok,
      'kondisi': kondisi,
      'foto': foto,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  bool get isAvailable => stok > 0;
  
  String get kondisiDisplay => kondisi ?? 'Baik';
  
  String get fotoUrl => foto ?? '';
}
