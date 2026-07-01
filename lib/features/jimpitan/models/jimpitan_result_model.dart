class JimpitanResultModel {
  final bool success;
  final String message;
  final String recordId;
  final String tanggal;
  final String kodeWarga;
  final String namaWarga;
  final double nominal;

  const JimpitanResultModel({
    required this.success,
    required this.message,
    required this.recordId,
    required this.tanggal,
    required this.kodeWarga,
    required this.namaWarga,
    required this.nominal,
  });

  factory JimpitanResultModel.fromJson(Map<String, dynamic> json) {
    return JimpitanResultModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '-',
      recordId: json['record_id']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      kodeWarga: json['kode_warga']?.toString() ?? '',
      namaWarga: json['nama_warga']?.toString() ?? '',
      nominal: double.tryParse(json['nominal'].toString()) ?? 0,
    );
  }
}
