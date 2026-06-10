# Folder `firebase/` — bahan untuk Upgrade ke Firebase

Folder ini **belum dipakai** saat aplikasi jalan mode LOKAL. Isinya baru
dipakai ketika kamu mau pindah ke penyimpanan online (Firebase), supaya om
bisa lihat rekap semua orang secara terpusat.

Isi folder:

| File | Gunanya |
|------|---------|
| `firebase_repository.dart` | Kode penyimpanan versi Firebase. **Disalin** ke `lib/data/` saat upgrade. |
| `firestore.rules` | Aturan keamanan database. Ditempel di Firebase Console. |
| `README_FIREBASE.md` | File ini. |

> ⚠️ File `firebase_options.dart` **TIDAK dibuat manual**. File itu otomatis
> dibuat oleh perintah `flutterfire configure` di folder utama project, dan
> akan muncul di `lib/firebase_options.dart`.

**Langkah lengkap ada di `SETUP.md` (bagian "Upgrade ke Firebase").**
