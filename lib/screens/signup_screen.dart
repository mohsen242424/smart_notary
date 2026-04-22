import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../l10n/app_localizations.dart';
import '../l10n/auth_messages.dart';
import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';
import 'main_nav_shell.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nationalIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _displayNameController = TextEditingController();
  bool _busy = false;
  bool _obscure1 = true;
  bool _obscure2 = true;
  String? _errorText;

  final _auth = AuthService();

  @override
  void dispose() {
    _nationalIdController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    setState(() => _errorText = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _busy = true);
    try {
      await _auth.signUp(
        nationalId: _nationalIdController.text,
        password: _passwordController.text,
        displayName: _displayNameController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavShell()),
        (_) => false,
      );
    } on AuthException catch (e) {
      setState(() => _errorText = translateAuthException(l10n, e));
    } catch (_) {
      setState(() => _errorText = l10n.unexpectedError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: kPrimaryBackground,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 24, 24, 36),
              decoration: const BoxDecoration(
                gradient: kHeroGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kDeepNavy, size: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.signupTitle,
                    style: const TextStyle(
                      color: kDeepNavy,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              child: Column(
                children: [
                  AppCardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_errorText != null) ...[
                          AppHintBanner(message: _errorText!, error: true),
                          const SizedBox(height: 12),
                        ],
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _displayNameController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.signupDisplayNameOptional,
                                  prefixIcon: const Icon(Icons.person_outline),
                                  filled: true,
                                  fillColor: const Color(0xFFF5F8FC),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _nationalIdController,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.loginNationalIdLabel,
                                  prefixIcon: const Icon(Icons.badge_outlined),
                                  filled: true,
                                  fillColor: const Color(0xFFF5F8FC),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                validator: (v) {
                                  final value = (v ?? '').trim();
                                  if (value.isEmpty) return l10n.validateEnterNationalId;
                                  if (value.length < 8) return l10n.validateNationalIdShort;
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscure1,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.loginPasswordLabel,
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  filled: true,
                                  fillColor: const Color(0xFFF5F8FC),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      setState(() => _obscure1 = !_obscure1);
                                    },
                                    icon: Icon(
                                      _obscure1
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (v) {
                                  final value = (v ?? '');
                                  if (value.isEmpty) return l10n.validateEnterPassword;
                                  if (value.length < 6) {
                                    return l10n.authPasswordTooShort;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _confirmController,
                                obscureText: _obscure2,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _busy ? null : _submit(),
                                decoration: InputDecoration(
                                  labelText: l10n.signupConfirmPassword,
                                  prefixIcon: const Icon(Icons.lock_reset_outlined),
                                  filled: true,
                                  fillColor: const Color(0xFFF5F8FC),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      setState(() => _obscure2 = !_obscure2);
                                    },
                                    icon: Icon(
                                      _obscure2
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (v) {
                                  final value = (v ?? '');
                                  if (value.isEmpty) return l10n.validateReenterPassword;
                                  if (value != _passwordController.text) {
                                    return l10n.validatePasswordsMismatch;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              AppGradientButton(
                                onPressed: _submit,
                                busy: _busy,
                                icon: Icons.person_add_alt_1_rounded,
                                label: _busy ? l10n.signupSubmitting : l10n.signupButton,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(l10n.signupHaveAccount),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

