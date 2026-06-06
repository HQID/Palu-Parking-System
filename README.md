# Palu Smart Parking System 🚗💨

Sistem Manajemen Parkir Cerdas Kota Palu berbasis Mobile (Flutter) dan IoT (ESP32 & Ultrasonic) untuk mempermudah warga mencari slot parkir, membantu juru parkir (Jukir) mengelola lahan tugasnya, serta memudahkan Bapenda & Dishub dalam verifikasi dan pengawasan secara real-time.

---

## 🌟 Fitur Utama
1. **Peta Interaktif Kota Palu**: Warga dapat memantau ketersediaan slot parkir secara real-time dengan kode warna ketersediaan.
2. **Sistem Autentikasi & Registrasi Realistis**: Pendataan terpisah untuk akun Warga dan Jukir, lengkap dengan formulir unggah berkas (KTP/STNK/Foto Diri).
3. **Verifikasi Jukir oleh Bapenda**: Jukir yang baru mendaftar wajib diverifikasi oleh Bapenda sebelum mendapatkan QRIS/wilayah tugas.
4. **Integrasi IoT Real-Time (ESP32)**: Server HTTP internal bawaan Flutter untuk menerima trigger sensor pintu masuk & keluar langsung dari miniatur mikrokontroler.
5. **Dashboard Command Center Bapenda**: Statistik pendapatan harian, peta visual, persetujuan Jukir baru, dan panel kontrol live server IoT.
6. **Laporan Parkir Liar (Dishub)**: Laporan pelanggaran parkir liar dari warga langsung masuk ke panel petugas Dishub untuk ditertibkan.

---

## 🔑 Akun & Kredensial Pengujian (Demo)
Anda dapat menggunakan akun uji coba di bawah ini untuk mengakses berbagai dashboard:

* **Admin Bapenda**: 
  * Email: `admin@palu.go.id`
  * Password: `admin123`
* **Petugas Dishub**: 
  * Email: `dishub@palu.go.id`
  * Password: `dishub123`
* **Juru Parkir Terverifikasi**: 
  * NIK/Email: `7271012345670001`
  * Password: `password`
* **Warga Terdaftar**: 
  * Email: `warga@palusmartcity.go.id`
  * Password: `password`

---

## 🔌 Integrasi IoT & Firmware Arduino

Aplikasi Flutter menjalankan server lokal pada port `8080` untuk mendengarkan perubahan slot dari sensor.

### Detail API Endpoint:
* **Kendaraan Masuk (Entry)**: `http://<IP_PONSEL>:8080/entry?spotId=<id_spot>`
* **Kendaraan Keluar (Exit)**: `http://<IP_PONSEL>:8080/exit?spotId=<id_spot>`

### Berkas Firmware ESP32 (Folder `arduino`):
1. **[Gerbang Terpisah (2 Sensor)](file:///d:/Mobile%20Apps/park_sys/arduino/park_sys_esp32_2_sensors/park_sys_esp32_2_sensors.ino)**: Skenario gerbang masuk dan keluar terpisah menggunakan 2 sensor ultrasonik.
2. **[Lajur Bersama (1 Sensor)](file:///d:/Mobile%20Apps/park_sys/arduino/park_sys_esp32_1_sensor/park_sys_esp32_1_sensor.ino)**: Skenario 1 sensor ultrasonik miring 45 derajat menggunakan State Machine Dual-Zona untuk mendeteksi arah kendaraan (Masuk/Keluar).
3. **Fitur LED**: LED biru bawaan (GPIO 2) akan berkedip lambat saat mencari koneksi Wi-Fi dan menyala konstan setelah terhubung ke hotspot ponsel/Wi-Fi router.

---

## 🚀 Memulai Aplikasi (Flutter)

1. Pastikan Flutter SDK telah terinstal di komputer Anda.
2. Jalankan perintah untuk mengunduh paket dependensi:
   ```bash
   flutter pub get
   ```
3. Hubungkan HP/Emulator Android Anda.
4. Jalankan aplikasi menggunakan perintah:
   ```bash
   flutter run
   ```
5. Untuk memeriksa kesehatan kode, gunakan:
   ```bash
   flutter analyze
   ```
