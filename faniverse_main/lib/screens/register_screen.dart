import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_colors.dart';
import '../services/auth_service.dart';
import '../services/onboarding_preferences.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onRegisterSuccess;
  final VoidCallback onGoToLogin;

  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    required this.onGoToLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // As in login_screen: errors go out as a snackbar, so there is no error field
  // to hold them.

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    // Clear previous error
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check password match
    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorSnackBar(AppStrings.passwordMismatch);
      return;
    }

    setState(() => _isLoading = true);

    final result = await _authService.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (result.isSuccess && mounted) {
      await Preferences.clearAll();
      widget.onRegisterSuccess();
    } else if (mounted) {
      _showErrorSnackBar(result.error ?? AppStrings.errorOccurred);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            // Stacked photos background
            Positioned.fill(
              child: _StackedPhotosBackground(),
            ),
            // Full-page black overlay
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
              ),
            ),
            // Form content
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Logo/Icon
                        const Icon(
                          Icons.festival_rounded,
                          size: 80,
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 24),
                        
                        // Title
                        Text(
                          AppStrings.createAccount,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        
                        // Subtitle
                        Text(
                          AppStrings.registerSubtitle,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 48),

                        // Name Field
                        TextFormField(
                          controller: _nameController,
                          keyboardType: TextInputType.name,
                          textCapitalization: TextCapitalization.words,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration(
                            hintText: AppStrings.nameHint,
                            labelText: AppStrings.name,
                            icon: Icons.person_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your name';
                            }
                            if (value.trim().length < 2) {
                              return 'Name must be at least 2 characters';
                            }
                            return null;
                          },
                          enabled: !_isLoading,
                        ),
                        const SizedBox(height: 16),

                        // Email Field
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration(
                            hintText: AppStrings.emailHint,
                            labelText: AppStrings.email,
                            icon: Icons.email_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your email';
                            }
                            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!emailRegex.hasMatch(value.trim())) {
                              return AppStrings.invalidEmail;
                            }
                            return null;
                          },
                          enabled: !_isLoading,
                        ),
                        const SizedBox(height: 16),

                        // Password Field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration(
                            hintText: AppStrings.passwordHint,
                            labelText: AppStrings.password,
                            icon: Icons.lock_outlined,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Colors.white.withOpacity(0.7),
                              ),
                              onPressed: () {
                                setState(() => _obscurePassword = !_obscurePassword);
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            if (value.length < 6) {
                              return AppStrings.weakPassword;
                            }
                            return null;
                          },
                          enabled: !_isLoading,
                        ),
                        const SizedBox(height: 16),

                        // Confirm Password Field
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration(
                            hintText: AppStrings.confirmPasswordHint,
                            labelText: AppStrings.confirmPassword,
                            icon: Icons.lock_outlined,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Colors.white.withOpacity(0.7),
                              ),
                              onPressed: () {
                                setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            }
                            return null;
                          },
                          enabled: !_isLoading,
                        ),
                        const SizedBox(height: 24),

                        // Register Button
                        ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text(
                                  AppStrings.register,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                              ),
                        ),
                        const SizedBox(height: 24),

                        // Divider
                        Row(
                          children: [
                            Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'OR',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.6),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Login Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppStrings.alreadyHaveAccount,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                            TextButton(
                              onPressed: _isLoading ? null : widget.onGoToLogin,
                              child: Text(
                                AppStrings.loginNow,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    required String labelText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      labelText: labelText,
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
      prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.7)),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withOpacity(0.1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}

class _PhotoData {
  final ImageProvider provider;
  final String fileName;
  final String fallbackAsset;

  const _PhotoData({
    required this.provider,
    required this.fileName,
    required this.fallbackAsset,
  });
}

/// Stacked photos background for login/signup screens (no white outline)
class _StackedPhotosBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const allFileNames = [
      'bg_1.png',
      'bg_2.png',
      'bg_3.jpg',
      'bg_4.png',
      'bg_5.png',
      'bg_6.jpg',
      'bg_7.png',
    ];

    final photos = <_PhotoData>[];
    for (var i = 0; i < allFileNames.length; i++) {
      final fileName = allFileNames[i];
      ImageProvider provider;

      if (kIsWeb) {
        provider = NetworkImage('/bg/$fileName');
      } else {
        provider = AssetImage('assets/onboarding/$fileName');
      }

      photos.add(_PhotoData(
        provider: provider,
        fileName: fileName,
        fallbackAsset: 'assets/onboarding/$fileName',
      ));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        final cardConfigs = [
          _CardConfig(
            offset: Offset(-w * 0.30, -h * 0.32),
            angle: -0.18,
            width: w * 0.62,
            height: h * 0.44,
            elevation: 4,
          ),
          _CardConfig(
            offset: Offset(w * 0.30, -h * 0.32),
            angle: 0.20,
            width: w * 0.62,
            height: h * 0.44,
            elevation: 5,
          ),
          _CardConfig(
            offset: Offset(-w * 0.32, 0),
            angle: 0.12,
            width: w * 0.62,
            height: h * 0.44,
            elevation: 6,
          ),
          _CardConfig(
            offset: Offset(w * 0.32, 0),
            angle: -0.14,
            width: w * 0.62,
            height: h * 0.44,
            elevation: 7,
          ),
          _CardConfig(
            offset: Offset(-w * 0.28, h * 0.32),
            angle: -0.10,
            width: w * 0.64,
            height: h * 0.46,
            elevation: 8,
          ),
          _CardConfig(
            offset: Offset(w * 0.28, h * 0.32),
            angle: 0.14,
            width: w * 0.64,
            height: h * 0.46,
            elevation: 9,
          ),
          _CardConfig(
            offset: const Offset(0, 0),
            angle: -0.02,
            width: w * 0.58,
            height: h * 0.40,
            elevation: 14,
          ),
        ];

        return SizedBox(
          width: w,
          height: h,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < photos.length && i < cardConfigs.length; i++)
                _PhotoCard(
                  photo: photos[i],
                  config: cardConfigs[i],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CardConfig {
  final Offset offset;
  final double angle;
  final double width;
  final double height;
  final double elevation;

  const _CardConfig({
    required this.offset,
    required this.angle,
    required this.width,
    required this.height,
    required this.elevation,
  });
}

class _PhotoCard extends StatelessWidget {
  final _PhotoData photo;
  final _CardConfig config;

  const _PhotoCard({
    required this.photo,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: config.offset,
      child: Transform.rotate(
        angle: config.angle,
        child: Container(
          width: config.width,
          height: config.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.52),
                blurRadius: config.elevation * 1.8,
                spreadRadius: 1.2,
                offset: Offset(0, config.elevation * 0.8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image(
              image: photo.provider,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Image.asset(
                photo.fallbackAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.network(
                  '/bg/${photo.fileName}',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF2A2348), Color(0xFF1A142E)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}