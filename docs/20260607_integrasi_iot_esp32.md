# Dokumentasi Implementasi: Integrasi IoT Real-Time (ESP32 & Ultrasonic)
Tanggal: 7 Juni 2026

## 1. Arsitektur Komunikasi IoT

Integrasi IoT ini dirancang untuk bekerja secara **lokal, real-time, dan offline** menggunakan protokol **HTTP REST** ringan:
* **Server**: Aplikasi Flutter menjalankan `HttpServer` bawaan (listening pada port `8080` untuk semua interface IPv4).
* **Klien (ESP32)**: Mengirimkan HTTP GET Request ke alamat IP lokal ponsel setiap kali ada event kendaraan terdeteksi.
* **IP Detection**: Aplikasi secara otomatis memindai antarmuka Wi-Fi ponsel dan menampilkan alamat IP-nya di panel Bapenda.
* **Indikator LED Wi-Fi**: LED Biru bawaan ESP32 (GPIO 2) akan berkedip lambat saat mencari koneksi Wi-Fi, dan akan **menyala konstan** saat berhasil terhubung ke Wi-Fi. Jika koneksi terputus, LED akan mati secara otomatis.

### Endpoint API Aplikasi
1. **Pendaftaran Masuk (Entry)**:
   * **URL**: `http://<IP_PONSEL>:8080/entry?spotId=<id_spot>`
   * **Respon**: `{"status":"success","event":"entry","spotId":"spot-1"}`
2. **Pendaftaran Keluar (Exit)**:
   * **URL**: `http://<IP_PONSEL>:8080/exit?spotId=<id_spot>`
   * **Respon**: `{"status":"success","event":"exit","spotId":"spot-1"}`

---

## 2. Skenario Penempatan Fisik & Logika Sensor

Kami menyediakan dua opsi sketch Arduino (.ino) sesuai dengan struktur miniatur parkir Anda:

### Skenario A: Gerbang Masuk & Keluar Terpisah (2 Sensor)
* **File Sketch**: `arduino/park_sys_esp32_2_sensors/park_sys_esp32_2_sensors.ino`
* **Penempatan**:
  * **Sensor Masuk (Trig 12, Echo 13)**: Dipasang sejajar di sisi lajur jalan masuk sebelum palang pintu masuk.
  * **Sensor Keluar (Trig 14, Echo 27)**: Dipasang sejajar di sisi lajur jalan keluar setelah palang pintu keluar.
* **Logika Kerja**:
  * Menggunakan sistem *debounce* sederhana untuk mendeteksi kapan mobil masuk area pancar (< 10cm) dan kapan mobil tersebut pergi. Sinyal hanya dikirim 1 kali per mobil yang lewat.

### Skenario B: Lajur Masuk & Keluar Bersama (1 Sensor Miring 45°)
* **File Sketch**: `arduino/park_sys_esp32_1_sensor/park_sys_esp32_1_sensor.ino`
* **Penempatan**:
  * Sensor tunggal dipasang di sisi gerbang dengan **sudut kemiringan 45 derajat** menghadap ke arah luar (arah datangnya mobil).
* **Logika Kerja (State Machine Dual-Zona)**:
  * Karena kemiringannya, mobil yang **MASUK** akan terdeteksi di zona jauh (13-25cm) terlebih dahulu, baru melaju ke zona dekat (< 10cm).
  * Mobil yang **KELUAR** akan terdeteksi langsung di zona dekat (< 10cm) terlebih dahulu, baru menjauh ke zona jauh (13-25cm).
  * **Sequence Transition Table**:
    * `IDLE` -> `Zona Jauh` -> `Zona Dekat` -> `Lepas` = **MASUK** (Kirim `/entry`)
    * `IDLE` -> `Zona Dekat` -> `Zona Jauh` -> `Lepas` = **KELUAR** (Kirim `/exit`)

---

## 3. Berkas yang Dirubah & Dibuat

### Berkas Flutter (Aplikasi)
1. **[app_state.dart](file:///d:/Mobile%20Apps/park_sys/lib/state/app_state.dart)**:
   * Menambahkan inisialisasi `HttpServer` pada startup.
   * Menambahkan pemindai IP otomatis dan array log aktivitas (`iotLogs`).
2. **[iot_view.dart](file:///d:/Mobile%20Apps/park_sys/lib/views/iot_view.dart)**:
   * Mengubah halaman statis gelap menjadi dashboard terang minimalis (Modern Light Theme).
   * Menampilkan status server, copyable URL IP lokal, visual progress terisi untuk `spot-1`, dan list log request sensor secara real-time.
3. **[warga_view.dart](file:///d:/Mobile%20Apps/park_sys/lib/views/warga_view.dart)**, **[jukir_view.dart](file:///d:/Mobile%20Apps/park_sys/lib/views/jukir_view.dart)**, **[petugas_view.dart](file:///d:/Mobile%20Apps/park_sys/lib/views/petugas_view.dart)**:
   * Menghapus opsi menu "Monitoring IoT" pada Drawer Menu masing-masing agar panel IoT hanya dapat diakses oleh **Bapenda/Admin**.

### Berkas Firmware Arduino (ESP32)
1. **[park_sys_esp32_2_sensors.ino](file:///d:/Mobile%20Apps/park_sys/arduino/park_sys_esp32_2_sensors/park_sys_esp32_2_sensors.ino)**: Sketch kode Arduino ESP32 untuk sistem 2 sensor ultrasonik.
2. **[park_sys_esp32_1_sensor.ino](file:///d:/Mobile%20Apps/park_sys/arduino/park_sys_esp32_1_sensor/park_sys_esp32_1_sensor.ino)**: Sketch kode Arduino ESP32 untuk sistem 1 sensor ultrasonik miring.
