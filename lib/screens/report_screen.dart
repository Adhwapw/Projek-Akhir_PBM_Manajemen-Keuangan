import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../providers/user_provider.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  List<Transaksi> _allTransaksi = [];
  bool _isLoading = true;
  
  // Filter
  DateTime _selectedDate = DateTime.now();
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  
  // Statistics
  double _totalPemasukan = 0;
  double _totalPengeluaran = 0;
  double _selisih = 0;
  
  // Kategori breakdown
  Map<String, double> _pengeluaranPerKategori = {};
  Map<String, double> _pemasukanPerKategori = {};

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final List<String> _bulanList = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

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
      final transaksi = await ApiService.getTransaksi(userId);
      _calculateStatistics(transaksi);
      
      setState(() {
        _allTransaksi = transaksi;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _calculateStatistics(List<Transaksi> transaksiList) {
    // Filter transaksi berdasarkan bulan & tahun yang dipilih
    final filteredTransaksi = transaksiList.where((t) {
      return t.tanggal.month == _selectedMonth && 
             t.tanggal.year == _selectedYear;
    }).toList();

    double pemasukan = 0;
    double pengeluaran = 0;
    Map<String, double> pengeluaranKat = {};
    Map<String, double> pemasukanKat = {};

    for (var t in filteredTransaksi) {
      if (t.tipe == 'pemasukan') {
        pemasukan += t.jumlah;
        pemasukanKat[t.kategori] = (pemasukanKat[t.kategori] ?? 0) + t.jumlah;
      } else {
        pengeluaran += t.jumlah;
        pengeluaranKat[t.kategori] = (pengeluaranKat[t.kategori] ?? 0) + t.jumlah;
      }
    }

    _totalPemasukan = pemasukan;
    _totalPengeluaran = pengeluaran;
    _selisih = pemasukan - pengeluaran;
    _pengeluaranPerKategori = pengeluaranKat;
    _pemasukanPerKategori = pemasukanKat;
  }

  void _showMonthYearPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        int tempMonth = _selectedMonth;
        int tempYear = _selectedYear;
        
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              height: 300,
              child: Column(
                children: [
                  const Text(
                    'Pilih Periode',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Bulan Picker
                  Row(
                    children: [
                      const Text('Bulan: ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: DropdownButton<int>(
                          value: tempMonth,
                          isExpanded: true,
                          items: List.generate(12, (index) {
                            return DropdownMenuItem(
                              value: index + 1,
                              child: Text(_bulanList[index]),
                            );
                          }),
                          onChanged: (value) {
                            setModalState(() => tempMonth = value!);
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  // Tahun Picker
                  Row(
                    children: [
                      const Text('Tahun: ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: DropdownButton<int>(
                          value: tempYear,
                          isExpanded: true,
                          items: List.generate(5, (index) {
                            final year = DateTime.now().year - index;
                            return DropdownMenuItem(
                              value: year,
                              child: Text(year.toString()),
                            );
                          }),
                          onChanged: (value) {
                            setModalState(() => tempYear = value!);
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const Spacer(),
                  
                  // Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedMonth = tempMonth;
                          _selectedYear = tempYear;
                          _calculateStatistics(_allTransaksi);
                        });
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan[400],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Terapkan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text(
            'Laporan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 1,
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_month, color: Colors.black),
              onPressed: _showMonthYearPicker,
              tooltip: 'Pilih Periode',
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: Column(
                  children: [
                    _buildPeriodHeader(),
                    _buildSummarySection(),
                    _buildTabBar(),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildKategoriList(_pengeluaranPerKategori, 'pengeluaran'),
                          _buildKategoriList(_pemasukanPerKategori, 'pemasukan'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  // Period Header
  Widget _buildPeriodHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            '${_bulanList[_selectedMonth - 1]} $_selectedYear',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Summary Section
  Widget _buildSummarySection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          _summaryRow(
            'Total Pemasukan',
            currencyFormatter.format(_totalPemasukan),
            Colors.green,
          ),
          const Divider(height: 20),
          _summaryRow(
            'Total Pengeluaran',
            currencyFormatter.format(_totalPengeluaran),
            Colors.red,
          ),
          const Divider(height: 20),
          _summaryRow(
            'Selisih',
            currencyFormatter.format(_selisih),
            _selisih >= 0 ? Colors.green : Colors.red,
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String title, String amount, Color color, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 15,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  // Tab Bar
  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        labelColor: Colors.cyan[400],
        unselectedLabelColor: Colors.grey[600],
        indicatorColor: Colors.cyan[400],
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Pengeluaran'),
          Tab(text: 'Pemasukan'),
        ],
      ),
    );
  }

  // Kategori List
  Widget _buildKategoriList(Map<String, double> kategoriMap, String tipe) {
    if (kategoriMap.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada ${tipe} bulan ini',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    // Sort by amount (descending)
    final sortedEntries = kategoriMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final total = kategoriMap.values.fold(0.0, (sum, val) => sum + val);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedEntries.length,
      itemBuilder: (context, index) {
        final entry = sortedEntries[index];
        final kategori = entry.key;
        final jumlah = entry.value;
        final percentage = (jumlah / total * 100);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        kategori,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      currencyFormatter.format(jumlah),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: tipe == 'pengeluaran' ? Colors.red[700] : Colors.green[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      tipe == 'pengeluaran' ? Colors.red[400]! : Colors.green[400]!,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                
                Text(
                  '${percentage.toStringAsFixed(1)}% dari total $tipe',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}