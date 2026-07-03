import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/app_tokens.dart';
import '../view_models/auth_view_model.dart';
import '../widgets/glass_card.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _signInEmailController = TextEditingController();
  final _signInPasswordController = TextEditingController();
  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();
  bool _obscureSignIn = true;
  bool _obscureRegister = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final authViewModel = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final content = SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(24, 0, 24, MediaQuery.of(context).padding.bottom + 90),
              child: Column(
                children: [
                  SizedBox(height: AppTokens.space32),
                  _buildHeader(cs),
                  SizedBox(height: AppTokens.space24),
                  _buildTabBar(cs, authViewModel),
                  SizedBox(height: AppTokens.space24),
                  SizedBox(
                    height: 400,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildSignInForm(cs, authViewModel),
                        _buildRegisterForm(cs, authViewModel),
                      ],
                    ),
                  ),
                  SizedBox(height: AppTokens.space16),
                  _buildGoogleButton(cs, authViewModel),
                  SizedBox(height: AppTokens.space12),
                  _buildGuestButton(cs),
                  SizedBox(height: AppTokens.space32),
                ],
              ),
            );

            if (constraints.maxWidth > 600) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: content,
                ),
              );
            }
            return content;
          },
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme cs) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [cs.primary, cs.primary.withValues(alpha: 0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.play_circle_filled, color: Colors.white, size: 36),
        ),
        const SizedBox(height: 16),
        Text(
          'Raham TV',
          style: GoogleFonts.montserrat(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: cs.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Assalamu Alaikum',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(ColorScheme cs, AuthViewModel authViewModel) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: cs.primary,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: cs.onSurfaceVariant,
        labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
        unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 14),
        tabs: const [
          Tab(text: 'Sign In'),
          Tab(text: 'Register'),
        ],
      ),
    );
  }

  Widget _buildSignInForm(ColorScheme cs, AuthViewModel authViewModel) {
    return Form(
      child: GlassCard(
        padding: const EdgeInsets.all(AppTokens.space20),
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
        child: Column(
          children: [
          _buildTextField(
            controller: _signInEmailController,
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: AppTokens.space16),
          _buildTextField(
            controller: _signInPasswordController,
            label: 'Password',
            icon: Icons.lock_outline,
            obscure: _obscureSignIn,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureSignIn ? Icons.visibility_off : Icons.visibility,
                color: cs.onSurfaceVariant,
                size: 20,
              ),
              onPressed: () => setState(() => _obscureSignIn = !_obscureSignIn),
            ),
          ),
          SizedBox(height: AppTokens.space8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: Text(
                'Forgot Password?',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: cs.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(height: AppTokens.space8),
          if (authViewModel.error != null)
            Container(
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(
                color: cs.errorContainer,
                borderRadius: const BorderRadius.all(Radius.circular(AppTokens.space8)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: cs.error, size: 18),
                  SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      authViewModel.error!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: cs.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: AppTokens.space16),
          _buildPrimaryButton(
            label: 'Sign In',
            isLoading: authViewModel.isLoading,
            onPressed: () async {
              final email = _signInEmailController.text.trim();
              final password = _signInPasswordController.text;
              if (email.isEmpty || password.isEmpty) return;
              final success = await authViewModel.signInWithEmail(email, password);
              if (success && mounted) {
                context.go('/home');
              }
            },
          ),
        ],
      ),
        ),
    );
  }

  Widget _buildRegisterForm(ColorScheme cs, AuthViewModel authViewModel) {
    return Form(
      child: GlassCard(
        padding: const EdgeInsets.all(AppTokens.space20),
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
        child: Column(
          children: [
          _buildTextField(
            controller: _registerNameController,
            label: 'Full Name',
            icon: Icons.person_outline,
          ),
          SizedBox(height: AppTokens.space16),
          _buildTextField(
            controller: _registerEmailController,
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: AppTokens.space16),
          _buildTextField(
            controller: _registerPasswordController,
            label: 'Password',
            icon: Icons.lock_outline,
            obscure: _obscureRegister,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureRegister ? Icons.visibility_off : Icons.visibility,
                color: cs.onSurfaceVariant,
                size: 20,
              ),
              onPressed: () => setState(() => _obscureRegister = !_obscureRegister),
            ),
          ),
          SizedBox(height: AppTokens.space16),
          _buildTextField(
            controller: _registerConfirmPasswordController,
            label: 'Confirm Password',
            icon: Icons.lock_outline,
            obscure: _obscureConfirm,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                color: cs.onSurfaceVariant,
                size: 20,
              ),
              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
          SizedBox(height: AppTokens.space16),
          if (authViewModel.error != null)
            Container(
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(
                color: cs.errorContainer,
                borderRadius: const BorderRadius.all(Radius.circular(AppTokens.space8)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: cs.error, size: 18),
                  SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      authViewModel.error!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: cs.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: AppTokens.space12),
          _buildPrimaryButton(
            label: 'Create Account',
            isLoading: authViewModel.isLoading,
            onPressed: () async {
              final name = _registerNameController.text.trim();
              final email = _registerEmailController.text.trim();
              final password = _registerPasswordController.text;
              final confirm = _registerConfirmPasswordController.text;
              if (name.isEmpty || email.isEmpty || password.isEmpty) return;
              if (password != confirm) return;
              if (password.length < 6) return;
              final success = await authViewModel.registerWithEmail(name, email, password);
              if (success && mounted) {
                context.go('/home');
              }
            },
          ),
        ],
      ),
        ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: GoogleFonts.inter(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(fontSize: 14),
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.15),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
      ),
    );
  }

  Widget _buildGoogleButton(ColorScheme cs, AuthViewModel authViewModel) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: authViewModel.isLoading
            ? null
            : () async {
                final success = await authViewModel.signInWithGoogle();
                if (success && mounted) {
                  context.go('/home');
                }
              },
        icon: Image.network(
          'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
          width: 20,
          height: 20,
          errorBuilder: (_, _, _) => Icon(Icons.g_mobiledata, color: cs.onSurface, size: 24),
        ),
        label: Text(
          'Continue with Google',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: cs.outline.withValues(alpha: 0.3)),
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestButton(ColorScheme cs) {
    return TextButton(
      onPressed: () => context.go('/home'),
      child: Text(
        'Continue as Guest',
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}
