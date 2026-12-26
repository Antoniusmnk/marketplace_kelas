import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_config.dart';
import '../../services/nexa_api_service.dart';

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

  bool _isEditing = false;
  bool _isSaving = false;
  late String _savedName;
  late String _savedPhone;
  late String _savedEmail;

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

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

    _nameController = TextEditingController(text: _savedName);
    _phoneController = TextEditingController(text: _savedPhone);
    _emailController = TextEditingController(text: _savedEmail);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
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

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    final newName = _nameController.text.trim();
    final newPhone = _phoneController.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nama lengkap tidak boleh kosong.',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    await NexaApiService.updateProfile(name: newName, phone: newPhone);
    if (!mounted) return;

    setState(() {
      _savedName = newName;
      _savedPhone = newPhone;
      _isEditing = false;
      _isSaving = false;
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
                      if (_isEditing) {
                        setState(() {
                          _nameController.text = _savedName;
                          _phoneController.text = _savedPhone;
                          _isEditing = false;
                        });
                      } else {
                        Navigator.pop(context, {
                          'name': _savedName,
                          'phone': _savedPhone,
                        });
                      }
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
                    // Avatar Inisial Blush, Nama & Badge Pelajar
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: const BoxDecoration(
                              color: _blushBg,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _initials(_savedName),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: primaryColor,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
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
                            controller: _nameController,
                            isEditable: true,
                          ),
                          const Divider(
                            height: 24,
                            thickness: 1,
                            color: _dividerColor,
                          ),
                          _buildCardRow(
                            label: 'No. HP',
                            controller: _phoneController,
                            isEditable: true,
                            keyboardType: TextInputType.phone,
                          ),
                          const Divider(
                            height: 24,
                            thickness: 1,
                            color: _dividerColor,
                          ),
                          _buildCardRow(
                            label: 'Email',
                            controller: _emailController,
                            isEditable: false,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Tombol Aksi Bawah di atas Navbar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: _buildActionButtons(),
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
    required TextEditingController controller,
    bool isEditable = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final bool canEditThisField = _isEditing && isEditable;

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
        if (canEditThisField)
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: _textDark,
              fontFamily: 'Poppins',
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: primaryColor, width: 1.4),
              ),
            ),
          )
        else
          Text(
            controller.text.isEmpty ? '-' : controller.text,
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

  Widget _buildActionButtons() {
    if (!_isEditing) {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            setState(() {
              _nameController.text = _savedName;
              _phoneController.text = _savedPhone;
              _isEditing = true;
            });
          },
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
      );
    }

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: _isSaving
                  ? null
                  : () {
                      setState(() {
                        _nameController.text = _savedName;
                        _phoneController.text = _savedPhone;
                        _isEditing = false;
                      });
                    },
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: const BorderSide(color: primaryColor, width: 1.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Batal',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Simpan',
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
