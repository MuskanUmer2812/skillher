import 'package:flutter/material.dart';

import '../../../core/models/skillher_models.dart';
import '../../../widgets/skillher_scope.dart';
import '../../home/models/home_models.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../models/customer_models.dart';
import '../services/customer_controller.dart';
import '../widgets/customer_common_widgets.dart';

/// Screen 4: Customer Register & Login Screen (Male & Female supported).
/// Returns `true` via `Navigator.pop(true)` when a Customer authenticates
/// so callers return directly to the exact service or tab they came from.
class CustomerAuthScreen extends StatefulWidget {
  const CustomerAuthScreen({
    super.key,
    required this.controller,
    this.promptMessage,
    this.initialRegisterTab = true,
    this.onFreelancerOrAdminAuthenticated,
  });

  final CustomerController controller;
  final String? promptMessage;
  final bool initialRegisterTab;
  final VoidCallback? onFreelancerOrAdminAuthenticated;

  @override
  State<CustomerAuthScreen> createState() => _CustomerAuthScreenState();
}

class _CustomerAuthScreenState extends State<CustomerAuthScreen> {
  final _registerFormKey = GlobalKey<FormState>();
  final _loginFormKey = GlobalKey<FormState>();

  final _regNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();
  final _regConfirmPassCtrl = TextEditingController();

  final _loginEmailCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();

  late bool _isRegisterTab;
  String _selectedGender = 'Female';
  String _selectedCity = 'Lahore';
  bool _obscureRegPass = true;
  bool _obscureRegConfirm = true;
  bool _obscureLoginPass = true;
  bool _isSubmitting = false;

  static const List<String> _cities = <String>[
    'Lahore',
    'Islamabad',
    'Karachi',
    'Peshawar',
    'Bannu',
    'Multan',
  ];

  @override
  void initState() {
    super.initState();
    _isRegisterTab = widget.initialRegisterTab;
  }

  @override
  void dispose() {
    _regNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPassCtrl.dispose();
    _regConfirmPassCtrl.dispose();
    _loginEmailCtrl.dispose();
    _loginPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    if (!(_registerFormKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);

    final email = _regEmailCtrl.text.trim().toLowerCase();
    final fullName = _regNameCtrl.text.trim();
    final genderEnum =
        _selectedGender == 'Male' ? UserGender.male : UserGender.female;

    final appState = SkillHerScope.maybeOf(context);
    if (appState != null) {
      final err = appState.registerAccount(
        fullName: fullName,
        email: email,
        age: 22,
        gender: genderEnum,
        selectedRoles: const <SkillHerRole>[SkillHerRole.customer],
      );
      if (err != null) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        showCustomerSnackBar(context, message: err, isError: true);
        return;
      }
    }

    final session = CustomerUserSession(
      userId: 'cust_${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName,
      email: email,
      genderLabel: _selectedGender,
      city: _selectedCity,
    );
    widget.controller.setSession(session);

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    showCustomerSnackBar(
      context,
      message: 'Welcome $fullName! Customer account ready.',
    );
    Navigator.of(context).pop(true);
  }

  Future<void> _submitLogin() async {
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);

    final email = _loginEmailCtrl.text.trim().toLowerCase();
    final appState = SkillHerScope.maybeOf(context);

    if (appState != null) {
      final err = appState.signInWithEmail(email);
      if (err != null) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        showCustomerSnackBar(context, message: err, isError: true);
        return;
      }

      final signedUser = appState.currentUser;
      final isStaffOrProvider =
          signedUser.isAdmin || signedUser.isWomanProvider;
      if (isStaffOrProvider && widget.onFreelancerOrAdminAuthenticated != null) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        Navigator.of(context).pop(false);
        widget.onFreelancerOrAdminAuthenticated!();
        return;
      }

      widget.controller.setSession(
        CustomerUserSession(
          userId: signedUser.userId,
          fullName: signedUser.fullName,
          email: signedUser.email,
          genderLabel: signedUser.gender.label,
          city: signedUser.city,
        ),
      );
    } else {
      final nameGuess = email.split('@').first;
      final displayName = nameGuess.isEmpty
          ? 'Customer'
          : nameGuess[0].toUpperCase() + nameGuess.substring(1);
      widget.controller.setSession(
        CustomerUserSession(
          userId: 'cust_login_${email.hashCode.abs()}',
          fullName: displayName,
          email: email,
          genderLabel: _selectedGender,
          city: _selectedCity,
        ),
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    showCustomerSnackBar(
      context,
      message: 'Signed in successfully as ${widget.controller.session?.fullName ?? 'Customer'}.',
    );
    Navigator.of(context).pop(true);
  }

  void _fillDemoCustomer({
    required String name,
    required String email,
    required String gender,
  }) {
    widget.controller.setSession(
      CustomerUserSession(
        userId: 'cust_demo_${gender.toLowerCase()}',
        fullName: name,
        email: email,
        genderLabel: gender,
        city: 'Lahore',
      ),
    );
    showCustomerSnackBar(
      context,
      message: 'Signed in as $name ($gender Customer).',
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: ProviderTheme.primary,
          primary: ProviderTheme.primary,
        ),
      ),
      child: Scaffold(
        backgroundColor: ProviderTheme.bgTop,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: ProviderTheme.ink,
          elevation: 0,
          title: const Text(
            'SkillHer Customer Access',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (widget.promptMessage != null &&
                    widget.promptMessage!.trim().isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ProviderTheme.primaryTint,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: ProviderTheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lock_person_rounded,
                          color: ProviderTheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.promptMessage!,
                            style: const TextStyle(
                              color: ProviderTheme.primaryDark,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ProviderTheme.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _AuthModeButton(
                          label: 'Register (Customer)',
                          selected: _isRegisterTab,
                          onTap: () => setState(() => _isRegisterTab = true),
                        ),
                      ),
                      Expanded(
                        child: _AuthModeButton(
                          label: 'Login',
                          selected: !_isRegisterTab,
                          onTap: () => setState(() => _isRegisterTab = false),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: ProviderTheme.cardDecoration(radius: 20),
                  child: _isRegisterTab
                      ? _buildRegisterForm()
                      : _buildLoginForm(),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: ProviderTheme.cardDecoration(radius: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Access (Demo / Portal Switch)',
                        style: TextStyle(
                          color: ProviderTheme.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () => _fillDemoCustomer(
                              name: 'Sara Khalid',
                              email: 'sara.customer@skillher.pk',
                              gender: 'Female',
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              foregroundColor: ProviderTheme.primary,
                            ),
                            child: const Text('Female Customer Demo'),
                          ),
                          OutlinedButton(
                            onPressed: () => _fillDemoCustomer(
                              name: 'Hamza Tariq',
                              email: 'hamza.customer@skillher.pk',
                              gender: 'Male',
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              foregroundColor: ProviderTheme.primary,
                            ),
                            child: const Text('Male Customer Demo'),
                          ),
                        ],
                      ),
                      if (widget.onFreelancerOrAdminAuthenticated != null) ...[
                        const SizedBox(height: 8),
                        const Divider(height: 16),
                        const Text(
                          'To sign in as a Service Provider or Admin, use their email on the Login tab (e.g. ayesha@skillher.pk or admin@skillher.pk).',
                          style: TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterForm() {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Create Customer Account',
            style: TextStyle(
              color: ProviderTheme.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Both Male and Female customers can create an account to request services and chat with providers.',
            style: TextStyle(
              color: ProviderTheme.muted,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _regNameCtrl,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration('Full Name', Icons.person_outline),
            validator: (v) {
              if (v == null || v.trim().length < 2) {
                return 'Please enter your full name';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration('Email Address', Icons.email_outlined),
            validator: (v) {
              final text = v?.trim() ?? '';
              if (text.isEmpty || !text.contains('@')) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPassCtrl,
            obscureText: _obscureRegPass,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              'Password',
              Icons.lock_outline,
              suffix: IconButton(
                onPressed: () =>
                    setState(() => _obscureRegPass = !_obscureRegPass),
                icon: Icon(
                  _obscureRegPass ? Icons.visibility_off : Icons.visibility,
                  size: 18,
                ),
              ),
            ),
            validator: (v) {
              if (v == null || v.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regConfirmPassCtrl,
            obscureText: _obscureRegConfirm,
            decoration: _inputDecoration(
              'Confirm Password',
              Icons.lock_reset_outlined,
              suffix: IconButton(
                onPressed: () =>
                    setState(() => _obscureRegConfirm = !_obscureRegConfirm),
                icon: Icon(
                  _obscureRegConfirm ? Icons.visibility_off : Icons.visibility,
                  size: 18,
                ),
              ),
            ),
            validator: (v) {
              if (v != _regPassCtrl.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          const Text(
            'Gender',
            style: TextStyle(
              color: ProviderTheme.ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: ['Female', 'Male'].map((g) {
              final selected = _selectedGender == g;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: g == 'Female' ? 8 : 0),
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(
                        g,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : ProviderTheme.ink,
                        ),
                      ),
                    ),
                    selected: selected,
                    selectedColor: ProviderTheme.primary,
                    backgroundColor: const Color(0xFFF8FAFC),
                    onSelected: (_) => setState(() => _selectedGender = g),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedCity,
            decoration: _inputDecoration('City', Icons.location_city_outlined),
            items: _cities
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedCity = v);
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ProviderTheme.primaryTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: ProviderTheme.primary,
                ),
                SizedBox(width: 8),
                Text(
                  'Role: Customer',
                  style: TextStyle(
                    color: ProviderTheme.primaryDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _isSubmitting ? null : _submitRegister,
            style: FilledButton.styleFrom(
              backgroundColor: ProviderTheme.primary,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Register & Continue',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Welcome Back',
            style: TextStyle(
              color: ProviderTheme.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sign in to send service requests, chat with providers, and access courses.',
            style: TextStyle(
              color: ProviderTheme.muted,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _loginEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration('Email Address', Icons.email_outlined),
            validator: (v) {
              final text = v?.trim() ?? '';
              if (text.isEmpty || !text.contains('@')) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _loginPassCtrl,
            obscureText: _obscureLoginPass,
            decoration: _inputDecoration(
              'Password',
              Icons.lock_outline,
              suffix: IconButton(
                onPressed: () =>
                    setState(() => _obscureLoginPass = !_obscureLoginPass),
                icon: Icon(
                  _obscureLoginPass ? Icons.visibility_off : Icons.visibility,
                  size: 18,
                ),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) {
                return 'Enter your password';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _isSubmitting ? null : _submitLogin,
            style: FilledButton.styleFrom(
              backgroundColor: ProviderTheme.primary,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Login & Continue',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 19, color: ProviderTheme.primary),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ProviderTheme.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ProviderTheme.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ProviderTheme.primary, width: 1.5),
      ),
    );
  }
}

class _AuthModeButton extends StatelessWidget {
  const _AuthModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? ProviderTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : ProviderTheme.muted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
