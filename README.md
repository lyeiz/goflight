# Go Flight ✈️

Aplikasi pemesanan tiket pesawat mobile berbasis **Flutter** dengan desain UI/UX modern ala **Traveloka**, dirancang sesuai mockup Figma Go Flight.

## Fitur Utama

- **Autentikasi & Akun Lengkap**: Splash Screen, Login Email (dengan error state & akun demo `demo@goflight.com` / `password123`), Login Google & Facebook, Registrasi Akun, Lupa Password, serta persistensi sesi (`SharedPreferences`).
- **Beranda (Home)**: Header biru royal dengan search bar melayang, quick menu (**Flight**, **My Trips**, **Flight Status**), popup & banner **Travel Sale**, carousel **Populer Places** (Gunung Fuji, Bali, Singapore), dan shortcut **AI Travel Assistant**.
- **Pencarian Penerbangan (Search Flight)**:
  - Pemilih asal/tujuan dengan tombol swap (`↑↓`), garis putus-putus vertikal, dan **Location Picker** dengan live search & kode bandara IATA.
  - **Custom Calendar Picker** berbahasa Indonesia sesuai desain Figma.
  - Opsi **Sekali Jalan / Pulang-Pergi**, pemilih **Jumlah Penumpang**, dan **Kelas Penerbangan** (`Ekonomi`, `Ekonomi Premium`, `Bisnis`).
- **Daftar & Detail Penerbangan**: Filter/sortir (*Termurah*, *Tercepat*, *Berangkat Pagi*, *Promo*), logo maskapai (Garuda Indonesia, Batik Air, Lion Air, Citilink, Singapore Airlines), serta halaman **Penerbangan Anda** dengan tab *Sedang Berlangsung* & *Selesai*.
- **Pemesanan & Pembayaran Ala Traveloka**:
  - Form **Pesan Tiket** lengkap dengan **Pilih Kursi (Interactive Seat Map)**, Bagasi Tambahan (+10 kg), Asuransi Perjalanan, dan Kode Promo (`TRAVELSALE50`, `GOFLIGHTNEW`, `TPAYLATER10`).
  - **Pembayaran** multi-metode (Visa, Mastercard, TPayLater, QRIS, Transfer Bank / Virtual Account).
  - Konfirmasi **Transaksi Berhasil** & **e-Tiket / Boarding Pass** dengan QR Check-in Online.
- **My Trips**: Kelola perjalanan *Upcoming*, *Completed Trips* (dengan Rating & Review), *Cancelled Trips*, dan pengajuan *Refunds*.
- **Flight Status Real-time**: Cek status penerbangan (*On Time*, *Delayed*, *Cancelled*), info Terminal & Gate, *Refresh Status*, dan *Set Flight Reminder*.
- **TPayLater & Pembayaran Tersimpan**: Pantau limit tersedia, ajukan kenaikan limit, bayar tagihan aktif, filter riwayat transaksi, dan atur kartu tersimpan.
- **Pengaturan & Layanan**: Edit Profil + ganti foto, Ubah Password, Privasi & Keamanan, pilihan Mata Uang (IDR/USD/SGD/JPY), Bahasa (Indonesia/English), Notifikasi, serta **Hubungi Layanan** (WhatsApp, Telepon, Email, AI Assistant).

## Menjalankan Aplikasi

```bash
flutter pub get
flutter run
```
