import 'package:flutter/material.dart';

import '../../core/hci/skillher_hci.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_logo.dart';
import '../../widgets/skillher_scope.dart';

/// WF-02 Login Screen aligned with SkillHer_System_Design_Document.pdf
/// (Section 02 UC-01, Section 04 WF-02, and low-literacy Voice Guide HCI).
class LoginPage extends StatefulWidget {
  /// Creates the [LoginPage] screen.
  const LoginPage({
    super.key,
    this.onLoginSuccess,
    this.onCreateAccountTap,
  });

  /// Optional callback invoked after credentials pass validation and sign-in.
  final ValueChanged<String>? onLoginSuccess;

  /// Optional callback invoked when the user taps "Create Account" (WF-03).
  final VoidCallback? onCreateAccountTap;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static final RegExp _emailPattern =
      RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _showVoiceGuide = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Toggles the plain-language Voice Guide card (ready for `flutter_tts`).
  void _toggleVoiceGuide() {
    setState(() => _showVoiceGuide = !_showVoiceGuide);
    // TODO: Connect flutter_tts.speak(SkillHerStrings.loginVoiceHelp).
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  Future<void> _handleSignIn() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _isLoading) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      // Placeholder auth delay until Firebase Auth + Firestore are wired (UC-01):
      // 1. FirebaseAuth.instance.signInWithEmailAndPassword(...)
      // 2. Fetch users/{uid} document
      // 3. Reject suspended users (isActive == false)
      // 4. Save latest fcmToken to users/{uid}
      // 5. Route admin -> WF-14 Admin Console, others -> WF-04 Home Dashboard
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;

      final email = _emailController.text.trim();
      final appState = SkillHerScope.maybeOf(context);
      if (appState != null) {
        final error = appState.signInWithEmail(email);
        if (error != null) {
          _showFeedback(error);
          return;
        }
      }
      widget.onLoginSuccess?.call(email);
      if (!mounted) return;
      _showFeedback(
        'Signed in as $email. Connect Firebase Auth to route to Home or Admin.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _quickLogin(String email, String password) {
    if (_isLoading) return;
    _emailController.text = email;
    _passwordController.text = password;
    _handleSignIn();
  }

  void _handleGoogleSignIn() {
    if (_isLoading) return;
    _showFeedback(
      'Optional Google Sign-In can be linked via google_sign_in + Firebase Auth.',
    );
  }

  void _handleCreateAccount() {
    if (_isLoading) return;
    if (widget.onCreateAccountTap != null) {
      widget.onCreateAccountTap!();
      return;
    }
    _showFeedback(
      'Navigate to WF-03 Register & Role Selection (Female/Male + roles[]).',
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final email = await showDialog<String>(
      context: context,
      builder: (context) => _ForgotPasswordDialog(
        initialEmail: _emailController.text.trim(),
        emailValidator: _validateEmail,
      ),
    );

    if (!mounted || email == null) return;
    _showFeedback('Password reset flow requested for $email.');
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SkillHerTheme.cardRadius),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: SkillHerTheme.screenGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: SkillHerTheme.spacingMd,
                vertical: SkillHerTheme.spacingMd,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: SkillHerTheme.border, width: 1.2),
                    boxShadow: SkillHerTheme.elevatedShadow,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTopBar(context),
                        if (_showVoiceGuide) ...[
                          const SizedBox(height: 12),
                          SkillHerVoiceGuideCard(
                            message: SkillHerStrings.loginVoiceHelp,
                            onClose: () =>
                                setState(() => _showVoiceGuide = false),
                            accentColor: SkillHerTheme.teal,
                            backgroundColor: SkillHerTheme.infoSurface,
                          ),
                        ],
                        const SizedBox(height: 16),
                        _buildHeader(),
                        const SizedBox(height: 20),
                        const _FieldLabel('EMAIL ADDRESS'),
                        const SizedBox(height: SkillHerTheme.spacingSm),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: _validateEmail,
                          decoration: const InputDecoration(
                            hintText: 'ayesha.khan@email.com',
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              color: SkillHerTheme.indigo,
                            ),
                          ),
                        ),
                        const SizedBox(height: SkillHerTheme.spacingMd),
                        const _FieldLabel('PASSWORD'),
                        const SizedBox(height: SkillHerTheme.spacingSm),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          validator: _validatePassword,
                          onFieldSubmitted: (_) => _handleSignIn(),
                          decoration: InputDecoration(
                            hintText: 'Enter your password',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: SkillHerTheme.indigo,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: SkillHerTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed:
                                _isLoading ? null : _showForgotPasswordDialog,
                            style: TextButton.styleFrom(
                              foregroundColor: SkillHerTheme.teal,
                              minimumSize: const Size(48, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: SkillHerTheme.spacingSm,
                                vertical: 4,
                              ),
                            ),
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FilledButton.icon(
                          onPressed: _isLoading ? null : _handleSignIn,
                          style: FilledButton.styleFrom(
                            backgroundColor: SkillHerTheme.indigo,
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          icon: _isLoading
                              ? const SizedBox.shrink()
                              : const Icon(Icons.login_rounded, size: 19),
                          label: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Sign In'),
                        ),
                        const SizedBox(height: SkillHerTheme.spacingMd),
                        const _OrDivider(),
                        const SizedBox(height: SkillHerTheme.spacingMd),
                        OutlinedButton.icon(
                          onPressed: _isLoading ? null : _handleGoogleSignIn,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          icon: Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: SkillHerTheme.indigoTint,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'G',
                              style: TextStyle(
                                color: SkillHerTheme.indigo,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          label: const Text('Continue with Google (Opt.)'),
                        ),
                        const SizedBox(height: SkillHerTheme.spacingMd),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'New here? ',
                              style: TextStyle(
                                color: SkillHerTheme.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            TextButton(
                              onPressed:
                                  _isLoading ? null : _handleCreateAccount,
                              style: TextButton.styleFrom(
                                foregroundColor: SkillHerTheme.rose,
                                minimumSize: const Size(48, 44),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                tapTargetSize: MaterialTapTargetSize.padded,
                              ),
                              child: const Text(
                                'Create Account',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: SkillHerTheme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: SkillHerTheme.border),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'QUICK PORTAL SWITCH (TEAM & DEMO)',
                                style: TextStyle(
                                  color: SkillHerTheme.textSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                alignment: WrapAlignment.center,
                                children: [
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.work_outline_rounded,
                                      size: 15,
                                      color: SkillHerTheme.indigo,
                                    ),
                                    label: const Text(
                                      'Freelancer',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                    onPressed: _isLoading
                                        ? null
                                        : () => _quickLogin(
                                              'ayesha@skillher.pk',
                                              'secret123',
                                            ),
                                  ),
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.shopping_bag_outlined,
                                      size: 15,
                                      color: SkillHerTheme.teal,
                                    ),
                                    label: const Text(
                                      'Client',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                    onPressed: _isLoading
                                        ? null
                                        : () => _quickLogin(
                                              'usman@skillher.pk',
                                              'secret123',
                                            ),
                                  ),
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.admin_panel_settings_outlined,
                                      size: 15,
                                      color: SkillHerTheme.rose,
                                    ),
                                    label: const Text(
                                      'Team Admin',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                    onPressed: _isLoading
                                        ? null
                                        : () => _quickLogin(
                                              'admin@skillher.pk',
                                              'admin1234',
                                            ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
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

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Back',
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(44, 44),
          ),
          icon: const Icon(
            Icons.arrow_back,
            color: SkillHerTheme.navy,
          ),
        ),
        const Spacer(),
        SkillHerVoiceGuideButton(
          isUrdu: false,
          isActive: _showVoiceGuide,
          onTap: _toggleVoiceGuide,
          accentColor: SkillHerTheme.teal,
          surfaceColor: SkillHerTheme.infoSurface,
        ),
        const SizedBox(width: 6),
        const Flexible(
          child: Text(
            'Step 1 of 1',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: SkillHerTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return const Row(
      children: [
        SkillHerLogo(size: 48),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome Back',
                style: TextStyle(
                  color: SkillHerTheme.navy,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Sign in to continue to SkillHer',
                style: TextStyle(
                  color: SkillHerTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: SkillHerTheme.navy,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: SkillHerTheme.border)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'OR',
            style: TextStyle(
              color: SkillHerTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: SkillHerTheme.border)),
      ],
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({
    required this.initialEmail,
    required this.emailValidator,
  });

  final String initialEmail;
  final FormFieldValidator<String> emailValidator;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final GlobalKey<FormState> _dialogFormKey = GlobalKey<FormState>();
  late final TextEditingController _resetEmailController;

  @override
  void initState() {
    super.initState();
    _resetEmailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _resetEmailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_dialogFormKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_resetEmailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset Password'),
      content: Form(
        key: _dialogFormKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your registered email address to receive a reset link.',
              style: TextStyle(
                color: SkillHerTheme.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: SkillHerTheme.spacingMd),
            TextFormField(
              controller: _resetEmailController,
              keyboardType: TextInputType.emailAddress,
              validator: widget.emailValidator,
              decoration: const InputDecoration(
                hintText: 'ayesha.khan@email.com',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
          ),
          child: const Text('Send Link'),
        ),
      ],
    );
  }
}
