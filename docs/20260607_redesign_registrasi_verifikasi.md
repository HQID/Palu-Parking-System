# Dokumentasi Redesain, Registrasi, dan Verifikasi Juru Parkir (Jukir)

Dokumen ini menjelaskan seluruh perubahan, implementasi fitur baru, dan kredensial akses simulasi dalam aplikasi **Palu Smart Parking** hasil pengerjaan refaktorisasi tanggal 7 Juni 2026.

---

## 1. Kredensial Akses Akun Simulasi

Untuk mempermudah pengujian, berikut adalah kredensial yang dapat digunakan untuk masuk ke masing-masing role:

| Role / Instansi | Email / Identitas (NIK) | Password | Perilaku & Fitur Khusus |
| :--- | :--- | :--- | :--- |
| **Admin Bapenda** | `admin@palu.go.id` | `admin123` | Manajemen Titik Parkir & Verifikasi Pendaftaran Jukir Baru + Penugasan Wilayah. |
| **Petugas Dishub** | `dishub@palu.go.id` | `dishub123` | Pemrosesan Tiket Penertiban Parkir Liar (Menunggu $\rightarrow$ Diproses $\rightarrow$ Selesai dengan Bukti Foto). |
| **Warga Terdaftar** | `warga@palusmartcity.go.id` | `password` | Pelaporan Parkir Liar & Peta GIS Interaktif. |
| **Jukir Terverifikasi** | `7271012345670001` (NIK) | `password` | Akses penuh Badge Digital, Simulasi E-Parking QRIS, dan Riwayat Pendapatan Harian. |

---

## 2. Rangkuman Perubahan Utama

### A. Perombakan UI (Light Theme & Premium Design Aesthetics)
- Mengubah tema gelap bawaan menjadi **Modern Light Theme** yang bersih dan premium.
- Menggunakan warna **Deep Purple** (`#5A4FCF`) sebagai warna primer dan aksen utama aplikasi.
- Seluruh elemen dashboard, daftar, dan popup diganti menggunakan kartu putih (`Colors.white`) dengan sudut melengkung (`BorderRadius.circular(16)`), border tipis abu-abu lembut (`Colors.grey.shade100`), serta bayangan mikro (`boxShadow`).
- Peta legenda (`PaluMapWidget`) disesuaikan agar menyatu dengan latar belakang terang.

### B. Perbaikan Pixel Overflow (Bug Layout)
- **Halaman Warga**:
  - Koordinat GPS dibungkus dengan `Expanded` untuk mencegah overflow horizontal pada layar dengan resolusi kecil.
  - Tombol aksi penanda peta ("Buka Peta") diposisikan ke dalam `suffixIcon` dari textfield pencarian lokasi untuk efisiensi ruang layout.
  - Seluruh layout formulir dibungkus di dalam `SingleChildScrollView`.

### C. Alur Registrasi & Verifikasi Jukir Baru
- **Registrasi Akun Baru**:
  - Halaman login kini memiliki opsi tabbed form untuk **Register** Warga (menggunakan Email & Password) dan Jukir (menggunakan NIK & Password).
  - Jukir baru yang terdaftar akan tersimpan dengan status `isVerified = false` (Belum Terverifikasi).
- **Pembatasan Jukir Belum Terverifikasi**:
  - Jukir yang belum diverifikasi tetap dapat melakukan login.
  - Namun, mereka akan melihat **Banner Peringatan Orange** di dashboard bahwa akun belum aktif.
  - Informasi QRIS Pembayaran E-Parking, Detail Wilayah Tugas, dan Riwayat Transaksi dikunci (locked) dengan overlay penanda belum terverifikasi.
- **Persetujuan (Verifikasi) Bapenda**:
  - Di halaman Admin Bapenda, menu **Kelola Juru Parkir** menyaring dan menampilkan jukir terdaftar.
  - Jukir yang belum aktif ditandai dengan badge orange **[BELUM VERIFIKASI]** dan tombol aksi **Verifikasi**.
  - Klik tombol **Verifikasi** akan memunculkan dialog pop-up yang mewajibkan Admin memilih **Area Lokasi Penugasan** (dari data `ParkingSpot`).
  - Setelah dikonfirmasi, sistem memanggil fungsi `appState.verifyJukir()` untuk memperbarui status jukir menjadi aktif (`isVerified = true`), menetapkan kode QRIS penugasan secara otomatis, serta mengaitkan data jukir tersebut ke titik lokasi parkir terkait.
