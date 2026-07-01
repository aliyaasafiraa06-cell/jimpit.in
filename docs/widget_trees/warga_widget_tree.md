# Widget Tree — Data Warga Feature

## Feature

Data Warga

## Architecture

Feature-based MVC.

## Purpose

Mengelola data warga agar daftar warga selalu sesuai dengan kondisi terbaru.

## Widget Tree

WargaListView
└── AnimatedBuilder(WargaController)
└── Scaffold
├── AppBar
│ ├── Text("Data Warga")
│ └── IconButton(refresh)
│
├── Body
│ ├── LoadingState
│ │ └── CircularProgressIndicator
│ │
│ ├── ErrorState
│ │ └── Text(errorMessage)
│ │
│ └── SuccessState
│ └── RefreshIndicator
│ └── ListView.builder
│ ├── SearchBar
│ │ └── TextField(search)
│ │
│ └── WargaListTile
│ ├── CircleAvatar
│ ├── Text(nama)
│ ├── Text(kode_warga + nomor_rumah)
│ ├── Text(status)
│ ├── IconButton(QR Code)
│ └── PopupMenuButton
│ ├── Edit
│ └── Nonaktifkan
│
└── FloatingActionButton
└── Icon(Icons.add)

WargaFormView
└── AnimatedBuilder(WargaController)
└── Scaffold
├── AppBar
│ └── Text("Tambah Warga" / "Edit Warga")
│
└── ListView
├── Text(title)
├── Text(description)
├── AppTextField(kode_warga)
├── AppTextField(nama)
├── AppTextField(nomor_rumah)
├── AppTextField(rt)
├── AppTextField(rw)
├── AppTextField(alamat)
├── Dropdown(status)
├── ErrorMessage
└── AppButton(submit)

## MVC Mapping

### Model

- features/warga/models/warga_model.dart

### View

- features/warga/views/warga_list_view.dart
- features/warga/views/warga_form_view.dart

### Controller

- features/warga/controllers/warga_controller.dart

### Service

- features/warga/services/warga_service.dart
- core/services/supabase_service.dart

### Widgets

- features/warga/widgets/warga_list_tile.dart

## Data Flow

WargaListView
→ WargaController.loadWarga()
→ WargaService.getAllWarga()
→ Supabase table warga
→ List<WargaModel>
→ WargaListTile

Tambah/Edit:
WargaFormView
→ WargaController.addWarga() / updateWarga()
→ WargaService
→ Supabase table warga
→ Refresh list

Nonaktifkan:
WargaListTile
→ Confirm Dialog
→ WargaController.nonaktifkanWarga()
→ WargaService.nonaktifkanWarga()
→ update status = "nonaktif"

## Validation

- Kode warga wajib diisi.
- Nama warga wajib diisi.
- Kode warga harus unik.
- Status hanya boleh aktif atau nonaktif.
- Riwayat transaksi warga tidak dihapus.

## Acceptance Criteria

- Pengurus dapat melihat daftar warga.
- Pengurus dapat mencari warga berdasarkan nama, kode warga, atau nomor rumah.
- Pengurus dapat menambah warga.
- Pengurus dapat mengedit warga.
- Pengurus dapat menonaktifkan warga.
- Sistem tidak menghapus riwayat transaksi warga.
- Tombol QR Code tersedia untuk dikembangkan pada step berikutnya.
