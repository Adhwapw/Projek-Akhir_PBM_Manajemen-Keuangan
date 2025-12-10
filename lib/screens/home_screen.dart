import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaksi.dart';
import '../models/saldo.dart';
import '../services/api_service.dart';
import '../providers/user_provider.dart';
import 'edit_transaction_screen.dart';
import 'all_transactions_screen.dart';
import 'manage_wallets_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaksi> _transaksiList = [];
  List<Saldo> _saldoList = [];
  bool _isLoading = true;
  double _totalPemasukan = 0;
  double _totalPengeluaran = 0;
  double _totalSaldo = 0;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final userId = userProvider.user?.id;

    if (userId != null) {
      // Load transaksi
      final transaksi = await ApiService.getTransaksi(userId);

      // Load saldo
      final saldo = await ApiService.getSaldo(userId);

      // Hitung total pemasukan & pengeluaran bulan ini
      final now = DateTime.now();
      final currentMonth = now.month;
      final currentYear = now.year;

      double pemasukan = 0;
      double pengeluaran = 0;

      for (var t in transaksi) {
        if (t.tanggal.month == currentMonth && t.tanggal.year == currentYear) {
          if (t.tipe == 'pemasukan') {
            pemasukan += t.jumlah;
          } else {
            pengeluaran += t.jumlah;
          }
        }
      }

      // Hitung total saldo
      double totalSaldo = 0;
      for (var s in saldo) {
        totalSaldo += s.jumlah;
      }

      setState(() {
        _transaksiList = transaksi;
        _saldoList = saldo;
        _totalPemasukan = pemasukan;
        _totalPengeluaran = pengeluaran;
        _totalSaldo = totalSaldo;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  String _getMonthYear() {
    final now = DateTime.now();
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${months[now.month - 1]} ${now.year}';
  }

  String _getRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;

    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    if (diff < 7) return '$diff hari yang lalu';

    return DateFormat('dd MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final userName = userProvider.user?.nama ?? 'User';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: CustomScrollView(
                slivers: [
                  _buildAppBar(userName),
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        _buildHeader(),
                        _buildBalanceCards(),
                        _buildSectionHeader('Transaksi Terbaru', () {
                          // Navigate to all transactions
                        }),
                        _buildTransactionList(),
                        _buildSectionHeader('Saldo', () {}),
                        _buildSaldoCards(),
                        const SizedBox(height: 100), // Spacing for FAB
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // AppBar
  Widget _buildAppBar(String userName) {
    return SliverAppBar(
      backgroundColor: Colors.cyan[400],
      expandedHeight: 0,
      floating: true,
      pinned: false,
      elevation: 0,
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            radius: 18,
            child: Icon(Icons.person, color: Colors.cyan[400], size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Datang',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }

  // Header Pengeluaran
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.cyan[400],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pengeluaran ${_getMonthYear()}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            currencyFormatter.format(_totalPengeluaran),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pemasukan: ${currencyFormatter.format(_totalPemasukan)}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // Balance Cards
  Widget _buildBalanceCards() {
    final sisaAnggaran = _totalPemasukan - _totalPengeluaran;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Row(
        children: [
          Expanded(
            child: _infoCard(
              Icons.account_balance_wallet,
              'Total Saldo',
              currencyFormatter.format(_totalSaldo),
              Colors.blue[100]!,
              Colors.blue[700]!,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _infoCard(
              Icons.trending_up,
              'Selisih Bulan Ini',
              currencyFormatter.format(sisaAnggaran),
              sisaAnggaran >= 0 ? Colors.green[100]! : Colors.red[100]!,
              sisaAnggaran >= 0 ? Colors.green[700]! : Colors.red[700]!,
            ),
          ),
        ],
      ),
    );
  }

  // Section Header
  Widget _buildSectionHeader(String title, VoidCallback onViewAll) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AllTransactionsScreen(),
                ),
              ).then((_) => _loadData()); // Refresh saat kembali
            },
            child: const Text('Lihat semua'),
          ),
        ],
      ),
    );
  }

  // Transactions List
  Widget _buildTransactionList() {
    if (_transaksiList.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada transaksi',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tambahkan transaksi pertama Anda',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }

    // Ambil 5 transaksi terbaru
    final recentTransactions = _transaksiList.take(5).toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemCount: recentTransactions.length,
      itemBuilder: (context, index) {
        final transaksi = recentTransactions[index];
        return _buildTransactionItem(transaksi);
      },
    );
  }

  // Transaction Item
  Widget _buildTransactionItem(Transaksi transaksi) {
    final isIncome = transaksi.tipe == 'pemasukan';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () async {
          // Navigate to edit screen
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditTransactionScreen(transaksi: transaksi),
            ),
          );

          // Refresh if edited or deleted
          if (result == true) {
            _loadData();
          }
        },
        leading: CircleAvatar(
          backgroundColor: isIncome ? Colors.green[100] : Colors.red[100],
          child: Icon(
            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: isIncome ? Colors.green[700] : Colors.red[700],
            size: 20,
          ),
        ),
        title: Text(
          transaksi.kategori,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Text(
          _getRelativeDate(transaksi.tanggal),
          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'} ${currencyFormatter.format(transaksi.jumlah)}',
          style: TextStyle(
            color: isIncome ? Colors.green[700] : Colors.red[700],
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  // Saldo Cards
  Widget _buildSaldoCards() {
    if (_saldoList.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('Tidak ada data saldo'),
      );
    }

    return Column(
      children: [
        // Wallet Cards in Horizontal Scroll
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _saldoList.length + 1, // +1 for "Add Wallet" button
            itemBuilder: (context, index) {
              if (index == _saldoList.length) {
                // Add Wallet Button
                return _buildAddWalletCard();
              }
              final wallet = _saldoList[index];
              return _buildWalletCard(wallet);
            },
          ),
        ),

        // Manage Wallets Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ManageWalletsScreen(),
                ),
              ).then((_) => _loadData());
            },
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: const Text('Kelola Wallet'),
            style: TextButton.styleFrom(foregroundColor: Colors.cyan[700]),
          ),
        ),
      ],
    );
  }

  // Wallet Card
  Widget _buildWalletCard(Saldo wallet) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _getWalletColor(wallet.color),
                _getWalletColor(wallet.color).withOpacity(0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getWalletIcon(wallet.icon),
                  color: Colors.white,
                  size: 24,
                ),
              ),

              // Wallet Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    wallet.namaAkun,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormatter.format(wallet.jumlah),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Add Wallet Card
  Widget _buildAddWalletCard() {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey[300]!, width: 2),
        ),
        elevation: 0,
        color: Colors.grey[50],
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ManageWalletsScreen(),
              ),
            ).then((_) => _loadData());
          },
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.cyan[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add, color: Colors.cyan[700], size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                'Tambah Wallet',
                style: TextStyle(
                  color: Colors.cyan[700],
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper methods
  IconData _getWalletIcon(String iconName) {
    switch (iconName) {
      case 'payments':
        return Icons.payments;
      case 'account_balance':
        return Icons.account_balance;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      case 'credit_card':
        return Icons.credit_card;
      case 'savings':
        return Icons.savings;
      default:
        return Icons.wallet;
    }
  }

  Color _getWalletColor(String colorName) {
    switch (colorName) {
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'red':
        return Colors.red;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      default:
        return Colors.cyan;
    }
  }

  // Info Card Template
  Widget _infoCard(
    IconData icon,
    String title,
    String value,
    Color bgColor,
    Color iconColor,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: bgColor,
              radius: 20,
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
