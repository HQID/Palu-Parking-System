# Dokumentasi Implementasi: Perbaikan UI Tiket & Pembuatan Titik Parkir Tanpa Jukir
Tanggal: 7 Juni 2026

## Perubahan yang Dilakukan

### 1. Perbaikan Overflow Tampilan pada Tiket Penertiban (Petugas View)
* **Masalah**: Terdapat eror tampilan berupa overflow sebesar 8.8 pixel pada sisi kanan kartu tiket aktif petugas yang berstatus `Diproses`. Hal ini terjadi karena tata letak teks status `"Anda sedang memproses..."` dan tombol `"SELESAI TINDAK"` dalam sebuah `Row` melebihi lebar layar device/emulator.
* **Solusi**:
  * Mengganti spacer dengan jarak padding tetap (`SizedBox(width: 8)`).
  * Membungkus teks `"Anda sedang memproses..."` dengan widget `Expanded` dan menambahkan properti `overflow: TextOverflow.ellipsis`.
  * Dengan ini, apabila lebar layar terlalu kecil, teks status akan memendek dengan elegan menggunakan elipsis (`...`) alih-alih merusak tampilan layout dengan warning garis kuning-hitam.
  * **File yang diubah**: `lib/views/petugas_view.dart`

### 2. Penghapusan Dropdown Jukir Saat Membuat Titik Parkir Baru (Bapenda/Admin View)
* **Masalah**: Saat Admin Bapenda membuat/menambah titik parkir baru, form mengharuskan pemilihan petugas jukir sejak awal. Hal ini tidak relevan karena saat ini penugasan jukir telah diintegrasikan langsung pada proses verifikasi juru parkir baru oleh Bapenda/Admin.
* **Solusi**:
  * Menyembunyikan dropdown picker `"Petugas Jukir Terpilih"` ketika dialog form berada dalam mode penambahan data baru (`isEdit == false`). Dropdown tersebut hanya akan ditampilkan ketika melakukan pengeditan data yang sudah ada (`isEdit == true`).
  * Saat titik parkir baru disimpan, `jukirId` akan otomatis disimpan kosong (`''`) dan `jukirName` diatur sebagai `"Belum Ada"`.
  * **File yang diubah**: `lib/views/admin_view.dart`
