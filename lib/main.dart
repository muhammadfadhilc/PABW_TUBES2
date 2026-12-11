import 'package:material_ui/material_ui.dart';

import 'pengaduan_page.dart';

void main() => runApp(const RoadWatchApp());

class RoadWatchApp extends StatelessWidget {
  const RoadWatchApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'RoadWatch',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const PengaduanPage(),
  );
}
