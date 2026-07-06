import 'akomodasi_model.dart';
import 'destinasi_model.dart';

class DestinasiDetailModel {
  final DestinasiModel destinasi;
  final List<AkomodasiModel> akomodasi;
  final List<DestinasiModel> otherDestinations;

  DestinasiDetailModel({
    required this.destinasi,
    required this.akomodasi,
    required this.otherDestinations,
  });

  factory DestinasiDetailModel.fromJson(Map<String, dynamic> json) {
    return DestinasiDetailModel(
      destinasi: DestinasiModel.fromJson(json['destinasi']),
      akomodasi: (json['akomodasi'] as List)
          .map((e) => AkomodasiModel.fromJson(e))
          .toList(),
      otherDestinations: (json['other_destinations'] as List)
          .map((e) => DestinasiModel.fromJson(e))
          .toList(),
    );
  }
}
