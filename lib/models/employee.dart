/// Data 1 orang karyawan warung.
class Employee {
  final String id;
  final String nama;

  /// Jika false, karyawan disembunyikan dari daftar absen (mis. sudah keluar)
  /// tanpa menghapus riwayat absennya.
  final bool aktif;

  const Employee({
    required this.id,
    required this.nama,
    this.aktif = true,
  });

  Employee copyWith({String? nama, bool? aktif}) => Employee(
        id: id,
        nama: nama ?? this.nama,
        aktif: aktif ?? this.aktif,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'nama': nama,
        'aktif': aktif,
      };

  factory Employee.fromMap(Map<String, dynamic> map) => Employee(
        id: map['id'] as String,
        nama: map['nama'] as String,
        aktif: map['aktif'] as bool? ?? true,
      );

  /// Inisial untuk avatar, mis. "Budi Santoso" -> "BS".
  String get inisial {
    final parts =
        nama.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
