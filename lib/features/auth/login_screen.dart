import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isLogin = true;
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() { _isLoading = true; });

    try {
      if (_isLogin) {
        await ref.read(authProvider.notifier).login(
              _emailController.text.trim(),
              _passwordController.text.trim(),
            );
      } else {
        await ref.read(authProvider.notifier).signUp(
              _emailController.text.trim(),
              _passwordController.text.trim(),
              _nameController.text.trim(),
            );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String message = 'An error occurred during authentication.';
        switch (e.code) {
          case 'invalid-email':
            message = 'The email address is improperly formatted.';
            break;
          case 'user-disabled':
            message = 'This user account has been disabled.';
            break;
          case 'user-not-found':
            message = 'No account found for that email address.';
            break;
          case 'wrong-password':
          case 'invalid-credential':
            message = 'Incorrect email or password. Please try again.';
            break;
          case 'email-already-in-use':
            message = 'An account already exists for that email address.';
            break;
          case 'weak-password':
            message = 'The password is too weak. Please use a stronger password.';
            break;
          default:
            message = e.message ?? message;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: AppTheme.accentColor, behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An unexpected error occurred. Please check your connection and try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          height: 1.sh,
          padding: EdgeInsets.all(24.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Icon(Icons.account_balance_wallet_rounded,
                  size: 64.sp, color: AppTheme.primaryColor)
                  .animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                SizedBox(height: 24.h),
                Text(
                  _isLogin ? 'Welcome Back' : 'Create Account',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getBodyColor(context),
                  ),
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
                SizedBox(height: 8.h),
                Text(
                  _isLogin ? 'Log in to continue managing your finances.' : 'Join us to start mastering your money.',
                  style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 16.sp),
                ).animate().fadeIn(delay: 400.ms),
                SizedBox(height: 40.h),
                
                if (!_isLogin) ...[
                  _buildTextField(
                    controller: _nameController,
                    label: 'Full Name',
                    icon: Icons.person_outline_rounded,
                    validator: (val) => val == null || val.isEmpty ? 'Please enter your name' : null,
                  ).animate().fadeIn(delay: 500.ms),
                  SizedBox(height: 20.h),
                ],
                
                _buildTextField(
                  controller: _emailController,
                  label: 'Email Address',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) => val == null || !val.contains('@') ? 'Please enter a valid email' : null,
                ).animate().fadeIn(delay: 600.ms),
                
                SizedBox(height: 20.h),
                
                _buildTextField(
                  controller: _passwordController,
                  label: 'Password',
                  icon: Icons.lock_outline_rounded,
                  isPassword: true,
                  obscureText: !_isPasswordVisible,
                  validator: (val) => val == null || val.length < 6 ? 'Password must be at least 6 characters' : null,
                ).animate().fadeIn(delay: 700.ms),
                
                const Spacer(),
                
                SizedBox(
                  width: double.infinity,
                  height: 56.h,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                      elevation: 0,
                    ),
                    child: _isLoading 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(_isLogin ? 'Log In' : 'Sign Up', 
                            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
                  ),
                ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.1),
                
                SizedBox(height: 16.h),
                
                Center(
                  child: TextButton(
                    onPressed: () => setState(() { _isLogin = !_isLogin; }),
                    child: Text(
                      _isLogin ? 'Don\'t have an account? Sign Up' : 'Already have an account? Log In',
                      style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600, fontSize: 14.sp),
                    ),
                  ),
                ).animate().fadeIn(delay: 1000.ms),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      obscureText: obscureText,
      style: TextStyle(fontSize: 16.sp),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 14.sp),
        prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 20.sp),
        suffixIcon: isPassword 
            ? IconButton(
                icon: Icon(_isPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: AppTheme.primaryColor, size: 20.sp),
                onPressed: () => setState(() { _isPasswordVisible = !_isPasswordVisible; }),
              )
            : null,
        filled: true,
        fillColor: AppTheme.primaryColor.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide.none,
        ),
        floatingLabelStyle: const TextStyle(color: AppTheme.primaryColor),
      ),
    );
  }
}
