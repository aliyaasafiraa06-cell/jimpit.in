# Widget Tree: Akhiri Jimpitan Hari Ini

```text
InputJimpitanView
└── AnimatedBuilder
    └── Scaffold
        ├── AppBar
        │   └── Text("Input Jimpitan")
        └── ListView
            ├── Text("Jimpitan Harian")
            ├── Text("Catat, pantau, dan tutup sesi jimpitan harian.")
            ├── JimpitanDailySummaryCard
            │   ├── Header
            │   │   ├── Text("Ringkasan Hari Ini")
            │   │   ├── Text("Tanggal")
            │   │   └── StatusBadge OPEN/CLOSED
            │   ├── Summary Grid
            │   │   ├── Warga Aktif
            │   │   ├── Sudah Tercatat
            │   │   ├── Belum Tercatat
            │   │   └── Total Nominal
            │   └── Footer
            │       ├── ElevatedButton("Akhiri Jimpitan Hari Ini")
            │       └── OutlinedButton("Muat Ulang Ringkasan")
            ├── AppCard
            │   └── Input Manual Form
            │       ├── AppTextField("Kode Warga")
            │       ├── AppTextField("Nominal")
            │       └── AppButton("Catat Jimpitan")
            ├── OutlinedButton("Scan QR Code Warga")
            ├── JimpitanStatusCard
            └── AppCard
                └── Text("Aturan Pencatatan")