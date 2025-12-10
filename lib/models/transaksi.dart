class Transaksi {
  final int? id;
  final int userId;
  final int? akunId;     // NEW
  final String tipe;
  final double jumlah;
  final String kategori;
  final DateTime tanggal;
  final String? catatan;

  Transaksi({
    this.id,
    required this.userId,
    this.akunId,           // NEW
    required this.tipe,
    required this.jumlah,
    required this.kategori,
    required this.tanggal,
    this.catatan,
  });

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    return Transaksi(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      akunId: json['akun_id'] != null ? int.parse(json['akun_id'].toString()) : null,  // NEW
      tipe: json['tipe'],
      jumlah: double.parse(json['jumlah'].toString()),
      kategori: json['kategori'],
      tanggal: DateTime.parse(json['tanggal']),
      catatan: json['catatan'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      if (akunId != null) 'akun_id': akunId,  // NEW
      'tipe': tipe,
      'jumlah': jumlah,
      'kategori': kategori,
      'tanggal': tanggal.toIso8601String().split('T')[0],
      'catatan': catatan ?? '',
    };
  }
}