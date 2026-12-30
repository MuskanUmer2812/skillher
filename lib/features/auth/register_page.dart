import 'package:flutter/material.dart';

import '../../core/models/skillher_models.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../home/models/home_models.dart';

/// WF-03 Register & Role Selection screen aligned with SkillHer SRS Page 11.
/// Captures gender and multi-select roles (`users.roles[]`).
class RegisterPage extends StatefulWidget {
  const RegisterPage({
    super.key,
    required this.onRegistered,
    this.onBackToLogin,
  });

  /// Callback invoked once the new account is validated and saved.
  final ValueChanged<String> onRegistered;

  /// Optional callback to jump back to Login.
  final VoidCallback? onBackToLogin;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static final RegExp _emailPattern =
      RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  UserGender _gender = UserGender.female;
  final Set<SkillHerRole> _selectedRoles = <SkillHerRole>{
    SkillHerRole.learner,
    SkillHerRole.provider,
  };
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onGenderChanged(UserGender gender) {
    setState(() {
      _gender = gender;
      if (gender == UserGender.male) {
        // Male accounts default to Customer / Learner per WF-03 & Page 11 rules.
        _selectedRoles.removeWhere(
          (r) => r == SkillHerRole.provider || r == SkillHerRole.teacher,
        );
        _selectedRoles.add(SkillHerRole.customer);
      }
    });
  }

  void _toggleRole(SkillHerRole role) {
    final isWomanOnly =
        role == SkillHerRole.provider || role == SkillHerRole.teacher;
    if (_gender == UserGender.male && isWomanOnly) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Service Provider and Teacher roles are reserved for women accounts.',
            ),
          ),
        );
      return;
    }

    setState(() {
      if (_selectedRoles.contains(role)) {
        if (_selectedRoles.length > 1) {
          _selectedRoles.remove(role);
        }
      } else {
        _selectedRoles.add(role);
      }
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final state = SkillHerScope.maybeOf(context);
    final email = _emailController.text.trim();
    if (state != null) {
      final error = state.registerAccount(
        fullName: _nameController.text.trim(),
        email: email,
        phone: _phoneController.text.trim(),
        gender: _gender,
        selectedRoles: _selectedRoles.toList(),
      );
      if (error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
        return;
      }
    }

    widget.onRegistered(email);
  }

  @override
  Widget build(BuildContext context) {
    const selectableRoles = <({SkillHerRole role, String label})>[
      (role: SkillHerRole.learner, label: 'Learn Skills'),
      (role: SkillHerRole.provider, label: 'Offer Services'),
      (role: SkillHerRole.teacher, label: 'Teach / Tutor'),
      (role: SkillHerRole.customer, label: 'Customer'),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            if (widget.onBackToLogin != null) {
              widget.onBackToLogin!();
            } else {
              Navigator.maybePop(context);
            }
          },
          icon: const Icon(Icons.arrow_back, color: SkillHerTheme.navy),
        ),
        title: const Text(
          'Create Account',
          style: TextStyle(
            color: SkillHerTheme.navy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: SkillHerTheme.screenGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: SkillHerTheme.border, width: 1.2),
                    boxShadow: SkillHerTheme.elevatedShadow,
                  ),
                  child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _RegisterLabel('FULL NAME'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'Enter full name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().length < 2) {
                          return 'Please enter your full name (2–60 chars)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    const _RegisterLabel('EMAIL & PHONE'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'email@example.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty || !_emailPattern.hasMatch(t)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        hintText: '+92 3xx xxxxxxx (optional)',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _RegisterLabel('PASSWORD'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Min 8 characters',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.length < 8) {
                          return 'Password must be at least 8 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const _RegisterLabel('GENDER'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _GenderPill(
                            label: 'Female',
                            selected: _gender == UserGender.female,
                            onTap: () => _onGenderChanged(UserGender.female),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _GenderPill(
                            label: 'Male',
                            selected: _gender == UserGender.male,
                            onTap: () => _onGenderChanged(UserGender.male),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _RegisterLabel('SELECT YOUR ROLE(S)'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: selectableRoles.map((entry) {
                        final selected = _selectedRoles.contains(entry.role);
                        final disabledForMale = _gender == UserGender.male &&
                            (entry.role == SkillHerRole.provider ||
                                entry.role == SkillHerRole.teacher);
                        return FilterChip(
                          selected: selected,
                          label: Text(entry.label),
                          selectedColor: entry.role == SkillHerRole.provider
                              ? SkillHerTheme.rose
                              : SkillHerTheme.teal,
                          checkmarkColor: Colors.white,
                          backgroundColor: disabledForMale
                              ? SkillHerTheme.infoSurface
                              : SkillHerTheme.cardSurface,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : disabledForMale
                                    ? SkillHerTheme.textSecondary
                                    : SkillHerTheme.navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => _toggleRole(entry.role),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: SkillHerTheme.infoSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: SkillHerTheme.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: SkillHerTheme.teal,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Customers of both genders may browse & request services. Women may choose multiple roles.',
                              style: TextStyle(
                                color: SkillHerTheme.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                      ),
                      child: const Text('Create Account'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'By signing up, agree to Terms & Privacy Policy',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: SkillHerTheme.textSecondary,
                        fontSize: 11,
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
}

class _RegisterLabel extends StatelessWidget {
  const _RegisterLabel(this.text);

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

class _GenderPill extends StatelessWidget {
  const _GenderPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          gradient: selected
              ? (label == 'Male'
                  ? const LinearGradient(
                      colors: <Color>[SkillHerTheme.teal, SkillHerTheme.indigo],
                    )
                  : const LinearGradient(
                      colors: <Color>[SkillHerTheme.indigo, SkillHerTheme.rose],
                    ))
              : null,
          color: selected ? null : SkillHerTheme.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? Colors.transparent : SkillHerTheme.border,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 18,
              color: selected ? Colors.white : SkillHerTheme.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : SkillHerTheme.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
