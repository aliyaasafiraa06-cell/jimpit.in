# Widget Tree: Realtime Dashboard

```text
DashboardView
└── AnimatedBuilder
    └── Scaffold
        ├── AppBar
        │   ├── Text("Jimpitan.id")
        │   ├── IconButton(refresh)
        │   └── PopupMenuButton(account/logout)
        └── RefreshIndicator
            └── ListView
                ├── Header
                │   ├── Text("Dashboard Admin/Pengurus/Warga")
                │   ├── Text("Masuk sebagai role")
                │   └── Text("Ringkasan kas dan layanan utama")
                ├── Realtime Status
                │   ├── Icon sync / loading
                │   └── Text("Realtime aktif / Data diperbarui otomatis")
                ├── SummaryCard("Total Kas")
                ├── SummaryCard("Total Pemasukan")
                ├── SummaryCard("Total Pengeluaran")
                ├── SummaryCard("Total Jimpitan")
                └── Menu Layanan
                    ├── Buku Kas
                    ├── Jimpitan
                    ├── Riwayat Jimpitan
                    └── Data Warga
```

## Controller State

```text
DashboardController
├── isLoading
├── isRealtimeActive
├── isRefreshingFromRealtime
├── errorMessage
├── realtimeMessage
├── summary
├── debounceTimer
└── DashboardRealtimeService
```

## Realtime Flow

```text
DashboardView dibuka
↓
DashboardController.loadDashboard()
↓
DashboardController.startRealtime()
↓
DashboardRealtimeService subscribe ke:
- kas_transactions
- jimpitan_records
- jimpitan_sessions
↓
Jika ada insert/update/delete pada salah satu tabel
↓
Callback onDataChanged berjalan
↓
Controller menunggu debounce 600 ms
↓
Controller mengambil ulang dashboard summary
↓
SummaryCard otomatis berubah melalui notifyListeners()
```

## Tabel yang Dipantau

```text
kas_transactions
├── Insert manual pemasukan
├── Insert manual pengeluaran
├── Insert otomatis dari jimpitan
└── Mengubah total kas, pemasukan, pengeluaran, total jimpitan

jimpitan_records
├── Insert dari input manual
├── Insert dari scan QR
└── Mengubah total jimpitan

jimpitan_sessions
├── Update status open ke closed
└── Menandai perubahan sesi harian
```
