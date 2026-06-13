# Note-Taking App

Aplikasi catatan sederhana berbasis Flutter dengan dukungan gambar.

## Fitur

- **Buat, edit, dan hapus catatan** — setiap catatan memiliki judul dan isi
- **Lampirkan gambar** — hingga 3 gambar per catatan, dengan kompresi otomatis
- **Ekspor catatan** — simpan isi catatan ke file `.txt`
- **Penyimpanan lokal** — data disimpan di direktori dokumen aplikasi, tanpa perlu koneksi internet
- **Material Design 3** — tampilan modern dengan tema warna amber
- **Multi-platform** — Android, iOS, Linux, macOS, Windows, dan Web

## Struktur Proyek

```
lib/
├── main.dart                       # Entry point aplikasi
├── models/
│   └── note.dart                   # Model data Note (id, title, lastModified, content, imageCount)
├── screens/
│   ├── note_list_screen.dart       # Halaman daftar catatan
│   └── note_editor_screen.dart     # Halaman editor catatan (buat/edit)
└── helpers/
    └── file_helper.dart            # Operasi baca/tulis file (singleton)
```

## Dependencies

| Package | Kegunaan |
|---|---|
| [`path_provider`](https://pub.dev/packages/path_provider) | Mengakses direktori dokumen aplikasi |
| [`path`](https://pub.dev/packages/path) | Manipulasi path file |
| [`image_picker`](https://pub.dev/packages/image_picker) | Memilih gambar dari galeri |
| [`flutter_image_compress`](https://pub.dev/packages/flutter_image_compress) | Kompresi gambar sebelum disimpan |

## Menjalankan Aplikasi

Pastikan Flutter sudah ter-install di sistem kamu.

```bash
# Clone repositori
git clone <repo-url>
cd note_taking_app

# Install dependencies
flutter pub get

# Jalankan di device/emulator yang tersedia
flutter run
```

## Cara Penggunaan

1. **Membuat catatan** — tekan tombol `+` di pojok kanan bawah, isi judul dan isi catatan, lalu tekan ikon simpan
2. **Melihat/mengedit catatan** — ketuk catatan di daftar untuk membuka editor
3. **Menghapus catatan** — tekan ikon hapus (merah) di daftar catatan, lalu konfirmasi
4. **Mengekspor catatan** — tekan ikon unduh (hijau) untuk menyimpan catatan ke file `.txt`
5. **Melampirkan gambar** — di halaman editor, tekan "Lampirkan Gambar" dan pilih dari galeri (maks 3 gambar)

## Lisensi

Proyek ini dibuat untuk keperluan pembelajaran.
