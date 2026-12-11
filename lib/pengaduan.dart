class Pengaduan {
  const Pengaduan({
    required this.id,
    required this.kategori,
    required this.deskripsi,
    required this.alamat,
    required this.patokan,
    required this.latitude,
    required this.longitude,
    required this.status,
  });

  static const kategoriTersedia = [
    'Kerusakan Jalan',
    'Gangguan Drainase Tepi Jalan',
    'Kerusakan Trotoar',
  ];

  final int id;
  final String kategori;
  final String deskripsi;
  final String? alamat;
  final String patokan;
  final double latitude;
  final double longitude;
  final String status;

  bool get bisaDiubah => status == 'Diajukan';

  factory Pengaduan.fromJson(Map<String, dynamic> json) => Pengaduan(
    id: json['id'] as int,
    kategori: json['kategori'] as String,
    deskripsi: json['deskripsi'] as String,
    alamat: json['alamat'] as String?,
    patokan: json['patokan'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    status: json['status'] as String,
  );
}
