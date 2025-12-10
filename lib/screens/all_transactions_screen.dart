import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../providers/user_provider.dart';
import 'edit_transaction_screen.dart';

class AllTransactionsScreen extends StatefulWidget {
  const AllTransactionsScreen({super.key});

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  List<Transaksi> _allTransaksi = [];
  List<Transaksi> _filteredTransaksi = [];
  bool _isLoading = true;
  
  // Search & Filter
  final TextEditingController _searchController = TextEditingController();
  String? _selectedKategori;
  String? _selectedTipe; // 'all', 'pemasukan', 'pengeluaran'
  DateTimeRange? _selectedDateRange;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Semua kategori
  final List<String> _allKategori = [
    'Makanan & Minuman',
    'Transportasi',
    'Belanja',
    'Hiburan',
    'Kesehatan',
    'Pendidikan',
    'Tagihan',
    'Gaji',
    'Bonus',
    'Investasi',
    'Hadiah',
    'Freelance',
    'Bisnis',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _selectedTipe = 'all';
    _loadData();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final userId = userProvider.user?.id;

    if (userId != null) {
      final transaksi = await ApiService.getTransaksi(userId);
      
      setState(() {
        _allTransaksi = transaksi;
        _filteredTransaksi = transaksi;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    List<Transaksi> filtered = List.from(_allTransaksi);

    // Filter by search text
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((t) {
        return t.kategori.toLowerCase().contains(query) ||
               (t.catatan?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // Filter by type
    if (_selectedTipe != null && _selectedTipe != 'all') {
      filtered = filtered.where((t) => t.tipe == _selectedTipe).toList();
    }

    // Filter by category
    if (_selectedKategori != null) {
      filtered = filtered.where((t) => t.kategori == _selectedKategori).toList();
    }

    // Filter by date range
    if (_selectedDateRange != null) {
      filtered = filtered.where((t) {
        return t.tanggal.isAfter(_selectedDateRange!.start.subtract(const Duration(days: 1))) &&
               t.tanggal.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    setState(() {
      _filteredTransaksi = filtered;
    });
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        String? tempTipe = _selectedTipe;
        String? tempKategori = _selectedKategori;
        DateTimeRange? tempDateRange = _selectedDateRange;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Filter Transaksi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Tipe Filter
                  const Text(
                    'Tipe Transaksi',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _filterChip(
                        'Semua',
                        tempTipe == 'all',
                        () => setModalState(() => tempTipe = 'all'),
                      ),
                      _filterChip(
                        'Pemasukan',
                        tempTipe == 'pemasukan',
                        () => setModalState(() => tempTipe = 'pemasukan'),
                      ),
                      _filterChip(
                        'Pengeluaran',
                        tempTipe == 'pengeluaran',
                        () => setModalState(() => tempTipe = 'pengeluaran'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Kategori Filter
                  const Text(
                    'Kategori',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: tempKategori,
                    decoration: InputDecoration(
                      hintText: 'Semua Kategori',
                      prefixIcon: const Icon(Icons.category_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Semua Kategori'),
                      ),
                      ..._allKategori.map((kategori) {
                        return DropdownMenuItem(
                          value: kategori,
                          child: Text(kategori),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setModalState(() => tempKategori = value);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date Range
                  const Text(
                    'Rentang Tanggal',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(
                                primary: Colors.cyan[400]!,
                                onPrimary: Colors.white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setModalState(() => tempDateRange = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.date_range, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              tempDateRange == null
                                  ? 'Pilih Rentang Tanggal'
                                  : '${DateFormat('dd MMM yy').format(tempDateRange!.start)} - ${DateFormat('dd MMM yy').format(tempDateRange!.end)}',
                              style: TextStyle(
                                color: tempDateRange == null 
                                    ? Colors.grey[600] 
                                    : Colors.black,
                              ),
                            ),
                          ),
                          if (tempDateRange != null)
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () {
                                setModalState(() => tempDateRange = null);
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _selectedTipe = 'all';
                              _selectedKategori = null;
                              _selectedDateRange = null;
                              _applyFilters();
                            });
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _selectedTipe = tempTipe;
                              _selectedKategori = tempKategori;
                              _selectedDateRange = tempDateRange;
                              _applyFilters();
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
                            'Terapkan Filter',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: Colors.cyan[400],
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
    );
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
    final totalAmount = _filteredTransaksi.fold<double>(
      0,
      (sum, t) => sum + (t.tipe == 'pemasukan' ? t.jumlah : -t.jumlah),
    );

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Semua Transaksi',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: _selectedKategori != null || 
                     _selectedDateRange != null || 
                     _selectedTipe != 'all'
                  ? Colors.cyan[700]
                  : Colors.black,
            ),
            onPressed: _showFilterModal,
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari transaksi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ),

          // Active Filters
          if (_selectedKategori != null || 
              _selectedDateRange != null || 
              _selectedTipe != 'all')
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_selectedTipe != 'all')
                    Chip(
                      label: Text(_selectedTipe == 'pemasukan' 
                          ? 'Pemasukan' 
                          : 'Pengeluaran'),
                      onDeleted: () {
                        setState(() {
                          _selectedTipe = 'all';
                          _applyFilters();
                        });
                      },
                      backgroundColor: Colors.cyan[50],
                    ),
                  if (_selectedKategori != null)
                    Chip(
                      label: Text(_selectedKategori!),
                      onDeleted: () {
                        setState(() {
                          _selectedKategori = null;
                          _applyFilters();
                        });
                      },
                      backgroundColor: Colors.cyan[50],
                    ),
                  if (_selectedDateRange != null)
                    Chip(
                      label: Text(
                        '${DateFormat('dd MMM').format(_selectedDateRange!.start)} - ${DateFormat('dd MMM').format(_selectedDateRange!.end)}',
                      ),
                      onDeleted: () {
                        setState(() {
                          _selectedDateRange = null;
                          _applyFilters();
                        });
                      },
                      backgroundColor: Colors.cyan[50],
                    ),
                ],
              ),
            ),

          // Summary
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredTransaksi.length} Transaksi',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  currencyFormatter.format(totalAmount),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: totalAmount >= 0 ? Colors.green[700] : Colors.red[700],
                  ),
                ),
              ],
            ),
          ),

          // Transaction List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredTransaksi.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredTransaksi.length,
                          itemBuilder: (context, index) {
                            final transaksi = _filteredTransaksi[index];
                            return _buildTransactionItem(transaksi);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Transaksi tidak ditemukan',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coba ubah filter atau kata kunci pencarian',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Transaksi transaksi) {
    final isIncome = transaksi.tipe == 'pemasukan';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditTransactionScreen(transaksi: transaksi),
            ),
          );
          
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
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getRelativeDate(transaksi.tanggal),
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
            if (transaksi.catatan != null && transaksi.catatan!.isNotEmpty)
              Text(
                transaksi.catatan!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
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
}