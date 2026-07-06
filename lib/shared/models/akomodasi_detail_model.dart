import 'akomodasi_model.dart';

class HargaOtaDetailModel {
  final int idHarga;
  final String namaOta;
  final String logoOta;
  final double harga;
  final String linkBooking;

  HargaOtaDetailModel({
    required this.idHarga,
    required this.namaOta,
    required this.logoOta,
    required this.harga,
    required this.linkBooking,
  });

  factory HargaOtaDetailModel.fromJson(Map<String, dynamic> json) {
    return HargaOtaDetailModel(
      idHarga: json['id_harga'],
      namaOta: json['nama_ota'] ?? '',
      logoOta: json['logo_ota'] ?? '',
      harga: double.tryParse(json['harga'].toString()) ?? 0,
      linkBooking: json['link_booking'] ?? '',
    );
  }
}

class FasilitasModel {
  final int idFasilitas;
  final String nama;
  final String kategori;
  final String icon;

  FasilitasModel({
    required this.idFasilitas,
    required this.nama,
    required this.kategori,
    required this.icon,
  });

  factory FasilitasModel.fromJson(Map<String, dynamic> json) {
    return FasilitasModel(
      idFasilitas: json['id_fasilitas'],
      nama: json['nama_fasilitas'] ?? '',
      kategori: json['kategori'] ?? '',
      icon: json['icon'] ?? '',
    );
  }
}

class UlasanUserModel {
  final int idUser;
  final String nama;
  final String? avatar;

  UlasanUserModel({required this.idUser, required this.nama, this.avatar});

  factory UlasanUserModel.fromJson(Map<String, dynamic> json) {
    return UlasanUserModel(
      idUser: json['id_user'],
      nama: json['nama'] ?? '',
      avatar: json['avatar'],
    );
  }
}

class UlasanFotoModel {
  final int idFotoUlasan;
  final String linkFoto;

  UlasanFotoModel({required this.idFotoUlasan, required this.linkFoto});

  factory UlasanFotoModel.fromJson(Map<String, dynamic> json) {
    return UlasanFotoModel(
      idFotoUlasan: json['id_foto_ulasan'],
      linkFoto: json['link_foto'] ?? '',
    );
  }
}

class UlasanModel {
  final int idUlasan;
  final String komentar;
  final int rating;
  final String tanggalUlasan;
  final UlasanUserModel user;
  final List<UlasanFotoModel> foto;

  UlasanModel({
    required this.idUlasan,
    required this.komentar,
    required this.rating,
    required this.tanggalUlasan,
    required this.user,
    required this.foto,
  });

  factory UlasanModel.fromJson(Map<String, dynamic> json) {
    return UlasanModel(
      idUlasan: json['id_ulasan'],
      komentar: json['komentar'] ?? '',
      rating: json['rating'] ?? 0,
      tanggalUlasan: json['tanggal_ulasan'] ?? '',
      user: UlasanUserModel.fromJson(json['user']),
      foto: (json['foto'] as List? ?? [])
          .map((e) => UlasanFotoModel.fromJson(e))
          .toList(),
    );
  }
}

class AkomodasiDetailModel {
  final int idAkomodasi;
  final String nama;
  final String jenis;
  final String deskripsi;
  final String alamat;
  final String linkMaps;
  final String slug;
  final List<FotoModel> foto;
  final List<UlasanModel> ulasan;
  final List<FasilitasModel> fasilitas;
  final List<HargaOtaDetailModel> hargaOta;
  final double avgRating;
  final int totalReviews;
  final Map<String, dynamic> ratingStats;
  final List<AkomodasiModel> youMayLike;

  AkomodasiDetailModel({
    required this.idAkomodasi,
    required this.nama,
    required this.jenis,
    required this.deskripsi,
    required this.alamat,
    required this.linkMaps,
    required this.slug,
    required this.foto,
    required this.ulasan,
    required this.fasilitas,
    required this.hargaOta,
    required this.avgRating,
    required this.totalReviews,
    required this.ratingStats,
    required this.youMayLike,
  });

  factory AkomodasiDetailModel.fromJson(Map<String, dynamic> json) {
    final akm = json['akomodasi'];
    return AkomodasiDetailModel(
      idAkomodasi: akm['id_akomodasi'],
      nama: akm['nama_akomodasi'] ?? '',
      jenis: akm['jenis'] ?? '',
      deskripsi: akm['deskripsi'] ?? '',
      alamat: akm['alamat'] ?? '',
      linkMaps: akm['link_maps'] ?? '',
      slug: akm['slug'] ?? '',
      foto: (akm['foto'] as List? ?? [])
          .map((e) => FotoModel.fromJson(e))
          .toList(),
      ulasan: (akm['ulasan'] as List? ?? [])
          .map((e) => UlasanModel.fromJson(e))
          .toList(),
      fasilitas: (akm['fasilitas'] as List? ?? [])
          .map((e) => FasilitasModel.fromJson(e))
          .toList(),
      hargaOta: (akm['harga_ota'] as List? ?? [])
          .map((e) => HargaOtaDetailModel.fromJson(e))
          .toList(),
      avgRating: double.tryParse(json['avg_rating'].toString()) ?? 0,
      totalReviews: json['total_reviews'] ?? 0,
      ratingStats: json['rating_stats'] ?? {},
      youMayLike: (json['you_may_like'] as List? ?? [])
          .map((e) => AkomodasiModel.fromJson(e))
          .toList(),
    );
  }
}
