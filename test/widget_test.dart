import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roadwatch_app/pengaduan_form.dart';

void main() {
  testWidgets('Form pengaduan menolak isian kosong', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PengaduanForm())),
    );
    await tester.tap(find.text('Simpan'));
    await tester.pump();

    expect(find.text('Tulis deskripsi minimal 10 karakter'), findsOneWidget);
    expect(find.text('Alamat'), findsNothing);
    expect(find.text('Wajib diisi'), findsOneWidget);
    expect(find.text('Masukkan angka antara -90 dan 90'), findsOneWidget);
    expect(find.text('Masukkan angka antara -180 dan 180'), findsOneWidget);
  });
}
