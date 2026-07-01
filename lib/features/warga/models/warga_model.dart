class WargaModel {
  final String id;
  final String kodeWarga;
  final String nama;
  final String? nomorRumah;
  final String? rt;
  final String? rw;
  final String? alamat;
  final String status;

  const WargaModel({
    required this.id,
    required this.kodeWarga,
    required this.nama,
    this.nomorRumah,
    this.rt,
    this.rw,
    this.alamat,
    required this.status,
  });

  bool get isAktif => status == 'aktif';

  factory WargaModel.fromJson(Map<String, dynamic> json) {
    return WargaModel(
      id: json['id'].toString(),
      kodeWarga: json['kode_warga'].toString(),
      nama: json['nama'].toString(),
      nomorRumah: json['nomor_rumah']?.toString(),
      rt: json['rt']?.toString(),
      rw: json['rw']?.toString(),
      alamat: json['alamat']?.toString(),
      status: json['status'].toString(),
    );
  }
}
