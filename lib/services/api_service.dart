import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/transaksi.dart';
import '../models/saldo.dart';

class ApiService {
  // GANTI dengan IP komputer Anda jika test di device fisik
  // Cek IP dengan: ipconfig (Windows) atau ifconfig (Mac/Linux)
  static const String baseUrl = 'http://192.168.1.7/api_keuangan';
  // Contoh: static const String baseUrl = 'http://192.168.1.100/api_keuangan';

  // Login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // Register
  static Future<Map<String, dynamic>> register(String nama, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nama': nama, 'email': email, 'password': password}),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // Tambah Transaksi
  static Future<Map<String, dynamic>> addTransaksi(Transaksi transaksi) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_transaksi.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(transaksi.toJson()),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // Get Transaksi
  static Future<List<Transaksi>> getTransaksi(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_transaksi.php?user_id=$userId'),
      );

      final data = jsonDecode(response.body);
      if (data['success']) {
        List<Transaksi> transaksi = (data['data'] as List)
            .map((item) => Transaksi.fromJson(item))
            .toList();
        return transaksi;
      }
      return [];
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }

  // Get Saldo
  static Future<List<Saldo>> getSaldo(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_saldo.php?user_id=$userId'),
      );

      final data = jsonDecode(response.body);
      if (data['success']) {
        List<Saldo> saldo = (data['data'] as List)
            .map((item) => Saldo.fromJson(item))
            .toList();
        return saldo;
      }
      return [];
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }

  // Update Transaksi
static Future<Map<String, dynamic>> updateTransaksi(Transaksi transaksi) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/update_transaksi.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': transaksi.id,
        'user_id': transaksi.userId,
        'tipe': transaksi.tipe,
        'jumlah': transaksi.jumlah,
        'kategori': transaksi.kategori,
        'tanggal': transaksi.tanggal.toIso8601String().split('T')[0],
        'catatan': transaksi.catatan ?? '',
      }),
    );

    return jsonDecode(response.body);
  } catch (e) {
    return {'success': false, 'message': 'Koneksi gagal: $e'};
  }
}

// Delete Transaksi
static Future<Map<String, dynamic>> deleteTransaksi(int id, int userId) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/delete_transaksi.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
        'user_id': userId,
      }),
    );

    return jsonDecode(response.body);
  } catch (e) {
    return {'success': false, 'message': 'Koneksi gagal: $e'};
  }
}

// Add Wallet
static Future<Map<String, dynamic>> addWallet(int userId, String namaAkun, String icon, String color) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/add_wallet.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'nama_akun': namaAkun,
        'icon': icon,
        'color': color,
      }),
    );
    return jsonDecode(response.body);
  } catch (e) {
    return {'success': false, 'message': 'Koneksi gagal: $e'};
  }
}

// Update Wallet
static Future<Map<String, dynamic>> updateWallet(int id, int userId, String namaAkun, String icon, String color) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/update_wallet.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
        'user_id': userId,
        'nama_akun': namaAkun,
        'icon': icon,
        'color': color,
      }),
    );
    return jsonDecode(response.body);
  } catch (e) {
    return {'success': false, 'message': 'Koneksi gagal: $e'};
  }
}

// Delete Wallet
static Future<Map<String, dynamic>> deleteWallet(int id, int userId) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/delete_wallet.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
        'user_id': userId,
      }),
    );
    return jsonDecode(response.body);
  } catch (e) {
    return {'success': false, 'message': 'Koneksi gagal: $e'};
  }
}
}

