import 'package:firebase_auth/firebase_auth.dart';

import '../config.dart';

/// Login admin (om) sungguhan untuk mode Firebase.
///
/// Bedanya dengan PIN: ini identitas yang DIPAKSA SERVER. Aturan Firestore
/// hanya mengizinkan email [AppConfig.adminEmail] untuk mengubah karyawan &
/// menghapus catatan absen. Karyawan memakai login anonim → tidak punya hak itu
/// walau pegang APK-nya.
///
/// Hanya dipakai saat AppConfig.useFirebase == true (Firebase sudah di-init).
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Apakah pengguna saat ini benar-benar admin (login email, cocok adminEmail).
  bool get sudahLoginAdmin {
    final u = _auth.currentUser;
    return u != null &&
        !u.isAnonymous &&
        (u.email?.toLowerCase() == AppConfig.adminEmail.toLowerCase());
  }

  /// Login sebagai admin. Mengembalikan null bila sukses, atau pesan error.
  Future<String?> loginAdmin(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (!sudahLoginAdmin) {
        // Email valid tapi bukan email admin yang diizinkan server.
        await keluarKeAnon();
        return 'Akun ini bukan admin. Pakai email admin yang benar.';
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesan(e);
    } catch (e) {
      return 'Gagal masuk: $e';
    }
  }

  /// Pastikan HP ini login ANONIM (dipakai HP warung untuk absen).
  /// Keluar dari akun admin bila sedang login admin.
  Future<void> keluarKeAnon() async {
    if (_auth.currentUser != null && !_auth.currentUser!.isAnonymous) {
      await _auth.signOut();
    }
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  String _pesan(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email salah.';
      case 'user-not-found':
        return 'Akun admin belum dibuat. Buat dulu di Firebase Console '
            '(Authentication > Users).';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'network-request-failed':
        return 'Tidak ada internet. Coba lagi.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
      case 'operation-not-allowed':
        return 'Login Email/Password belum diaktifkan di Firebase Console.';
      default:
        return e.message ?? 'Gagal masuk (${e.code}).';
    }
  }
}
