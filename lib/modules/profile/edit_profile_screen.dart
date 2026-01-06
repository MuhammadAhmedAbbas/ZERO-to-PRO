import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'profile_model.dart';
import 'profile_service.dart';

class EditProfileScreen extends StatefulWidget {
  final ProfileModel? user;

  const EditProfileScreen({super.key, this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _countryController;
  
  // Password fields
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  final ProfileService _profileService = ProfileService();
  bool _isLoading = false;
  bool _isPasswordSectionVisible = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user?.name ?? '');
    _emailController = TextEditingController(text: widget.user?.email ?? '');
    _phoneController = TextEditingController(text: widget.user?.phoneNumber ?? '');
    _countryController = TextEditingController(text: widget.user?.country ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // 1. Update Profile Information
        final profile = ProfileModel(
          id: widget.user?.id,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          country: _countryController.text.trim(),
          photo: widget.user?.photo,
          xp: widget.user?.xp ?? 0,
          level: widget.user?.level ?? 1,
        );

        await _profileService.updateUser(profile);

        // 2. Update Password if provided
        if (_isPasswordSectionVisible && _passwordController.text.isNotEmpty) {
           if (_passwordController.text != _confirmPasswordController.text) {
             throw Exception("Passwords do not match");
           }
           await _profileService.changePassword(_passwordController.text);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Profile Updated Successfully', style: GoogleFonts.montserrat()),
              backgroundColor: Colors.greenAccent.withOpacity(0.8),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e', style: GoogleFonts.openSans()),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Modern Tech Theme Colors
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final bgColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor.withOpacity(isDarkMode ? 0.05 : 0.8);
    final accentColor = theme.primaryColor;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'EDIT PROFILE',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: accentColor,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: accentColor),
      ),
      body: Stack(
        children: [
          // Background Elements
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [accentColor.withOpacity(0.1), Colors.transparent],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Profile Avatar with Glow
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.black,
                        backgroundImage: widget.user?.photo != null 
                            ? NetworkImage(widget.user!.photo!) 
                            : null,
                        child: widget.user?.photo == null 
                            ? Icon(Icons.person, size: 50, color: accentColor) 
                            : null,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Glass Card for Info
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: accentColor.withOpacity(0.2)),
                            boxShadow: isDarkMode ? [] : [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                            ],
                          ),
                          child: Column(
                            children: [
                              _buildTechTextField(
                                controller: _nameController,
                                label: 'CODENAME (NAME)',
                                icon: Icons.person_outline,
                                accentColor: accentColor,
                              ),
                              const SizedBox(height: 15),
                              _buildTechTextField(
                                controller: _emailController,
                                label: 'COMM LINK (EMAIL)',
                                icon: Icons.email_outlined,
                                accentColor: accentColor,
                                readOnly: true, // Usually email is immutable or requires re-auth
                              ),
                              const SizedBox(height: 15),
                              _buildTechTextField(
                                controller: _phoneController,
                                label: 'FREQUENCY (PHONE)',
                                icon: Icons.phone_android_outlined,
                                accentColor: accentColor,
                              ),
                              const SizedBox(height: 15),
                              _buildTechTextField(
                                controller: _countryController,
                                label: 'BASE LOCATION (COUNTRY)',
                                icon: Icons.map_outlined,
                                accentColor: accentColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),

                    // Change Password Section (Collapsible)
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isPasswordSectionVisible = !_isPasswordSectionVisible;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: accentColor.withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'CHANGE PASSWORD',
                              style: GoogleFonts.montserrat(
                                color: textColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(
                              _isPasswordSectionVisible ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                              color: accentColor,
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (_isPasswordSectionVisible) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: accentColor.withOpacity(0.2)),
                            ),
                            child: Column(
                              children: [
                                _buildTechTextField(
                                  controller: _passwordController,
                                  label: 'NEW PASSWORD',
                                  icon: Icons.lock_outline,
                                  accentColor: accentColor,
                                  isPassword: true,
                                ),
                                const SizedBox(height: 15),
                                _buildTechTextField(
                                  controller: _confirmPasswordController,
                                  label: 'CONFIRM NEW PASSWORD',
                                  icon: Icons.lock,
                                  accentColor: accentColor,
                                  isPassword: true,
                                  validator: (val) {
                                    if (val != _passwordController.text) return 'Codes do not match';
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 30),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              side: const BorderSide(color: Colors.redAccent),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              'ABORT',
                              style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                colors: [accentColor, Colors.green.shade800],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accentColor.withOpacity(0.3),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _saveProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isLoading 
                                  ? const CircularProgressIndicator(color: Colors.black)
                                  : Text(
                                      'UPDATE SYSTEM',
                                      style: GoogleFonts.montserrat(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color accentColor,
    bool isPassword = false,
    bool readOnly = false,
    String? Function(String?)? validator,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      readOnly: readOnly,
      style: GoogleFonts.openSans(color: isDarkMode ? Colors.white : Colors.black87),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.montserrat(color: Colors.grey, fontSize: 12),
        prefixIcon: Icon(icon, color: accentColor),
        filled: true,
        fillColor: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.grey.withOpacity(0.1),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDarkMode ? Colors.grey.withOpacity(0.2) : Colors.grey.withOpacity(0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accentColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}
