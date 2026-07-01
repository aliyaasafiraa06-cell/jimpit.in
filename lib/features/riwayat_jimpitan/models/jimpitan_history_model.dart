class JimpitanHistoryModel {
  final String id;
  final DateTime tanggal;
  final double nominal;
  final String metodeInput;
  final DateTime? createdAt;
  final String? kodeWarga;
  final String? namaWarga;
  final String? nomorRumah;
  final String? rt;
  final String? rw;
  final String? petugasNama;
  final String? petugasUsername;
  final String? statusSesi;

  const JimpitanHistoryModel({
    required this.id,
    required this.tanggal,
    required this.nominal,
    required this.metodeInput,
    this.createdAt,
    this.kodeWarga,
    this.namaWarga,
    this.nomorRumah,
    this.rt,
    this.rw,
    this.petugasNama,
    this.petugasUsername,
    this.statusSesi,
  });

  bool get isQr => metodeInput.toLowerCase() == 'qr';

  bool get isManual => metodeInput.toLowerCase() == 'manual';

  bool get isClosed => statusSesi?.toLowerCase() == 'closed';

  factory JimpitanHistoryModel.fromJson(Map<String, dynamic> json) {
    return JimpitanHistoryModel(
      id: json['id'].toString(),
      tanggal: DateTime.parse(json['tanggal'].toString()),
      nominal: double.tryParse(json['nominal'].toString()) ?? 0,
      metodeInput: json['metode_input']?.toString() ?? 'manual',
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
      kodeWarga: json['kode_warga']?.toString(),
      namaWarga: json['nama_warga']?.toString(),
      nomorRumah: json['nomor_rumah']?.toString(),
      rt: json['rt']?.toString(),
      rw: json['rw']?.toString(),
      petugasNama: json['petugas_nama']?.toString(),
      petugasUsername: json['petugas_username']?.toString(),
      statusSesi: json['status_sesi']?.toString(),
    );
  }
}
