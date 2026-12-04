import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Map<String, dynamic> _getUserData(dynamic user) {
    if (user is! Map) return {};

    Map<String, dynamic> data = Map<String, dynamic>.from(user);

    for (int i = 0; i < 3; i++) {
      if (data['user'] is Map) {
        data = Map<String, dynamic>.from(data['user']);
      } else if (data['data'] is Map) {
        data = Map<String, dynamic>.from(data['data']);
      } else {
        break;
      }
    }

    return data;
  }

  String _getValue(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return '-';
    }

    return value.toString();
  }

  Future<void> _openEditProfile(
    BuildContext context,
    Map<String, dynamic> user,
  ) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          name: _getValue(user['name']) == '-'
              ? ''
              : user['name'].toString(),
          email: _getValue(user['email']) == '-'
              ? ''
              : user['email'].toString(),
          phone: _getValue(user['phone']) == '-'
              ? ''
              : user['phone'].toString(),
          address: _getValue(user['address']) == '-'
              ? ''
              : user['address'].toString(),
        ),
      ),
    );

    if (result == true && context.mounted) {
      await context.read<AuthProvider>().getProfile();
    }
  }

  // LOGOUT
  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Keluar dari akun?'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun LapakUMKM?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();

    if (!context.mounted) return;

    // Hapus seluruh halaman sebelumnya dan buka LoginScreen.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = _getUserData(authProvider.user);

        final name = _getValue(user['name']);
        final email = _getValue(user['email']);
        final phone = _getValue(user['phone']);
        final address = _getValue(user['address']);
        final role = _getValue(user['role']);

        return Scaffold(
          backgroundColor: const Color(0xFFF7F9F7),
          body: SafeArea(
            child: RefreshIndicator(
              color: const Color(0xFF087F5B),
              onRefresh: authProvider.getProfile,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  _buildHeader(context),

                  const SizedBox(height: 24),

                  _buildProfileCard(
                    name: name,
                    email: email,
                    role: role,
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: () => _openEditProfile(context, user),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text(
                          'Edit Profil',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF087F5B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Akun',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF183B32),
                          ),
                        ),

                        const SizedBox(height: 14),

                        _buildInfoCard(
                          icon: Icons.person_outline,
                          title: 'Nama Lengkap',
                          value: name,
                        ),

                        _buildInfoCard(
                          icon: Icons.email_outlined,
                          title: 'Email',
                          value: email,
                        ),

                        _buildInfoCard(
                          icon: Icons.phone_outlined,
                          title: 'Nomor Telepon',
                          value: phone,
                        ),

                        _buildInfoCard(
                          icon: Icons.location_on_outlined,
                          title: 'Alamat',
                          value: address,
                        ),

                        _buildInfoCard(
                          icon: Icons.badge_outlined,
                          title: 'Tipe Akun',
                          value: role,
                        ),

                        const SizedBox(height: 28),

                        const Text(
                          'Pengaturan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF183B32),
                          ),
                        ),

                        const SizedBox(height: 14),

                        _buildSettingItem(
                          icon: Icons.help_outline,
                          title: 'Pusat Bantuan',
                          subtitle:
                              'Informasi dan bantuan penggunaan aplikasi',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Fitur Pusat Bantuan belum tersedia.',
                                ),
                              ),
                            );
                          },
                        ),

                        _buildSettingItem(
                          icon: Icons.info_outline,
                          title: 'Tentang LapakUMKM',
                          subtitle: 'Informasi mengenai aplikasi',
                          onTap: () {
                            showAboutDialog(
                              context: context,
                              applicationName: 'LapakUMKM',
                              applicationVersion: '1.0.0',
                              applicationLegalese:
                                  'Marketplace untuk mendukung UMKM Indonesia.',
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: () => _logout(context),
                            icon: const Icon(Icons.logout),
                            label: const Text(
                              'Keluar dari Akun',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(
                                color: Colors.red,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 34),
      decoration: const BoxDecoration(
        color: Color(0xFF087F5B),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.account_circle_outlined,
            color: Colors.white,
            size: 30,
          ),
          SizedBox(width: 12),
          Text(
            'Profil Saya',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard({
    required String name,
    required String email,
    required String role,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: const Color(0xFFE2F3EC),
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
              Icons.person,
              color: Color(0xFF087F5B),
              size: 48,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF183B32),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0D8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              role.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFB96B00),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE2F3EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF087F5B),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF183B32),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        leading: Icon(
          icon,
          color: const Color(0xFF087F5B),
          size: 25,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF183B32),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 11),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.black45,
        ),
      ),
    );
  }
}