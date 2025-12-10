class Saldo {
  final int id;
  final int userId;
  final String namaAkun;
  final double jumlah;
  final String icon;      // NEW
  final String color;     // NEW

  Saldo({
    required this.id,
    required this.userId,
    required this.namaAkun,
    required this.jumlah,
    this.icon = 'wallet',
    this.color = 'blue',
  });

  factory Saldo.fromJson(Map<String, dynamic> json) {
    return Saldo(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      namaAkun: json['nama_akun'],
      jumlah: double.parse(json['jumlah'].toString()),
      icon: json['icon'] ?? 'wallet',
      color: json['color'] ?? 'blue',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nama_akun': namaAkun,
      'jumlah': jumlah,
      'icon': icon,
      'color': color,
    };
  }
}