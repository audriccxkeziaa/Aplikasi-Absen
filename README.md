# Absen Warung 🏪👆

Aplikasi absen sederhana untuk **warung**, memakai **sidik jari HP**
(Android & iOS), sebagai **pengganti mesin absen**. Dibuat dengan **Flutter**.
Cocok untuk ±10 orang.

Konsepnya: **2 jenis HP**, satu aplikasi yang sama.

| Jenis HP | Untuk siapa | Fungsi |
|----------|-------------|--------|
| 📋 **HP Absen Warung** | ditaruh di warung | Karyawan ketuk namanya → tempel sidik jari → tercatat Masuk/Pulang. Itu saja. |
| 📊 **HP Admin (Pantau)** | HP pribadi om | Pantau rekap (siapa hadir/telat/belum) & kelola karyawan **dari mana saja**, walau om lagi ke luar kota. Dikunci **PIN**. |

> ℹ️ **Tentang sidik jari di HP:** fingerprint HP memverifikasi *pemilik HP*,
> bukan mengenali 10 orang berbeda seperti mesin absen kantor. Karena itu di
> HP warung **pilih nama dulu** baru tempel sidik jari (sebagai konfirmasi).
> Kalau HP belum punya sidik jari, absen tetap bisa lewat konfirmasi/PIN HP.

> ⚠️ **PENTING — agar om bisa pantau dari luar kota:** HP warung & HP om harus
> berbagi data lewat internet. Itu artinya **wajib mengaktifkan Firebase**
> (gratis untuk 10 orang). Tanpa Firebase (mode Lokal), data hanya ada di
> masing-masing HP dan om tidak bisa melihat data warung dari jauh. Cara
> mengaktifkan ada di **[SETUP.md](SETUP.md) bagian 7**.

---

## ⚡ Mulai Cepat

Aplikasi bisa dicoba dulu **mode Lokal** (tanpa internet) di 1 HP untuk melihat
tampilannya. Setelah Flutter terpasang:

```bash
flutter create .          # sekali: membuat folder android/ios (lihat SETUP.md)
flutter pub get
flutter run               # jalankan ke HP/emulator
```

Belum pasang Flutter? **Baca [SETUP.md](SETUP.md)** — panduan lengkap dari nol:
install, jalankan, aktifkan fingerprint, build APK, **dan aktifkan Firebase
(wajib untuk pantau jarak jauh)**.

---

## ✨ Fitur

- ✅ Absen **Masuk** & **Pulang** dengan jam otomatis
- ✅ Verifikasi **sidik jari** (dengan fallback konfirmasi/PIN HP)
- ✅ Jam digital hidup + tanggal Bahasa Indonesia
- ✅ Tanda **terlambat** otomatis (jam standar bisa diatur)
- ✅ HP Admin: rekap per tanggal (hadir/telat/belum) + salin **CSV** (Excel/WA)
- ✅ Kelola karyawan dari HP Admin: tambah / edit / nonaktifkan / hapus
- ✅ Mode HP & menu admin **dikunci PIN**
- ✅ **Firebase** untuk pantau terpusat dari mana saja (om di luar kota)

---

## 🗂️ Struktur Kode

```
lib/
├── main.dart                 # titik masuk + router peran HP (warung/admin)
├── config.dart               # SETELAN: nama warung, PIN admin, jam masuk, saklar Firebase
├── theme.dart                # warna & gaya
├── models/                   # Employee, AttendanceRecord
├── data/                     # repository (lokal) + seed data contoh
├── services/                 # biometric (sidik jari) + device_settings (peran HP)
├── flows/absen_flow.dart     # alur 1x absen (sidik jari → simpan → hasil)
├── utils/                    # format tanggal/jam, pembuat ID
├── widgets/                  # avatar, status chip, dialog PIN
└── screens/
    ├── mode_select_screen.dart   # pilih HP ini: Warung / Admin
    ├── home_screen.dart          # HP Warung: layar absen
    ├── rekap_screen.dart         # HP Admin: pantau rekap (beranda admin)
    └── manage_employees_screen.dart  # HP Admin: kelola karyawan

firebase/                     # bahan upgrade ke Firebase (WAJIB utk pantau jarak jauh)
platform/                     # file Android untuk fingerprint (dipakai saat setup)
SETUP.md                      # panduan lengkap dari nol
```

## 🔧 Pengaturan cepat

Buka [lib/config.dart](lib/config.dart):
- `namaTempat` — nama warung yang tampil
- `adminPin` — PIN untuk mode Admin & ganti mode (default `1234`)
- `jamMasukStandar` / `menitMasukStandar` — batas jam masuk (penanda telat)
- `useFirebase` — `false` = Lokal (coba 1 HP), `true` = Firebase (pantau jarak jauh)

---

Dibuat dengan ❤️ untuk warung om. Pertanyaan/penyesuaian? Tinggal bilang.
