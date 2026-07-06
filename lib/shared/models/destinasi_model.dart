class DestinasiModel {
  final int id;
  final String desa;
  final String slug;
  final String? heroImage;
  final String? deskripsi;
  final double? lat;
  final double? lon;

  DestinasiModel({
    required this.id,
    required this.desa,
    required this.slug,
    this.heroImage,
    this.deskripsi,
    this.lat,
    this.lon,
  });

  factory DestinasiModel.fromJson(Map<String, dynamic> json) {
    return DestinasiModel(
      id: json['id_destinasi'],
      desa: json['desa'] ?? '',
      slug: json['slug'] ?? '',
      heroImage: json['hero_image'],
      deskripsi: json['deskripsi'],
      lat: json['lat'] != null ? double.tryParse(json['lat'].toString()) : null,
      lon: json['lon'] != null ? double.tryParse(json['lon'].toString()) : null,
    );
  }
}
