import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/saldo.dart';
import '../services/api_service.dart';
import '../providers/user_provider.dart';

class ManageWalletsScreen extends StatefulWidget {
  const ManageWalletsScreen({super.key});

  @override
  State<ManageWalletsScreen> createState() => _ManageWalletsScreenState();
}

class _ManageWalletsScreenState extends State<ManageWalletsScreen> {
  List<Saldo> _walletList = [];
  bool _isLoading = true;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadWallets();
  }

  Future<void> _loadWallets() async {
    setState(() => _isLoading = true);

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final userId = userProvider.user?.id;

    if (userId != null) {
      final wallets = await ApiService.getSaldo(userId);
      setState(() {
        _walletList = wallets;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _showAddWalletModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddEditWalletModal(
        onSave: (nama, icon, color) async {
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          final userId = userProvider.user?.id;

          if (userId != null) {
            final result = await ApiService.addWallet(userId, nama, icon, color);
            
            if (!mounted) return;

            if (result['success']) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Wallet berhasil ditambahkan'),
                  backgroundColor: Colors.green,
                ),
              );
              _loadWallets();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(result['message'] ?? 'Gagal menambahkan wallet'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
  }

  void _showEditWalletModal(Saldo wallet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddEditWalletModal(
        wallet: wallet,
        onSave: (nama, icon, color) async {
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          final userId = userProvider.user?.id;

          if (userId != null) {
            final result = await ApiService.updateWallet(
              wallet.id,
              userId,
              nama,
              icon,
              color,
            );
            
            if (!mounted) return;

            if (result['success']) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Wallet berhasil diupdate'),
                  backgroundColor: Colors.green,
                ),
              );
              _loadWallets();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(result['message'] ?? 'Gagal mengupdate wallet'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
  }

  Future<void> _deleteWallet(Saldo wallet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Hapus Wallet'),
        content: Text(
          'Apakah Anda yakin ingin menghapus wallet "${wallet.namaAkun}"?\n\n'
          'Wallet dengan transaksi tidak bisa dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final userId = userProvider.user?.id;

      if (userId != null) {
        final result = await ApiService.deleteWallet(wallet.id, userId);
        
        if (!mounted) return;

        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Wallet berhasil dihapus'),
              backgroundColor: Colors.orange,
            ),
          );
          _loadWallets();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Gagal menghapus wallet'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSaldo = _walletList.fold<double>(
      0,
      (sum, wallet) => sum + wallet.jumlah,
    );

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Kelola Wallet',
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
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Total Saldo
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    children: [
                      Text(
                        'Total Saldo',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currencyFormatter.format(totalSaldo),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_walletList.length} Wallet',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                // Wallet List
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadWallets,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _walletList.length,
                      itemBuilder: (context, index) {
                        final wallet = _walletList[index];
                        return _buildWalletCard(wallet);
                      },
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddWalletModal,
        backgroundColor: Colors.cyan[400],
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Tambah Wallet',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildWalletCard(Saldo wallet) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _getWalletColor(wallet.color).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _getWalletIcon(wallet.icon),
            color: _getWalletColor(wallet.color),
            size: 24,
          ),
        ),
        title: Text(
          wallet.namaAkun,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          currencyFormatter.format(wallet.jumlah),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 20),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Hapus', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              _showEditWalletModal(wallet);
            } else if (value == 'delete') {
              _deleteWallet(wallet);
            }
          },
        ),
      ),
    );
  }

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
}

// Add/Edit Wallet Modal
class _AddEditWalletModal extends StatefulWidget {
  final Saldo? wallet;
  final Function(String nama, String icon, String color) onSave;

  const _AddEditWalletModal({
    this.wallet,
    required this.onSave,
  });

  @override
  State<_AddEditWalletModal> createState() => _AddEditWalletModalState();
}

class _AddEditWalletModalState extends State<_AddEditWalletModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  String _selectedIcon = 'wallet';
  String _selectedColor = 'blue';

  final Map<String, IconData> _iconOptions = {
    'wallet': Icons.wallet,
    'payments': Icons.payments,
    'account_balance': Icons.account_balance,
    'account_balance_wallet': Icons.account_balance_wallet,
    'credit_card': Icons.credit_card,
    'savings': Icons.savings,
  };

  final Map<String, Color> _colorOptions = {
    'blue': Colors.blue,
    'green': Colors.green,
    'red': Colors.red,
    'orange': Colors.orange,
    'purple': Colors.purple,
    'cyan': Colors.cyan,
  };

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: widget.wallet?.namaAkun ?? '',
    );
    if (widget.wallet != null) {
      _selectedIcon = widget.wallet!.icon;
      _selectedColor = widget.wallet!.color;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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

              Text(
                widget.wallet == null ? 'Tambah Wallet' : 'Edit Wallet',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Nama Wallet
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(
                  labelText: 'Nama Wallet',
                  prefixIcon: const Icon(Icons.edit_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'e.g. BCA, E-Wallet, Tabungan',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama wallet tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Icon Selector
              const Text(
                'Pilih Icon',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _iconOptions.entries.map((entry) {
                  final isSelected = _selectedIcon == entry.key;
                  return InkWell(
                    onTap: () {
                      setState(() => _selectedIcon = entry.key);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.cyan[400]
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.cyan[700]!
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        entry.value,
                        color: isSelected ? Colors.white : Colors.grey[700],
                        size: 24,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Color Selector
              const Text(
                'Pilih Warna',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _colorOptions.entries.map((entry) {
                  final isSelected = _selectedColor == entry.key;
                  return InkWell(
                    onTap: () {
                      setState(() => _selectedColor = entry.key);
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: entry.value,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.black : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    widget.onSave(
                      _namaController.text,
                      _selectedIcon,
                      _selectedColor,
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan[400],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  widget.wallet == null ? 'Tambah Wallet' : 'Update Wallet',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}