class ReviewModel {
  final int id;
  final int idUser;
  final int idAkomodasi;
  final double rating;
  final String komentar;
  final String tanggalUlasan;
  final String? namaUser;
  final String? avatarUser;
  final List<String> foto;
  final String? akomodasiNama; // ← tambah
  final String? akomodasiFoto; // ← tambah
  final String? akomodasiSlug;

  ReviewModel({
    required this.id,
    required this.idUser,
    required this.idAkomodasi,
    required this.rating,
    required this.komentar,
    required this.tanggalUlasan,
    this.namaUser,
    this.avatarUser,
    this.foto = const [],
    this.akomodasiNama, // ← tambah
    this.akomodasiFoto, // ← tambah
    this.akomodasiSlug,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    // Ambil foto pertama akomodasi
    String? akmFoto;
    final akmFotoList = json['akomodasi']?['foto'] as List?;
    if (akmFotoList != null && akmFotoList.isNotEmpty) {
      akmFoto = akmFotoList.first['filename']?.toString();
    }

    return ReviewModel(
      id: json['id_ulasan'],
      idUser: json['id_user'],
      idAkomodasi: json['id_akomodasi'],
      rating: double.tryParse(json['rating'].toString()) ?? 0,
      komentar: json['komentar'] ?? '',
      tanggalUlasan: json['tanggal_ulasan'] ?? '',
      namaUser: json['user']?['nama'],
      avatarUser: json['user']?['avatar'],
      foto: json['foto'] != null
          ? (json['foto'] as List)
                .map((f) => f['link_foto'].toString())
                .toList()
          : [],
      akomodasiNama: json['akomodasi']?['nama_akomodasi'], // ← tambah
      akomodasiFoto: akmFoto, // ← tambah
      akomodasiSlug: json['akomodasi']?['slug'],
    );
  }
}
