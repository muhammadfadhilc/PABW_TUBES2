import 'package:material_ui/material_ui.dart';

import 'pengaduan.dart';

class PengaduanForm extends StatefulWidget {
  const PengaduanForm({super.key, this.pengaduan});
  final Pengaduan? pengaduan;

  @override
  State<PengaduanForm> createState() => _PengaduanFormState();
}

class _PengaduanFormState extends State<PengaduanForm> {
  final _form = GlobalKey<FormState>();
  late String _kategori =
      widget.pengaduan?.kategori ?? Pengaduan.kategoriTersedia.first;
  late final _deskripsi = TextEditingController(
    text: widget.pengaduan?.deskripsi,
  );
  late final _patokan = TextEditingController(text: widget.pengaduan?.patokan);
  late final _latitude = TextEditingController(
    text: widget.pengaduan?.latitude.toString(),
  );
  late final _longitude = TextEditingController(
    text: widget.pengaduan?.longitude.toString(),
  );

  @override
  void dispose() {
    _deskripsi.dispose();
    _patokan.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  String? _wajib(String? nilai) =>
      (nilai ?? '').trim().isEmpty ? 'Wajib diisi' : null;

  double? _angka(String? teks) =>
      double.tryParse((teks ?? '').trim().replaceAll(',', '.'));

  String? _koordinat(String? teks, int batas) {
    final nilai = _angka(teks);
    if (nilai == null || !nilai.isFinite || nilai.abs() > batas) {
      return 'Masukkan angka antara -$batas dan $batas';
    }
    return null;
  }

  void _simpan() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, <String, dynamic>{
      'kategori': _kategori,
      'deskripsi': _deskripsi.text.trim(),
      'patokan': _patokan.text.trim(),
      'latitude': _angka(_latitude.text)!,
      'longitude': _angka(_longitude.text)!,
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.pengaduan == null ? 'Tambah pengaduan' : 'Edit pengaduan',
    ),
    scrollable: true,
    content: SizedBox(
      width: 430,
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: Pengaduan.kategoriTersedia
                  .map(
                    (nama) => DropdownMenuItem(
                      value: nama,
                      child: Text(nama, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (nilai) {
                if (nilai != null) setState(() => _kategori = nilai);
              },
            ),
            TextFormField(
              controller: _deskripsi,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
              minLines: 2,
              maxLines: 4,
              maxLength: 5000,
              validator: (teks) => (teks ?? '').trim().length < 10
                  ? 'Tulis deskripsi minimal 10 karakter'
                  : null,
            ),
            TextFormField(
              controller: _patokan,
              decoration: const InputDecoration(labelText: 'Patokan'),
              maxLength: 255,
              validator: _wajib,
            ),
            TextFormField(
              controller: _latitude,
              decoration: const InputDecoration(
                labelText: 'Latitude',
                hintText: '-6.9731',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              validator: (teks) => _koordinat(teks, 90),
            ),
            TextFormField(
              controller: _longitude,
              decoration: const InputDecoration(
                labelText: 'Longitude',
                hintText: '107.6305',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              validator: (teks) => _koordinat(teks, 180),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(onPressed: _simpan, child: const Text('Simpan')),
    ],
  );
}
