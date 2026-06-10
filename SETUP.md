# Panduan Setup Lengkap — Absen Warung (dari nol)

Panduan ini untuk **Windows** (laptop kamu sekarang). Ikuti urut dari atas.

> **Penting soal iOS:** build aplikasi iOS (iPhone) **wajib pakai Mac + Xcode**
> — ini aturan Apple, bukan dari kodenya. Kode kita sudah 1 untuk Android & iOS.
> Di Windows ini kita fokus **Android** dulu (bisa 100% jalan). iOS bisa
> menyusul nanti di Mac atau lewat layanan cloud (mis. Codemagic).

Daftar isi:
1. [Install Flutter & Android Studio](#1-install-flutter--android-studio)
2. [Siapkan project ini](#2-siapkan-project-ini)
3. [Aktifkan fingerprint (Android)](#3-aktifkan-fingerprint-android)
4. [Menjalankan aplikasi](#4-menjalankan-aplikasi)
5. [Build APK untuk dibagikan](#5-build-apk-untuk-dibagikan)
6. [Cara memakai aplikasi](#6-cara-memakai-aplikasi)
7. [Upgrade ke Firebase (rekap online)](#7-upgrade-ke-firebase-rekap-online)
8. [iOS (nanti, butuh Mac)](#8-ios-nanti-butuh-mac)
9. [Masalah umum / troubleshooting](#9-masalah-umum--troubleshooting)

---

## 1. Install Flutter & Android Studio

### a. Flutter SDK
1. Buka https://docs.flutter.dev/get-started/install/windows
2. Download Flutter SDK (zip), ekstrak ke mis. `C:\src\flutter`
   (hindari folder yang butuh admin seperti `C:\Program Files`).
3. Tambahkan `C:\src\flutter\bin` ke **Environment Variables > Path**.
4. Buka PowerShell baru, cek:
   ```powershell
   flutter --version
   ```

### b. Android Studio (untuk Android SDK + emulator)
1. Download: https://developer.android.com/studio , install.
2. Saat pertama buka, ikuti wizard sampai komponen **Android SDK** terpasang.
3. Di Android Studio: **More Actions > SDK Manager**, pastikan terpasang:
   - Android SDK Platform (versi terbaru)
   - Android SDK Command-line Tools
   - Android SDK Build-Tools
4. Setujui lisensi SDK:
   ```powershell
   flutter doctor --android-licenses
   ```

### c. Cek kesiapan
```powershell
flutter doctor
```
Targetnya **"Flutter"** dan **"Android toolchain"** sudah ✓ (centang hijau).
Bagian iOS/Xcode boleh ✗ di Windows — itu wajar.

---

## 2. Siapkan project ini

Project ini sudah berisi seluruh **kode aplikasi** (folder `lib/`) tapi
**belum** punya folder `android/` & `ios/` (itu dibuat otomatis oleh Flutter).

Buka PowerShell **di dalam folder project ini**, lalu:

```powershell
# (opsional, disarankan) simpan dulu sebagai git agar aman
git init
git add .
git commit -m "Kode awal aplikasi absen"

# Buat folder android/ & ios/ TANPA menimpa kode lib/ kita.
# --org menentukan nama paket (HARUS sama dengan file platform/MainActivity.kt)
flutter create --org com.warung --project-name aplikasi_absen --platforms=android,ios .

# Ambil semua package (ini menghilangkan semua error "Target of URI doesn't exist")
flutter pub get
```

> `flutter create .` hanya **menambahkan** file yang belum ada (android/, ios/,
> dll). File `lib/` dan `pubspec.yaml` milik kita tidak ditimpa. Kalau ragu,
> commit git dulu (langkah di atas) sebagai cadangan.

---

## 3. Aktifkan fingerprint (Android)

Plugin sidik jari (`local_auth`) butuh **2 penyesuaian kecil** setelah langkah 2.
File contohnya sudah disiapkan di folder [`platform/`](platform/).

**a. Ganti MainActivity** agar memakai `FlutterFragmentActivity`:
- Cari file: `android/app/src/main/kotlin/com/warung/aplikasi_absen/MainActivity.kt`
- Ganti seluruh isinya dengan isi [`platform/MainActivity.kt`](platform/MainActivity.kt).
  (Pastikan baris `package ...` sama persis.)

**b. Tambah izin & minSdk** — ikuti
[`platform/AndroidManifest-permissions.txt`](platform/AndroidManifest-permissions.txt):
- Tambah `USE_BIOMETRIC` di `android/app/src/main/AndroidManifest.xml`
- Set `minSdkVersion 23` di `android/app/build.gradle`

> Kalau dilewati: aplikasi tetap jalan, tapi saat menekan tombol absen, dialog
> sidik jari bisa error. Jadi lakukan langkah ini ya.

---

## 4. Menjalankan aplikasi

**Pakai HP Android asli (paling gampang untuk tes sidik jari):**
1. Di HP: **Pengaturan > Tentang Ponsel > ketuk "Nomor Build" 7x** untuk
   mengaktifkan **Opsi Pengembang**.
2. **Opsi Pengembang > USB Debugging: ON**.
3. **Pastikan HP sudah punya sidik jari terdaftar** (Pengaturan > Keamanan).
4. Colok HP ke laptop via USB, izinkan "Allow USB debugging".
5. Jalankan:
   ```powershell
   flutter devices    # pastikan HP terbaca
   flutter run        # pilih HP bila ditanya
   ```

**Pakai emulator:** bisa, tapi sidik jari di emulator harus disimulasikan
(Android Emulator > Extended Controls > Fingerprint). HP asli lebih nyata.

Saat aplikasi pertama terbuka → muncul **pilih peran HP** (Absen Warung / Admin).

---

## 5. Build APK untuk dibagikan

Untuk memasang ke HP warung & HP admin tanpa kabel, buat file **APK**:

```powershell
flutter build apk --release
```

Hasilnya:
```
build/app/outputs/flutter-apk/app-release.apk
```
Kirim file `app-release.apk` itu (via WhatsApp/Google Drive) ke tiap HP, lalu
pasang (HP perlu izinkan "Install dari sumber tidak dikenal").

> APK ini belum ditandatangani untuk Play Store. Untuk pemakaian internal 10
> orang, APK langsung seperti ini sudah cukup. Kalau nanti mau ke Play Store,
> kabari saya untuk langkah signing.

---

## 6. Cara memakai aplikasi

Saat aplikasi pertama dibuka, muncul **pilih peran HP**: *HP Absen Warung* atau
*HP Admin (Pantau)*.

**A. HP yang ditaruh di warung** (pengganti mesin absen):
1. Pilih **HP Absen Warung**.
2. Layar menampilkan kartu nama semua karyawan + jam besar.
3. Karyawan **ketuk namanya** → pilih **Masuk/Pulang** → **tempel sidik jari**
   (yang terdaftar di HP itu) → tercatat. Selesai — HP ini cuma untuk absen.

**B. HP pribadi om** (untuk memantau, termasuk saat di luar kota):
1. Pilih **HP Admin (Pantau)** → masukkan **PIN** (default `1234`, ganti di
   [lib/config.dart](lib/config.dart)).
2. Langsung lihat rekap per tanggal: siapa **hadir/telat/belum**. Geser
   tanggal dengan panah atau ketuk tanggalnya.
3. Tombol **salin CSV** (kanan atas) → tempel rekap ke Excel/WhatsApp.
4. Menu **⋮ (kanan atas) > Kelola Karyawan** → tambah/edit/hapus 10 nama.
5. Menu **⋮ > Ganti Mode HP** → kembali ke pemilihan peran.

> Di HP warung, mengubah peran juga dikunci PIN (ikon gembok kanan atas), agar
> karyawan tidak bisa mengintip rekap atau mengubah daftar.

> 🔴 **WAJIB untuk pantau jarak jauh:** agar HP om (langkah B) bisa melihat
> data dari HP warung (langkah A) — apalagi beda kota — keduanya harus berbagi
> data lewat internet. Ini **hanya bekerja bila Firebase aktif** (langkah 7).
> Dalam **mode Lokal**, data tiap HP terpisah, jadi HP om TIDAK akan melihat
> absen dari HP warung. Mode Lokal hanya untuk mencoba tampilan di 1 HP.

---

## 7. Aktifkan Firebase (WAJIB untuk pantau jarak jauh)

Inilah yang membuat om bisa **memantau absen warung dari mana saja**. Tanpa ini,
HP om tidak bisa melihat data HP warung. Aktifkan setelah aplikasi lokal
terbukti jalan.

### a. Buat project Firebase
1. Buka https://console.firebase.google.com → **Add project** → beri nama
   (mis. "absen-warung"). Google Analytics boleh dimatikan.
2. Di menu **Build > Firestore Database** → **Create database** →
   pilih lokasi (mis. `asia-southeast2` Jakarta) → mode **Production**.
3. Di **Build > Authentication** → **Get started** → aktifkan
   **Anonymous** (Sign-in method > Anonymous > Enable).

### b. Pasang alat & hubungkan
```powershell
# Install CLI Firebase & FlutterFire (sekali saja)
npm install -g firebase-tools
dart pub global activate flutterfire_cli

firebase login            # login ke akun Google
flutterfire configure     # pilih project tadi; pilih platform android (& ios)
```
`flutterfire configure` akan membuat file **`lib/firebase_options.dart`** dan
mengatur Android otomatis.

### c. Aktifkan dependency Firebase
1. Buka [`pubspec.yaml`](pubspec.yaml) → **hapus tanda `#`** pada 3 baris:
   ```yaml
   firebase_core: ^3.6.0
   cloud_firestore: ^5.4.4
   firebase_auth: ^5.3.1
   ```
2. ```powershell
   flutter pub get
   ```

### d. Pasang kode Firebase
1. **Salin** file `firebase/firebase_repository.dart` → ke `lib/data/firebase_repository.dart`.
2. Buka [`lib/data/repository_provider.dart`](lib/data/repository_provider.dart),
   **hapus `// FIREBASE:`** pada 2 baris yang ditandai (jadikan kode aktif):
   ```dart
   import 'firebase_repository.dart';
   ...
   _instance = FirebaseRepository();
   ```
3. Buka [`lib/config.dart`](lib/config.dart) → set:
   ```dart
   static const bool useFirebase = true;
   ```

### e. Pasang aturan keamanan
1. Buka Firebase Console > **Firestore Database > Rules**.
2. Tempel isi [`firebase/firestore.rules`](firebase/firestore.rules) → **Publish**.

### f. Jalankan ulang
```powershell
flutter run
```
Sekarang semua absen dari semua HP masuk ke 1 database. HP om otomatis melihat
gabungan semuanya. 🎉

---

## 8. iOS (nanti, butuh Mac)

Kode sudah siap iOS. Saat kamu punya akses Mac:
1. Install Xcode + CocoaPods.
2. Di project ini: `flutter pub get`, lalu `cd ios && pod install`.
3. Untuk fingerprint iOS (Face ID): tambah di `ios/Runner/Info.plist`:
   ```xml
   <key>NSFaceIDUsageDescription</key>
   <string>Untuk verifikasi saat absen</string>
   ```
4. `flutter run` (ke iPhone) atau build via Xcode.
   Untuk pasang ke iPhone tanpa Mac, gunakan layanan cloud seperti Codemagic.

---

## 9. Masalah umum / troubleshooting

**Semua file `lib/` merah "Target of URI doesn't exist".**
→ Normal sebelum `flutter pub get`. Jalankan `flutter pub get`. Hilang sendiri.

**`flutter create .` katanya menimpa file?**
→ Tidak menimpa `lib/`/`pubspec.yaml` yang sudah ada. Sudah commit git? Aman.

**Tombol absen → error / dialog sidik jari tidak muncul.**
→ Pastikan langkah 3 dilakukan (MainActivity = FlutterFragmentActivity,
  izin USE_BIOMETRIC, minSdk 23). Pastikan HP sudah daftar sidik jari.

**HP belum punya sidik jari.**
→ Aplikasi tetap bisa: akan minta konfirmasi manual / PIN HP. Tapi untuk
  keamanan, daftarkan sidik jari di Pengaturan HP.

**Build gagal terkait Firebase padahal belum setup.**
→ Pastikan 3 baris `firebase_*` di `pubspec.yaml` masih **ter-komentar**
  (`#`) sampai kamu benar-benar melakukan langkah 7.

**Mau ganti nama warung / jam masuk standar.**
→ Edit [`lib/config.dart`](lib/config.dart).

Butuh bantuan lain (logo, warna, fitur tambahan, Play Store)? Tinggal bilang. 🙌
