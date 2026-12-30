import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/skillher_models.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/auth_split_shell.dart';
import '../../widgets/skillher_scope.dart';
import '../home/models/home_models.dart';

enum _FemaleAccountType { freelancer, client }

/// WF-03 Register & Role Selection screen aligned with SkillHer SRS Page 11.
/// At the bottom gender section:
/// - Selecting Male asks for age and blocks access if under 18 (`age < 18`).
/// - Selecting Female asks whether she wants to join as Freelancer or Client.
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
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  UserGender? _gender;
  _FemaleAccountType? _femaleType;
  String? _selectionError;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  int? get _parsedMaleAge {
    final text = _ageController.text.trim();
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }

  String? _validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your phone number';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? _validateMaleAge(String? value) {
    if (_gender != UserGender.male) return null;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your age';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0 || parsed > 120) {
      return 'Please enter a valid age';
    }
    if (parsed < 18) {
      return 'Access denied: Users under 18 cannot access SkillHer';
    }
    return null;
  }

  void _onGenderChanged(UserGender gender) {
    setState(() {
      _gender = gender;
      _selectionError = null;
      if (gender == UserGender.male) {
        _femaleType = null;
      } else {
        _ageController.clear();
      }
    });
  }

  void _onFemaleTypeChanged(_FemaleAccountType type) {
    setState(() {
      _femaleType = type;
      _selectionError = null;
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _submit() {
    final formValid = _formKey.currentState?.validate() ?? false;

    if (_gender == null) {
      setState(() => _selectionError = 'Please select Female or Male');
      _showSnack('Please select Female or Male');
      return;
    }

    if (_gender == UserGender.female && _femaleType == null) {
      setState(
        () => _selectionError = 'Please choose Freelancer or Client to continue',
      );
      _showSnack('Please choose Freelancer or Client to continue');
      return;
    }

    if (!formValid) {
      if (_gender == UserGender.male) {
        final age = _parsedMaleAge;
        if (age != null && age < 18) {
          _showSnack('Access denied: Users under 18 cannot access SkillHer.');
        }
      }
      return;
    }

    int? ageToSave;
    late final List<SkillHerRole> selectedRoles;
    if (_gender == UserGender.male) {
      final age = _parsedMaleAge;
      if (age == null || age < 18) {
        _showSnack('Access denied: Users under 18 cannot access SkillHer.');
        return;
      }
      ageToSave = age;
      selectedRoles = <SkillHerRole>[SkillHerRole.customer];
    } else if (_femaleType == _FemaleAccountType.freelancer) {
      selectedRoles = <SkillHerRole>[
        SkillHerRole.provider,
        SkillHerRole.learner,
      ];
    } else {
      selectedRoles = <SkillHerRole>[SkillHerRole.customer];
    }

    final state = SkillHerScope.maybeOf(context);
    final email = _emailController.text.trim();
    if (state != null) {
      final error = state.registerAccount(
        fullName: _nameController.text.trim(),
        email: email,
        phone: _phoneController.text.trim(),
        age: ageToSave,
        gender: _gender!,
        selectedRoles: selectedRoles,
      );
      if (error != null) {
        _showSnack(error);
        return;
      }
    }

    widget.onRegistered(email);
  }

  @override
  Widget build(BuildContext context) {
    final maleAge = _parsedMaleAge;
    final isUnder18Male =
        _gender == UserGender.male && maleAge != null && maleAge < 18;
    final isAdultMale = _gender == UserGender.male && maleAge != null && maleAge >= 18;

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
          child: SkillHerAuthSplitShell(
            mobileMaxWidth: 440,
            tagline: 'Create your SkillHer account and choose your workspace',
            formChild: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _RegisterLabel('FULL NAME'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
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
                  const _RegisterLabel('EMAIL'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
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
                  const SizedBox(height: 12),
                  const _RegisterLabel('PHONE NUMBER *'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: _validatePhone,
                    decoration: const InputDecoration(
                      hintText: '+92 3xx xxxxxxx',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _RegisterLabel('PASSWORD'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: 'Min 8 characters',
                      prefixIcon: const Icon(Icons.lock_outline),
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
                  const SizedBox(height: 14),
                  const _RegisterLabel('CONFIRM PASSWORD'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.next,
                    validator: _validateConfirmPassword,
                    decoration: InputDecoration(
                      hintText: 'Re-enter your password',
                      prefixIcon: const Icon(Icons.lock_reset_outlined),
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _obscureConfirmPassword =
                              !_obscureConfirmPassword,
                        ),
                        tooltip: _obscureConfirmPassword
                            ? 'Show confirm password'
                            : 'Hide confirm password',
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const _RegisterLabel('GENDER (SELECT FEMALE OR MALE) *'),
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
                  if (_gender == UserGender.female) ...[
                    const SizedBox(height: 16),
                    const _RegisterLabel('CHOOSE ACCOUNT TYPE *'),
                    const SizedBox(height: 4),
                    const Text(
                      'Join SkillHer as a Freelancer or Client?',
                      style: TextStyle(
                        color: SkillHerTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _AccountTypeCard(
                            title: 'Freelancer',
                            subtitle: 'Offer services & teach',
                            icon: Icons.work_outline_rounded,
                            accent: SkillHerTheme.indigo,
                            selected:
                                _femaleType == _FemaleAccountType.freelancer,
                            onTap: () => _onFemaleTypeChanged(
                              _FemaleAccountType.freelancer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _AccountTypeCard(
                            title: 'Client',
                            subtitle: 'Hire & book services',
                            icon: Icons.shopping_bag_outlined,
                            accent: SkillHerTheme.teal,
                            selected:
                                _femaleType == _FemaleAccountType.client,
                            onTap: () => _onFemaleTypeChanged(
                              _FemaleAccountType.client,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_gender == UserGender.male) ...[
                    const SizedBox(height: 16),
                    const _RegisterLabel('AGE (18+ REQUIRED FOR CUSTOMER) *'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      validator: _validateMaleAge,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Enter your age (e.g. 22)',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (isUnder18Male)
                      const _StatusNote(
                        icon: Icons.block_rounded,
                        color: SkillHerTheme.rose,
                        text:
                            'Under 18 — Access not permitted. Male accounts require age 18+.',
                      )
                    else if (isAdultMale)
                      const _StatusNote(
                        icon: Icons.verified_user_outlined,
                        color: SkillHerTheme.teal,
                        text:
                            'Age verified (18+) • Role: Customer',
                      )
                    else
                      const _StatusNote(
                        icon: Icons.info_outline,
                        color: SkillHerTheme.teal,
                        text:
                            'Male users (18+) register as Customer accounts.',
                      ),
                  ],
                  if (_selectionError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _selectionError!,
                      style: const TextStyle(
                        color: SkillHerTheme.rose,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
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
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 48,
        alignment: Alignment.center,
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
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : SkillHerTheme.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _AccountTypeCard extends StatelessWidget {
  const _AccountTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : SkillHerTheme.border,
            width: 1.3,
          ),
          boxShadow: selected ? SkillHerTheme.elevatedShadow : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? Colors.white : accent,
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,
                  size: 17,
                  color: selected ? Colors.white : SkillHerTheme.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : SkillHerTheme.navy,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: selected
                    ? Colors.white.withValues(alpha: 0.9)
                    : SkillHerTheme.textSecondary,
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusNote extends StatelessWidget {
  const _StatusNote({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color == SkillHerTheme.rose
                  ? SkillHerTheme.rose
                  : SkillHerTheme.textSecondary,
              fontSize: 11.5,
              fontWeight:
                  color == SkillHerTheme.rose ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
