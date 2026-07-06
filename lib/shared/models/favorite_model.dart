class FavoriteModel {
  final int idFavorit;
  final int idAkomodasi;
  final String namaAkomodasi;
  final String slug;
  final String? foto;
  final double? avgRating;
  final int? totalReviews;

  FavoriteModel({
    required this.idFavorit,
    required this.idAkomodasi,
    required this.namaAkomodasi,
    required this.slug,
    this.foto,
    this.avgRating,
    this.totalReviews,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    final akm = json['akomodasi'];
    final fotoList = akm['foto'] as List?;
    return FavoriteModel(
      idFavorit: json['id_favorit'],
      idAkomodasi: json['id_akomodasi'],
      namaAkomodasi: akm['nama_akomodasi'] ?? '',
      slug: akm['slug'] ?? '',
      foto: fotoList != null && fotoList.isNotEmpty
          ? fotoList.first['filename']?.toString()
          : null,
      avgRating: double.tryParse(json['avg_rating']?.toString() ?? ''),
      totalReviews: json['total_reviews'] != null
          ? int.tryParse(json['total_reviews'].toString())
          : null,
    );
  }
}
