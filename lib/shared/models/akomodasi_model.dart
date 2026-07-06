class FotoModel {
  final String filename;
  FotoModel({required this.filename});
  factory FotoModel.fromJson(Map<String, dynamic> json) {
    return FotoModel(filename: json['filename'] ?? '');
  }
}

class HargaOtaModel {
  final String namaOta;
  final double harga;
  final String url;

  HargaOtaModel({
    required this.namaOta,
    required this.harga,
    required this.url,
  });

  factory HargaOtaModel.fromJson(Map<String, dynamic> json) {
    return HargaOtaModel(
      namaOta: json['nama_ota'] ?? '',
      harga: double.tryParse(json['harga'].toString()) ?? 0,
      url: json['url'] ?? '',
    );
  }
}

class AkomodasiModel {
  final int id;
  final String nama;
  final String slug;
  final String jenis;
  final String? deskripsi;
  final String? alamat;
  final String? linkMaps;
  final List<FotoModel> foto;
  final List<HargaOtaModel> hargaOta;
  final double? avgRating;
  final int? totalReviews;

  AkomodasiModel({
    required this.id,
    required this.nama,
    required this.slug,
    required this.jenis,
    this.deskripsi,
    this.alamat,
    this.linkMaps,
    required this.foto,
    required this.hargaOta,
    this.avgRating,
    this.totalReviews,
  });

  factory AkomodasiModel.fromJson(Map<String, dynamic> json) {
    return AkomodasiModel(
      id: json['id_akomodasi'],
      nama: json['nama_akomodasi'] ?? '',
      slug: json['slug'] ?? '',
      jenis: json['jenis'] ?? '',
      deskripsi: json['deskripsi'],
      alamat: json['alamat'],
      linkMaps: json['link_maps'],
      foto: (json['foto'] as List<dynamic>? ?? [])
          .map((e) => FotoModel.fromJson(e))
          .toList(),
      hargaOta: (json['harga_ota'] as List<dynamic>? ?? [])
          .map((e) => HargaOtaModel.fromJson(e))
          .toList(),
      avgRating: double.tryParse(json['avg_rating']?.toString() ?? ''),
      totalReviews: json['total_reviews'],
    );
  }
}
