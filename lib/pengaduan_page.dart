import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'pengaduan.dart';
import 'pengaduan_api.dart';
import 'pengaduan_form.dart';

class PengaduanPage extends StatefulWidget {
  const PengaduanPage({super.key});
  @override
  State<PengaduanPage> createState() => _PengaduanPageState();
}

class _PengaduanPageState extends State<PengaduanPage> {
  final _api = PengaduanApi();
  late Future<List<Pengaduan>> _daftar = _api.list();
  bool _busy = false;

  void _reload() => setState(() => _daftar = _api.list());

  String _pesan(Object error) => switch (error) {
    ApiException() => error.message,
    TimeoutException() =>
      'Waktu koneksi habis. Muat ulang daftar untuk melihat data terakhir.',
    FormatException() =>
      'Respons server bukan JSON yang sesuai. Periksa URL API Laravel.',
    _ => 'Gagal mengakses API. Periksa koneksi dan URL Laravel.',
  };

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_pesan(error))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([Pengaduan? row]) => _run(() async {
    final fields = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => PengaduanForm(pengaduan: row),
    );
    if (fields == null || !mounted) return;
    await _api.save(fields, id: row?.id);
    if (mounted) _reload();
  });

  Future<void> _detail(int id) => _run(() async {
    final row = await _api.detail(id);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(row.kategori),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengaduan #${row.id} · ${row.status}'),
            const SizedBox(height: 12),
            Text(row.deskripsi),
            const SizedBox(height: 12),
            if (row.alamat?.isNotEmpty == true)
              Text('Alamat tercatat: ${row.alamat}'),
            Text('Patokan: ${row.patokan}'),
            Text('Koordinat: ${row.latitude}, ${row.longitude}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  });

  Future<void> _hapus(Pengaduan row) => _run(() async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Hapus pengaduan #${row.id}?'),
        content: Text('${row.kategori}\n${row.patokan}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju != true || !mounted) return;
    await _api.delete(row.id);
    if (mounted) _reload();
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Pengaduan RoadWatch'),
      actions: [
        IconButton(
          tooltip: 'Muat ulang',
          icon: const Icon(Icons.refresh),
          onPressed: _busy ? null : _reload,
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Tambah pengaduan',
      onPressed: _busy ? null : () => _edit(),
      child: const Icon(Icons.add),
    ),
    body: FutureBuilder<List<Pengaduan>>(
      future: _daftar,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(_pesan(snap.error!), textAlign: TextAlign.center),
            ),
          );
        }
        final rows = snap.data!;
        if (rows.isEmpty) {
          return const Center(child: Text('Belum ada pengaduan'));
        }
        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final row = rows[i];
            return ListTile(
              title: Text(row.kategori),
              subtitle: Text('${row.patokan} · ${row.status}'),
              onTap: _busy ? null : () => _detail(row.id),
              trailing: row.bisaDiubah
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit),
                          onPressed: _busy ? null : () => _edit(row),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: _busy ? null : () => _hapus(row),
                        ),
                      ],
                    )
                  : null,
            );
          },
        );
      },
    ),
  );
}
