# Widget Tree — Input Jimpitan Manual Feature

## Feature

Input Jimpitan Manual

## Architecture

Feature-based MVC.

## Purpose

Mencatat jimpitan harian warga melalui input manual kode warga.

## Widget Tree

InputJimpitanView
└── AnimatedBuilder(JimpitanController)
└── Scaffold
├── AppBar
│ └── Text("Input Jimpitan")
│
└── ListView
├── Header
│ ├── Text("Jimpitan Harian")
│ └── Text("Catat jimpitan warga melalui input manual kode warga.")
│
├── AppCard
│ └── Column
│ ├── Text("Input Manual")
│ ├── Text("Masukkan kode warga...")
│ ├── AppTextField(kode_warga)
│ ├── AppTextField(nominal)
│ ├── ErrorMessage
│ └── AppButton("Catat Jimpitan")
│
├── JimpitanStatusCard
│ ├── Text("Jimpitan Berhasil Dicatat")
│ ├── Text(nama_warga)
│ ├── Text(kode_warga)
│ ├── Text(tanggal)
│ └── Text(nominal)
│
└── AppCard
└── Text("Aturan Pencatatan")

## MVC Mapping

### Model

- features/jimpitan/models/jimpitan_result_model.dart

### View

- features/jimpitan/views/input_jimpitan_view.dart

### Controller

- features/jimpitan/controllers/jimpitan_controller.dart

### Service

- features/jimpitan/services/jimpitan_service.dart
- core/services/supabase_service.dart

### Widget

- features/jimpitan/widgets/jimpitan_status_card.dart

### Database Function

- public.record_jimpitan_by_kode()

## Data Flow

InputJimpitanView
→ JimpitanController.recordManual()
→ JimpitanService.recordManual()
→ Supabase RPC record_jimpitan_by_kode()
→ jimpitan_sessions
→ jimpitan_records
→ kas_transactions
→ JimpitanResultModel
→ JimpitanStatusCard

## Validation

- Kode warga wajib diisi.
- Nominal harus lebih dari 0.
- User harus login.
- User harus admin atau pengurus.
- Warga harus aktif.
- Warga tidak boleh dicatat dua kali pada tanggal yang sama.
- Sesi harian tidak boleh dalam status closed.

## Acceptance Criteria

- Pengurus dapat mencatat jimpitan melalui input manual.
- Sistem mencari warga berdasarkan kode warga.
- Sistem menolak warga nonaktif atau tidak terdaftar.
- Sistem mencegah pencatatan ganda pada hari yang sama.
- Sistem menyimpan data ke jimpitan_records.
- Sistem otomatis menambah transaksi pemasukan ke kas_transactions.
- Sistem memperbarui rekap jimpitan_sessions.
- Sistem menampilkan nama warga setelah berhasil dicatat.
