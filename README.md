# 📘 LogBook App (Flutter Modul 3)

Aplikasi pencatat aktivitas harian (Daily Logger) berbasis Flutter yang menerapkan konsep **Clean Architecture**, **Reactive Programming**, dan **Local Persistence**.

**Nama:** Qlio  
**NIM:** [MASUKKAN NIM KAMU]  
**Kelas:** D3-2C  

---

## ✨ Fitur Utama (Features)

1.  **CRUD Operations:**
    * **Create:** Menambah catatan baru via Dialog.
    * **Read:** Menampilkan daftar catatan dengan `ListView.builder`.
    * **Update:** Mengedit judul & deskripsi catatan.
    * **Delete:** Menghapus catatan dengan konfirmasi dialog.

2.  **Reactive UI (Task 3):**
    * Menggunakan `ValueListenableBuilder` untuk update UI secara instan dan otomatis tanpa `setState()` manual yang berlebihan.

3.  **Local Persistence (Task 4 - HOTS):**
    * Data tersimpan permanen di memori perangkat menggunakan `SharedPreferences`.
    * Data tidak hilang meskipun aplikasi di-restart atau ditutup (pada Android/iOS).

4.  **UX Enhancements:**
    * Konfirmasi dialog saat Hapus & Logout.
    * SnackBar feedback saat data berhasil disimpan/dihapus.
    * Tampilan "Empty State" saat tidak ada catatan.

---

## 📂 Struktur Folder (Modular)

Proyek ini menggunakan struktur folder berbasis fitur (*Feature-first*):

```text
lib/
├── features/
│   └── logbook/
│       ├── models/
│       │   └── log_model.dart       # Data Model (Task 1)
│       ├── widgets/
│       │   └── log_item_widget.dart # Widget Item Terpisah (Clean Code)
│       ├── log_controller.dart      # Logic & State Management
│       └── log_view.dart            # UI Utama & Dialog Logic
├── main.dart
└── pubspec.yaml