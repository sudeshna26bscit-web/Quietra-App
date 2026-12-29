import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/quietra_theme.dart';
import '../widgets/quietra_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onRegistered,
    this.onBack,
  });

  final void Function({
    required String fullName,
    required String email,
    required String phone,
  }) onRegistered;
  final VoidCallback? onBack;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _isSubmitting = false;

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  _PasswordStrength _evaluatePassword(String password) {
    final hasLength = password.length >= 8;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(password);

    final score = [hasLength, hasUpper, hasLower, hasDigit, hasSpecial]
        .where((check) => check)
        .length;

    return _PasswordStrength(
      score: score,
      hasLength: hasLength,
      hasUpper: hasUpper,
      hasLower: hasLower,
      hasDigit: hasDigit,
      hasSpecial: hasSpecial,
    );
  }

  String? _validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your full name.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    if (!RegExp(r"^[A-Za-z][A-Za-z\s'.\-]*$").hasMatch(trimmed)) {
      return 'Use letters, spaces, hyphens, or apostrophes only.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email address.';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address (e.g. name@example.com).';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Please enter your phone number.';
    if (digits.length < 10 || digits.length > 15) {
      return 'Enter a valid phone number (10–15 digits).';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Please create a strong password.';
    final strength = _evaluatePassword(password);
    if (!strength.hasLength) return 'Use at least 8 characters.';
    if (!strength.hasUpper || !strength.hasLower) {
      return 'Include both uppercase and lowercase letters.';
    }
    if (!strength.hasDigit) return 'Include at least one number.';
    if (!strength.hasSpecial) return 'Include at least one special character.';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if ((value ?? '').isEmpty) return 'Please confirm your password.';
    if (value != _passwordController.text) return 'Passwords do not match.';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_acceptedTerms);

    if (!formValid || !_acceptedTerms) return;

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    widget.onRegistered(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strength = _evaluatePassword(_passwordController.text);

    return Scaffold(
      backgroundColor: QuietraColors.background,
      appBar: AppBar(
        leading: widget.onBack != null
            ? IconButton(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            QuietraLogo(size: 30),
            SizedBox(width: 8),
            Text(
              'Quietra',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: AutofillGroup(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Create your account',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: QuietraColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Join your neighbourhood to submit, view, and organize noise logs fairly.',
                    style: TextStyle(
                      fontSize: 14.5,
                      color: QuietraColors.inkMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Privacy reassurance card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: QuietraColors.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: QuietraColors.primary.withAlpha(42),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: QuietraColors.primaryDark,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your contact details stay protected and are never shown in shared noise reports.',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: QuietraColors.primaryDark,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Full Name
                  const _FieldLabel('Full Name'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    validator: _validateName,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Maya Patel',
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                        color: QuietraColors.inkSubtle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Email Address
                  const _FieldLabel('Email Address'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    validator: _validateEmail,
                    decoration: const InputDecoration(
                      hintText: 'name@example.com',
                      prefixIcon: Icon(
                        Icons.mail_outline_rounded,
                        color: QuietraColors.inkSubtle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Phone Number
                  const _FieldLabel('Phone Number'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d+\-\s()]')),
                      LengthLimitingTextInputFormatter(20),
                    ],
                    validator: _validatePhone,
                    decoration: const InputDecoration(
                      hintText: '+1 (555) 234-5678',
                      prefixIcon: Icon(
                        Icons.phone_outlined,
                        color: QuietraColors.inkSubtle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Password
                  const _FieldLabel('Password'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: (_) => setState(() {}),
                    validator: _validatePassword,
                    decoration: InputDecoration(
                      hintText: 'Create a strong password',
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: QuietraColors.inkSubtle,
                      ),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: QuietraColors.inkMuted,
                        ),
                      ),
                    ),
                  ),
                  if (_passwordController.text.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _PasswordStrengthBar(strength: strength),
                  ],
                  const SizedBox(height: 16),

                  // Confirm Password
                  const _FieldLabel('Confirm Password'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: _validateConfirmPassword,
                    decoration: InputDecoration(
                      hintText: 'Re-enter your password',
                      prefixIcon: const Icon(
                        Icons.lock_reset_rounded,
                        color: QuietraColors.inkSubtle,
                      ),
                      suffixIcon: IconButton(
                        tooltip: _obscureConfirmPassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () => setState(
                          () =>
                              _obscureConfirmPassword = !_obscureConfirmPassword,
                        ),
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: QuietraColors.inkMuted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Fairness pledge & privacy consent
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() {
                      _acceptedTerms = !_acceptedTerms;
                      if (_acceptedTerms) _showTermsError = false;
                    }),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: _acceptedTerms,
                            activeColor: QuietraColors.primary,
                            onChanged: (value) => setState(() {
                              _acceptedTerms = value ?? false;
                              if (_acceptedTerms) _showTermsError = false;
                            }),
                          ),
                          const Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Text(
                                'I agree to log neighbourhood noise fairly, respectfully, and accurately in line with Quietra’s privacy guidelines.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: QuietraColors.inkMuted,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showTermsError)
                    const Padding(
                      padding: EdgeInsets.only(left: 14, top: 2),
                      child: Text(
                        'Please accept the fairness & privacy pledge to continue.',
                        style: TextStyle(
                          fontSize: 12,
                          color: QuietraColors.coral,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  const SizedBox(height: 22),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: QuietraColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Create Secure Account',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: QuietraColors.ink,
      ),
    );
  }
}

class _PasswordStrength {
  const _PasswordStrength({
    required this.score,
    required this.hasLength,
    required this.hasUpper,
    required this.hasLower,
    required this.hasDigit,
    required this.hasSpecial,
  });

  final int score;
  final bool hasLength;
  final bool hasUpper;
  final bool hasLower;
  final bool hasDigit;
  final bool hasSpecial;

  String get label {
    if (score <= 2) return 'Weak';
    if (score <= 3) return 'Fair';
    if (score == 4) return 'Good';
    return 'Strong';
  }

  Color get color {
    if (score <= 2) return QuietraColors.coral;
    if (score <= 3) return QuietraColors.amber;
    if (score == 4) return QuietraColors.primary;
    return QuietraColors.calm;
  }
}

class _PasswordStrengthBar extends StatelessWidget {
  const _PasswordStrengthBar({required this.strength});

  final _PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: strength.score / 5,
                  minHeight: 6,
                  backgroundColor: QuietraColors.surfaceMuted,
                  valueColor: AlwaysStoppedAnimation<Color>(strength.color),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              strength.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: strength.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _RuleChip(label: '8+ chars', met: strength.hasLength),
            _RuleChip(label: 'A-Z', met: strength.hasUpper),
            _RuleChip(label: 'a-z', met: strength.hasLower),
            _RuleChip(label: '0-9', met: strength.hasDigit),
            _RuleChip(label: 'Symbol', met: strength.hasSpecial),
          ],
        ),
      ],
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final color = met ? QuietraColors.calm : QuietraColors.inkSubtle;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 13,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: met ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
