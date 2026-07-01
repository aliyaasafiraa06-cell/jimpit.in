class KasTransactionModel {
  final String id;
  final DateTime tanggal;
  final String tipe;
  final String kategori;
  final String? deskripsi;
  final double nominal;
  final String? sumber;
  final String? referenceId;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const KasTransactionModel({
    required this.id,
    required this.tanggal,
    required this.tipe,
    required this.kategori,
    this.deskripsi,
    required this.nominal,
    this.sumber,
    this.referenceId,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPemasukan => tipe.toLowerCase() == 'pemasukan';

  bool get isPengeluaran => tipe.toLowerCase() == 'pengeluaran';

  bool get isJimpitan => sumber?.toLowerCase() == 'jimpitan';

  factory KasTransactionModel.fromJson(Map<String, dynamic> json) {
    return KasTransactionModel(
      id: json['id'].toString(),
      tanggal: DateTime.parse(json['tanggal'].toString()),
      tipe: json['tipe']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      nominal: double.tryParse(json['nominal'].toString()) ?? 0,
      sumber: json['sumber']?.toString(),
      referenceId: json['reference_id']?.toString(),
      createdBy: json['created_by']?.toString(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'].toString()),
    );
  }
}
