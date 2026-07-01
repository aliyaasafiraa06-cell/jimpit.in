class JimpitanSummaryModel {
  final String tanggal;
  final int totalWargaAktif;
  final int totalTercatat;
  final int totalBelumTercatat;
  final double totalNominal;
  final String status;
  final String? closedAt;

  const JimpitanSummaryModel({
    required this.tanggal,
    required this.totalWargaAktif,
    required this.totalTercatat,
    required this.totalBelumTercatat,
    required this.totalNominal,
    required this.status,
    this.closedAt,
  });

  bool get isClosed => status.toLowerCase() == 'closed';

  factory JimpitanSummaryModel.empty() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');

    return JimpitanSummaryModel(
      tanggal: '${now.year}-$month-$day',
      totalWargaAktif: 0,
      totalTercatat: 0,
      totalBelumTercatat: 0,
      totalNominal: 0,
      status: 'open',
    );
  }

  factory JimpitanSummaryModel.fromJson(Map<String, dynamic> json) {
    return JimpitanSummaryModel(
      tanggal: json['tanggal']?.toString() ?? '',
      totalWargaAktif: int.tryParse(
            json['total_warga_aktif'].toString(),
          ) ??
          0,
      totalTercatat: int.tryParse(
            json['total_tercatat'].toString(),
          ) ??
          0,
      totalBelumTercatat: int.tryParse(
            json['total_belum_tercatat'].toString(),
          ) ??
          0,
      totalNominal: double.tryParse(
            json['total_nominal'].toString(),
          ) ??
          0,
      status: json['status']?.toString() ?? 'open',
      closedAt: json['closed_at']?.toString(),
    );
  }
}