import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'login_screen.dart';
import 'about_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Konfirmasi Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog

                // Logout
                await Provider.of<UserProvider>(
                  context,
                  listen: false,
                ).logout();

                // Navigate to login screen
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Keluar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Akun',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                'Versi Alpha 0.0.1',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          _buildProfileSection(user?.nama ?? 'User', user?.email ?? ''),
          const SizedBox(height: 16),
          _buildSettingsList(context),
        ],
      ),
    );
  }

  // Profile Section
  Widget _buildProfileSection(String nama, String email) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      child: Column(
        children: [
          // Avatar
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.cyan[400]!, width: 3),
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.cyan[100],
              child: Text(
                nama.isNotEmpty ? nama[0].toUpperCase() : 'U',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan[700],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Nama
          Text(
            nama,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),

          // Email
          Text(email, style: TextStyle(fontSize: 15, color: Colors.grey[600])),
          const SizedBox(height: 16),

          // Edit Profile Button (Optional - bisa diimplementasi nanti)
          OutlinedButton.icon(
            onPressed: () {
              // TODO: Implement edit profile
            },
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit Profil'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.cyan[700],
              side: BorderSide(color: Colors.cyan[400]!),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  // Settings List
  Widget _buildSettingsList(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section: Pengaturan Akun
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Pengaturan Akun',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          _settingItem(
            Icons.notifications_outlined,
            'Notifikasi',
            'Atur notifikasi aplikasi',
            () {
              // TODO: Implement notifications settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur notifikasi akan segera hadir'),
                ),
              );
            },
          ),
          _settingItem(
            Icons.security_outlined,
            'Keamanan',
            'Ubah kata sandi',
            () {
              // TODO: Implement change password
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur ubah password akan segera hadir'),
                ),
              );
            },
          ),
          _settingItem(
            Icons.privacy_tip_outlined,
            'Privasi',
            'Pengaturan privasi data',
            () {
              // TODO: Implement privacy settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur privasi akan segera hadir'),
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Section: Lainnya
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Lainnya',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          _settingItem(
            Icons.help_outline,
            'Bantuan & Dukungan',
            'Pusat bantuan',
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur bantuan akan segera hadir'),
                ),
              );
            },
          ),
          _settingItem(
            Icons.info_outline,
            'Tentang Aplikasi',
            'Informasi versi dan pembuat',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
          _settingItem(
            Icons.star_outline,
            'Beri Rating',
            'Bantu kami dengan rating',
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Terima kasih atas dukungannya! ⭐'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Logout Button
          _settingItem(
            Icons.logout,
            'Keluar',
            'Logout dari aplikasi',
            () => _showLogoutDialog(context),
            isLogout: true,
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // Setting Item Template
  Widget _settingItem(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool isLogout = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isLogout ? Colors.red[50] : Colors.cyan[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: isLogout ? Colors.red[700] : Colors.cyan[700],
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout ? Colors.red[700] : Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isLogout ? Colors.red[400] : Colors.grey[400],
        ),
        onTap: onTap,
      ),
    );
  }
}
