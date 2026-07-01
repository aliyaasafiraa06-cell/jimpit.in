# Widget Tree: Buku Kas MVC

```text
BukuKasView
└── AnimatedBuilder
    └── Scaffold
        ├── AppBar
        │   ├── Text("Buku Kas")
        │   └── IconButton(refresh)
        ├── FloatingActionButton.extended("Transaksi")
        └── RefreshIndicator
            └── ListView
                ├── Header
                │   ├── Text("Buku Kas")
                │   └── Text("Pantau pemasukan dan pengeluaran kas lingkungan.")
                ├── AppCard
                │   └── Filter
                │       ├── DropdownButtonFormField("Bulan")
                │       └── DropdownButtonFormField("Tahun")
                ├── KasMonthSummaryCard
                │   ├── Text("Ringkasan Bulan Ini")
                │   ├── Saldo Bulanan
                │   ├── Total Pemasukan
                │   └── Total Pengeluaran
                ├── Text("Daftar Transaksi")
                └── List KasTransactionTile
                    ├── Icon pemasukan / pengeluaran
                    ├── Kategori
                    ├── Tanggal
                    ├── Deskripsi
                    ├── Badge sumber
                    └── Nominal
```

## Widget Tree: Form Tambah Transaksi

```text
TransaksiFormView
└── AnimatedBuilder
    └── Scaffold
        ├── AppBar
        │   └── Text("Tambah Transaksi")
        └── ListView
            └── AppCard
                ├── Text("Form Transaksi Kas")
                ├── Text("Catat pemasukan atau pengeluaran kas RT/RW.")
                ├── DropdownButtonFormField("Jenis Transaksi")
                ├── Date Picker("Tanggal Transaksi")
                ├── AppTextField("Kategori")
                ├── TextField("Nominal")
                ├── AppTextField("Keterangan")
                ├── Error Text
                └── AppButton("Simpan Transaksi")
```

## Controller State

```text
KasController
├── isLoading
├── isSubmitting
├── errorMessage
├── formErrorMessage
├── transactions
├── summary
├── selectedBulan
└── selectedTahun
```

## Alur Buku Kas

```text
Pengurus buka Dashboard
↓
Pengurus pilih menu Buku Kas
↓
BukuKasView memanggil loadTransactions()
↓
KasService mengambil data dari kas_transactions
↓
Controller menghitung total pemasukan, pengeluaran, dan saldo
↓
Data tampil di KasMonthSummaryCard dan KasTransactionTile
↓
Pengurus tekan tombol Transaksi
↓
TransaksiFormView tampil
↓
Pengurus isi tipe, tanggal, kategori, nominal, dan keterangan
↓
Controller validasi input
↓
KasService insert transaksi ke kas_transactions
↓
BukuKasView refresh otomatis
```
