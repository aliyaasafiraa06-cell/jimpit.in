class KasSummaryModel {
  final double totalPemasukan;
  final double totalPengeluaran;
  final double saldo;

  const KasSummaryModel({
    required this.totalPemasukan,
    required this.totalPengeluaran,
    required this.saldo,
  });

  factory KasSummaryModel.empty() {
    return const KasSummaryModel(
      totalPemasukan: 0,
      totalPengeluaran: 0,
      saldo: 0,
    );
  }

  factory KasSummaryModel.fromTotals({
    required double pemasukan,
    required double pengeluaran,
  }) {
    return KasSummaryModel(
      totalPemasukan: pemasukan,
      totalPengeluaran: pengeluaran,
      saldo: pemasukan - pengeluaran,
    );
  }
}
