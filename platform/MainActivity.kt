// ============================================================================
//  WAJIB untuk fingerprint (plugin local_auth) di Android.
//
//  Setelah menjalankan `flutter create .`, file MainActivity bawaan
//  meng-extend FlutterActivity. Plugin local_auth BUTUH FlutterFragmentActivity,
//  kalau tidak, dialog sidik jari akan error/crash.
//
//  Cara pakai:
//    1) Cari file MainActivity.kt hasil generate, biasanya di:
//       android/app/src/main/kotlin/<paket-kamu>/MainActivity.kt
//    2) Ganti seluruh isinya dengan isi file ini.
//    3) PASTIKAN baris `package ...` di bawah SAMA dengan paket aplikasimu
//       (lihat applicationId di android/app/build.gradle).
//       Contoh di sini memakai com.warung.aplikasi_absen
// ============================================================================

package com.warung.aplikasi_absen

import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
