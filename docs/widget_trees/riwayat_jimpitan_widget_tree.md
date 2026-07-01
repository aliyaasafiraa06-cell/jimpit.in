# Widget Tree: Riwayat Jimpitan MVC

```text
RiwayatJimpitanView
└── AnimatedBuilder
    └── Scaffold
        ├── AppBar
        │   ├── Text("Riwayat Jimpitan")
        │   └── IconButton(refresh)
        └── RefreshIndicator
            └── ListView
                ├── Header
                │   ├── Text("Riwayat Jimpitan")
                │   └── Text("Lihat seluruh riwayat jimpitan warga.")
                ├── AppCard
                │   └── Filter
                │       ├── DropdownButtonFormField("Bulan")
                │       └── DropdownButtonFormField("Tahun")
                ├── JimpitanHistorySummaryCard
                │   ├── Text("Ringkasan Riwayat")
                │   ├── Total Nominal Jimpitan
                │   ├── Total Catatan
                │   ├── Scan QR
                │   └── Input Manual
                ├── Text("Daftar Riwayat")
                └── List JimpitanHistoryTile
                    ├── Icon QR / Manual
                    ├── Nama Warga
                    ├── Kode Warga
                    ├── Tanggal
                    ├── Badge Metode Input
                    ├── Badge Status Sesi
                    ├── Petugas
                    └── Nominal
```

## Controller State

```text
RiwayatJimpitanController
├── isLoading
├── errorMessage
├── histories
├── selectedBulan
├── selectedTahun
├── totalNominal
├── totalQr
├── totalManual
└── totalCatatan
```

## Alur Pengurus

```text
Pengurus buka Dashboard
↓
Pengurus pilih Riwayat Jimpitan
↓
RiwayatJimpitanView memanggil loadHistory()
↓
RiwayatJimpitanService memanggil RPC get_jimpitan_history()
↓
Database membaca role admin/pengurus
↓
Database mengembalikan seluruh riwayat jimpitan periode terpilih
↓
Controller menghitung ringkasan
↓
Data tampil di summary card dan list riwayat
```

## Alur Warga

```text
Warga buka Dashboard
↓
Warga pilih Riwayat Jimpitan
↓
RiwayatJimpitanView memanggil loadHistory()
↓
RiwayatJimpitanService memanggil RPC get_jimpitan_history()
↓
Database membaca role warga
↓
Database hanya mengambil data berdasarkan profiles.warga_id
↓
Warga hanya melihat riwayat miliknya sendiri
```
