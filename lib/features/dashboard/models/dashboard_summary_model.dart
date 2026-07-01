class DashboardSummaryModel {
  final double totalKas;
  final double totalPemasukan;
  final double totalPengeluaran;
  final double totalJimpitan;
  final double totalJimpitanBulanIni;
  final double totalJimpitanHariIni;

  const DashboardSummaryModel({
    required this.totalKas,
    required this.totalPemasukan,
    required this.totalPengeluaran,
    required this.totalJimpitan,
    required this.totalJimpitanBulanIni,
    required this.totalJimpitanHariIni,
  });

  factory DashboardSummaryModel.empty() {
    return const DashboardSummaryModel(
      totalKas: 0,
      totalPemasukan: 0,
      totalPengeluaran: 0,
      totalJimpitan: 0,
      totalJimpitanBulanIni: 0,
      totalJimpitanHariIni: 0,
    );
  }

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final pemasukan = double.tryParse(json['total_pemasukan'].toString()) ?? 0;

    final pengeluaran =
        double.tryParse(json['total_pengeluaran'].toString()) ?? 0;

    final jimpitan = double.tryParse(json['total_jimpitan'].toString()) ?? 0;

    final jimpitanBulanIni =
        double.tryParse(json['total_jimpitan_bulan_ini'].toString()) ?? 0;

    final jimpitanHariIni =
        double.tryParse(json['total_jimpitan_hari_ini'].toString()) ?? 0;

    return DashboardSummaryModel(
      totalKas: pemasukan - pengeluaran,
      totalPemasukan: pemasukan,
      totalPengeluaran: pengeluaran,
      totalJimpitan: jimpitan,
      totalJimpitanBulanIni: jimpitanBulanIni,
      totalJimpitanHariIni: jimpitanHariIni,
    );
  }
}
