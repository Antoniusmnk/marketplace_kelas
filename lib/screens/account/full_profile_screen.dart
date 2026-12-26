import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_config.dart';
import 'edit_profile_screen.dart';

class FullProfileScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;
  final String initialName;
  final String initialPhone;
  final String initialEmail;
  final void Function(String name, String phone)? onProfileUpdated;

  const FullProfileScreen({
    super.key,
    this.onNavigateTab,
    this.initialName = 'Budiono Siregar',
    this.initialPhone = '0123456789',
    this.initialEmail = 'Budiono@gmail.com',
    this.onProfileUpdated,
  });

  @override
  State<FullProfileScreen> createState() => _FullProfileScreenState();
}

class _FullProfileScreenState extends State<FullProfileScreen> {
  static const Color primaryColor = Color(0xFF800E13);
  static const Color _pageBg = Color(0xFFF7F5F5);
  static const Color _blushBg = Color(0xFFFBEFEF);
  static const Color _textDark = Color(0xFF1F1F1F);
  static const Color _labelGrey = Color(0xFF757575);
  static const Color _dividerColor = Color(0xFFEEEEEE);

  late String _savedName;
  late String _savedPhone;
  late String _savedEmail;
  String? _avatarPath;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _savedName = widget.initialName.trim().isNotEmpty
        ? widget.initialName.trim()
        : (ApiConfig.userName.isNotEmpty
            ? ApiConfig.userName
            : 'Budiono Siregar');
    _savedPhone = widget.initialPhone.trim().isNotEmpty
        ? widget.initialPhone.trim()
        : (ApiConfig.userPhone.isNotEmpty
            ? ApiConfig.userPhone
            : '0123456789');
    _savedEmail = widget.initialEmail.trim().isNotEmpty
        ? widget.initialEmail.trim()
        : (ApiConfig.userEmail.isNotEmpty
            ? ApiConfig.userEmail
            : 'Budiono@gmail.com');
    _avatarPath =
        ApiConfig.userAvatarPath.isNotEmpty ? ApiConfig.userAvatarPath : null;
    _avatarUrl =
        ApiConfig.userAvatarUrl.isNotEmpty ? ApiConfig.userAvatarUrl : null;
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PL';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> _openEditProfile() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          initialName: _savedName,
          initialPhone: _savedPhone,
          initialEmail: _savedEmail,
          initialAvatarPath: _avatarPath,
          initialAvatarUrl: _avatarUrl,
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      _savedName = (result['name'] as String?) ?? _savedName;
      _savedPhone = (result['phone'] as String?) ?? _savedPhone;
      final newPath = result['avatarPath'] as String?;
      final newUrl = result['avatarUrl'] as String?;
      if (newPath != null && newPath.isNotEmpty) _avatarPath = newPath;
      if (newUrl != null && newUrl.isNotEmpty) _avatarUrl = newUrl;
    });

    widget.onProfileUpdated?.call(_savedName, _savedPhone);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Profil berhasil disimpan!',
          style: TextStyle(fontFamily: 'Poppins'),
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _buildProfileAvatar() {
    final hasFile =
        _avatarPath != null &&
        _avatarPath!.isNotEmpty &&
        File(_avatarPath!).existsSync();
    final hasUrl = _avatarUrl != null && _avatarUrl!.isNotEmpty;

    Widget fallback() => Center(
          child: Text(
            _initials(_savedName),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: primaryColor,
              fontFamily: 'Poppins',
            ),
          ),
        );

    return Container(
      width: 88,
      height: 88,
      decoration: const BoxDecoration(
        color: _blushBg,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasFile
          ? Image.file(
              File(_avatarPath!),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback(),
            )
          : hasUrl
              ? Image.network(
                  _avatarUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback(),
                )
              : fallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // 1. Header Marun Flat dengan Tombol Kembali & Judul
            Container(
              width: double.infinity,
              color: primaryColor,
              padding: EdgeInsets.fromLTRB(
                10,
                MediaQuery.of(context).padding.top + 12,
                20,
                16,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: () {
                      Navigator.pop(context, {
                        'name': _savedName,
                        'phone': _savedPhone,
                      });
                    },
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Profil Lengkap',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),

            // 2. Konten Profil yang Dapat Di-scroll
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Avatar Inisial/Foto, Nama & Badge Pelajar
                    Center(
                      child: Column(
                        children: [
                          _buildProfileAvatar(),
                          const SizedBox(height: 16),
                          Text(
                            _savedName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _blushBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Pelajar',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: primaryColor,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Kartu Info Putih dengan Divider Tipis
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCardRow(
                            label: 'Nama lengkap',
                            value: _savedName,
                          ),
                          const Divider(
                            height: 24,
                            thickness: 1,
                            color: _dividerColor,
                          ),
                          _buildCardRow(
                            label: 'No. HP',
                            value: _savedPhone,
                          ),
                          const Divider(
                            height: 24,
                            thickness: 1,
                            color: _dividerColor,
                          ),
                          _buildCardRow(
                            label: 'Email',
                            value: _savedEmail,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Tombol Edit Profil di atas Navbar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _openEditProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Edit Profil',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // 4. Bottom Navigation Bar yang Sudah Ada (Tab Akun Aktif)
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildCardRow({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: _labelGrey,
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.isEmpty ? '-' : value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: _textDark,
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }

  // --- Bottom Navigation Bar Terintegrasi (Tab Akun Aktif) ---
  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 4,
        onTap: (index) {
          if (index == 4) {
            Navigator.pop(context, {
              'name': _savedName,
              'phone': _savedPhone,
            });
          } else {
            Navigator.pop(context, {
              'name': _savedName,
              'phone': _savedPhone,
            });
            if (widget.onNavigateTab != null) {
              widget.onNavigateTab!(index);
            }
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.black87,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          fontFamily: 'Poppins',
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontFamily: 'Poppins',
        ),
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_home.png',
              width: 22,
              height: 22,
              color: Colors.black87,
            ),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_search.png',
              width: 22,
              height: 22,
              color: Colors.black87,
            ),
            label: 'Cari',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_course.png',
              width: 22,
              height: 22,
              color: Colors.black87,
            ),
            label: 'Kursus',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_cart.png',
              width: 22,
              height: 22,
              color: Colors.black87,
            ),
            label: 'Pembelian',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_profile.png',
              width: 22,
              height: 22,
              color: primaryColor,
            ),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
