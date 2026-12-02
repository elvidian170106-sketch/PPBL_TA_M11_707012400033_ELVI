class Report {
  final int? id;
  final String judul;
  final String kategori;
  final String lokasi;
  final String deskripsi;
  final DateTime tanggal;
  final String status;

  Report({
    this.id,
    required this.judul,
    required this.kategori,
    required this.lokasi,
    required this.deskripsi,
    required this.tanggal,
    required this.status,
  });

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'] as int,
      judul: map['judul'] as String,
      kategori: map['kategori'] as String,
      lokasi: map['lokasi'] as String,
      deskripsi: map['deskripsi'] as String,
      tanggal: DateTime.parse(map['tanggal'] as String),
      status: map['status'] as String,
    );
  }

  // user_id tidak dikirim: otomatis terisi auth.uid() di database
  Map<String, dynamic> toMap() {
    return {
      'judul': judul,
      'kategori': kategori,
      'lokasi': lokasi,
      'deskripsi': deskripsi,
      'tanggal': tanggal.toIso8601String().substring(0, 10),
      'status': status,
    };
  }
}