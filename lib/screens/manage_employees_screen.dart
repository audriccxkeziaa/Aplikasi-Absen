import 'package:flutter/material.dart';

import '../data/repository_provider.dart';
import '../models/employee.dart';
import '../utils/ids.dart';
import '../widgets/employee_avatar.dart';

/// Layar admin untuk menambah / mengubah / menghapus karyawan warung.
class ManageEmployeesScreen extends StatefulWidget {
  const ManageEmployeesScreen({super.key});

  @override
  State<ManageEmployeesScreen> createState() => _ManageEmployeesScreenState();
}

class _ManageEmployeesScreenState extends State<ManageEmployeesScreen> {
  List<Employee> _all = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final list = await Repo.instance.getEmployees(hanyaAktif: false);
    if (!mounted) return;
    setState(() {
      _all = list;
      _loading = false;
    });
  }

  Future<void> _formKaryawan({Employee? edit}) async {
    final nama = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormKaryawan(edit: edit),
    );
    if (nama == null) return;
    final e = edit?.copyWith(nama: nama) ?? Employee(id: buatId(), nama: nama);
    await Repo.instance.saveEmployee(e);
    _muat();
  }

  Future<void> _hapus(Employee e) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus karyawan?'),
        content: Text(
          '${e.nama} akan dihapus dari daftar.\n\n'
          'Catatan: riwayat absen yang lama tetap tersimpan. Kalau hanya '
          'ingin menyembunyikan, pakai "Nonaktifkan" saja.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (yakin == true) {
      await Repo.instance.deleteEmployee(e.id);
      _muat();
    }
  }

  Future<void> _toggleAktif(Employee e) async {
    await Repo.instance.saveEmployee(e.copyWith(aktif: !e.aktif));
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Kelola Karyawan (${_all.length})')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formKaryawan(),
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _all.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada karyawan. Tekan "Tambah".',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  itemCount: _all.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _tile(_all[i]),
                ),
    );
  }

  Widget _tile(Employee e) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: EmployeeAvatar(employee: e),
        title: Text(
          e.nama,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: e.aktif ? null : Colors.black38,
            decoration: e.aktif ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: e.aktif ? null : const Text('Nonaktif'),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            switch (v) {
              case 'edit':
                _formKaryawan(edit: e);
              case 'aktif':
                _toggleAktif(e);
              case 'hapus':
                _hapus(e);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit nama')),
            PopupMenuItem(
              value: 'aktif',
              child: Text(e.aktif ? 'Nonaktifkan' : 'Aktifkan'),
            ),
            const PopupMenuItem(value: 'hapus', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }
}

/// Form tambah/edit nama karyawan. Mengembalikan nama (String) saat disimpan.
class _FormKaryawan extends StatefulWidget {
  final Employee? edit;
  const _FormKaryawan({this.edit});

  @override
  State<_FormKaryawan> createState() => _FormKaryawanState();
}

class _FormKaryawanState extends State<_FormKaryawan> {
  late final TextEditingController _nama;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.edit?.nama ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  void _simpan() {
    final nama = _nama.text.trim();
    if (nama.isEmpty) return;
    Navigator.pop(context, nama);
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + pad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.edit == null ? 'Tambah Karyawan' : 'Edit Nama',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nama,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama karyawan',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            onSubmitted: (_) => _simpan(),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _simpan, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
