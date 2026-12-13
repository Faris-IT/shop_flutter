<div align="center">

<img src="docs/banner.svg" alt="Shop Flutter" width="100%">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart_3.9+-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![OpenStreetMap](https://img.shields.io/badge/OpenStreetMap-7EBC6F?style=for-the-badge&logo=openstreetmap&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

**Aplikasi e-commerce perlengkapan komputer dengan sistem poin dan mini game.**

[Fitur](#-fitur) • [Cara Menjalankan](#-cara-menjalankan) • [Akun Demo](#-akun-demo) • [Struktur](#-struktur-proyek)

</div>

## ✨ Fitur

| | Fitur | Keterangan |
|---|---|---|
| 🔐 | Login & Register | Data tiap pengguna disimpan terpisah |
| 🛍️ | Katalog | 27 produk dalam 9 kategori, lengkap dengan pencarian |
| 📦 | Detail Produk | Stok, ulasan, rating, dan tombol bagikan |
| ❤️ | Wishlist & Keranjang | Simpan favorit dan pilih barang untuk checkout |
| 🎟️ | Voucher | 20 voucher dengan syarat minimal belanja |
| 🚚 | Checkout | Pilihan pengiriman; COD, transfer bank, atau e-wallet (simulasi) |
| 📍 | Alamat via Peta | Pilih lokasi dari peta atau GPS |
| 🧾 | Riwayat Pesanan | Lihat pesanan yang pernah dibuat |

## 🎮 Main Game, Dapat Faris Poin

Poin bisa dipakai sebagai potongan harga saat checkout (1 poin = Rp 1).

| Game | Cara dapat poin |
|---|---|
| 🐍 Snake | Setiap skor bernilai 20 poin |
| 🎡 Spin Wheel | Hadiah 50 sampai 500 poin |
| ❓ Quiz | Hadiah berdasarkan skor |
| ⭕ Tic Tac Toe | Hadiah saat menang atau seri |

## 📸 Tampilan

<table align="center">
  <tr>
    <td align="center"><img src="docs/screenshots/login.png" width="180" alt="Halaman login"><br><sub><b>Login</b></sub></td>
    <td align="center"><img src="docs/screenshots/home.png" width="180" alt="Beranda"><br><sub><b>Beranda</b></sub></td>
    <td align="center"><img src="docs/screenshots/detail.png" width="180" alt="Detail produk"><br><sub><b>Detail Produk</b></sub></td>
    <td align="center"><img src="docs/screenshots/checkout.png" width="180" alt="Checkout"><br><sub><b>Checkout</b></sub></td>
    <td align="center"><img src="docs/screenshots/game.png" width="180" alt="Mini game"><br><sub><b>Mini Game</b></sub></td>
  </tr>
</table>

## 🛠️ Teknologi

| Kebutuhan | Package |
|---|---|
| Penyimpanan lokal | `shared_preferences` |
| Peta & lokasi | `flutter_map`, `latlong2`, `geolocator`, `geocoding` |
| Gambar | `cached_network_image` |
| Berbagi | `share_plus` |
| Format | `intl` |

## 🚀 Cara Menjalankan

Butuh Flutter dengan Dart SDK **3.9.2** atau lebih baru.

```bash
git clone https://github.com/Faris-IT/shop_flutter.git
cd shop_flutter
flutter pub get
flutter run
```

## 🔑 Akun Demo

| Username | Password |
|---|---|
| `user` | `1234` |
| `Faris` | `1234` |
| `seller` | `1234` |

## 📁 Struktur Proyek

```
lib/
├── data/       # Data produk, voucher, dan akun demo
├── models/     # Model data
├── pages/      # Halaman aplikasi dan mini game
├── services/   # Penyimpanan lokal
└── main.dart
```

## ⚠️ Catatan

Ini proyek pembelajaran. Pembayaran hanya simulasi, dan data (termasuk password) disimpan di perangkat tanpa enkripsi. Jangan gunakan password asli.

## 🗺️ Rencana Pengembangan

- [ ] Backend dan database online
- [ ] Autentikasi yang aman
- [ ] Dashboard penjual
- [ ] Mode gelap

## 👨‍💻 Pembuat

**Muhammad Faris** · Bogor, Indonesia
[GitHub](https://github.com/Faris-IT) · [Instagram](https://instagram.com/m_faris101)

## 📄 Lisensi

Kode berlisensi [MIT](LICENSE). Gambar produk dan logo merek tetap milik pemiliknya masing-masing.
