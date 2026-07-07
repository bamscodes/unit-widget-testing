# Unit Widget Testing

Ini adalah proyek contoh untuk mempelajari **Unit Testing** dan **Widget Testing** pada aplikasi Flutter, sesuai dengan materi Pertemuan 13. Proyek ini mendemonstrasikan penerapan *Separation of Concerns* dengan memisahkan logika utama (Controller) dari tampilan (View) agar mempermudah proses pengujian.

## Persyaratan (Prerequisites)

Pastikan Anda telah menginstal [Flutter SDK](https://docs.flutter.dev/get-started/install) di perangkat Anda. Anda dapat memeriksanya dengan menjalankan perintah:

```bash
flutter doctor
```

## Cara Menjalankan Aplikasi

1. Buka terminal atau command prompt.
2. Arahkan ke dalam direktori proyek ini:
   ```bash
   cd unit-widget-testing
   ```
3. Unduh semua *dependencies* (paket) yang dibutuhkan:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi di emulator atau perangkat fisik yang sedang terhubung:
   ```bash
   flutter run
   ```

## Cara Menjalankan Pengujian (Testing)

Proyek ini sudah dilengkapi dengan serangkaian skenario *Unit Test* dan *Widget Test*. Untuk mengeksekusi semua pengujian tersebut, jalankan perintah berikut di dalam terminal:

```bash
flutter test
```

Apabila kode dan logika sudah benar, maka terminal akan menampilkan status **All tests passed!** yang menandakan bahwa aplikasi telah lulus seluruh pengujian.
