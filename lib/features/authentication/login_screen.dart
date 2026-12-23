import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import 'auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String _loginMode = 'user'; // 'user' | 'store'
  bool _obscure = true;
  bool _submitting = false;

  List<Map<String, dynamic>> _stores = [];
  int? _selectedStoreId;
  bool _storesLoading = false;
  String? _storesError;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchStores() async {
    setState(() {
      _storesLoading = true;
      _storesError = null;
    });
    try {
      final list = await ref.read(authProvider.notifier).repo.listPosStores();
      if (!mounted) return;
      setState(() {
        _stores = list;
        if (_selectedStoreId != null && !list.any((s) => s['id'] == _selectedStoreId)) {
          _selectedStoreId = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stores = [];
        _storesError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _storesLoading = false);
    }
  }

  void _switchMode(String mode) {
    if (_loginMode == mode) return;
    setState(() {
      _loginMode = mode;
      _storesError = null;
    });
    if (mode == 'store' && _stores.isEmpty && !_storesLoading) {
      _fetchStores();
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      if (_loginMode == 'store') {
        final storeId = _selectedStoreId;
        if (storeId == null) {
          setState(() => _storesError = 'Please select an active store.');
          return;
        }
        final ok = await ref.read(authProvider.notifier).storeLogin(
              storeId,
              _passwordCtrl.text,
            );
        if (ok && mounted) {
          context.go('/pos');
        }
        return;
      }

      final ok = await ref.read(authProvider.notifier).login(
            _usernameCtrl.text.trim(),
            _passwordCtrl.text,
          );
      if (ok && mounted) {
        context.go('/home');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final isBusy = auth.isLoading || _submitting;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F6),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Premium Hopkid Teal Gradient Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.of(context).padding.top + 36,
                24,
                56,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF057A70),
                    Color(0xFF288E7B),
                    Color(0xFF3C9F89),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              child: Column(
                children: [
                  ClipRect(
                    child: Align(
                      alignment: Alignment.center,
                      heightFactor: 0.44,
                      child: Image.asset(
                        'assets/images/hopkid_logo.png',
                        height: 170,
                        fit: BoxFit.contain,
                        color: Colors.white,
                        colorBlendMode: BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'by Little Laugh',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: const Text(
                      'RETAIL ERP · CRM · POS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Overlapping Login Card
            Transform.translate(
              offset: const Offset(0, -32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: const Color(0xFFE3ECE9)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF057A70).withValues(alpha: 0.08),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Welcome Back',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryText,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _loginMode == 'store'
                                ? 'Select your store and enter the POS password to start billing.'
                                : 'Sign in with your username or email to access your Hopkid store.',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.secondaryText,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // User Login / POS Store Login Switch
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F4),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _switchMode('user'),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: _loginMode == 'user' ? const Color(0xFF3C9F89) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Remix.user_3_line,
                                            size: 15,
                                            color: _loginMode == 'user' ? Colors.white : const Color(0xFF4B5563),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'User Login',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                              color: _loginMode == 'user' ? Colors.white : const Color(0xFF4B5563),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _switchMode('store'),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: _loginMode == 'store' ? const Color(0xFF3C9F89) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Remix.store_2_line,
                                            size: 15,
                                            color: _loginMode == 'store' ? Colors.white : const Color(0xFF4B5563),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'POS Store Login',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                              color: _loginMode == 'store' ? Colors.white : const Color(0xFF4B5563),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          if (auth.error != null || _storesError != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFFECACA)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1),
                                    child: Icon(
                                      Remix.error_warning_fill,
                                      size: 18,
                                      color: AppColors.error,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _storesError ?? auth.error!,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFB91C1C),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          if (_loginMode == 'user') ...[
                            const Text(
                              'Username or Email',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF374151),
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _usernameCtrl,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              enableSuggestions: false,
                              decoration: InputDecoration(
                                hintText: 'Enter username or email',
                                prefixIcon: const Icon(Remix.user_3_line, size: 19),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFB),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF3C9F89),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              validator: (v) => _loginMode == 'user' && (v == null || v.trim().isEmpty)
                                  ? 'Please enter your username or email'
                                  : null,
                            ),
                          ] else ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Select Active Store',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                                InkWell(
                                  onTap: _storesLoading ? null : _fetchStores,
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Remix.refresh_line, size: 13, color: Color(0xFF3C9F89)),
                                      SizedBox(width: 4),
                                      Text(
                                        'Refresh',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF3C9F89),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<int>(
                              initialValue: _selectedStoreId,
                              isExpanded: true,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Remix.store_2_line, size: 19),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFB),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF3C9F89),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              hint: Text(
                                _storesLoading
                                    ? 'Loading stores...'
                                    : _stores.isEmpty
                                        ? 'No POS-enabled stores found'
                                        : 'Choose your store',
                                style: const TextStyle(fontSize: 13),
                              ),
                              items: _stores.map((s) {
                                final id = (s['id'] as num?)?.toInt() ?? 0;
                                final name = s['name']?.toString() ?? 'Store';
                                final code = s['code']?.toString() ?? '';
                                final city = s['city']?.toString() ?? '';
                                final label = '$name ($code)${city.isNotEmpty ? ' — $city' : ''}';
                                return DropdownMenuItem<int>(
                                  value: id,
                                  child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                                );
                              }).toList(),
                              onChanged: (v) => setState(() {
                                _selectedStoreId = v;
                                _storesError = null;
                              }),
                              validator: (v) => _loginMode == 'store' && v == null
                                  ? 'Please select an active store'
                                  : null,
                            ),
                          ],
                          const SizedBox(height: 16),

                          const Text(
                            'Password',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF374151),
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            autocorrect: false,
                            enableSuggestions: false,
                            decoration: InputDecoration(
                              hintText: 'Enter your password',
                              prefixIcon: const Icon(Remix.lock_2_line, size: 19),
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure ? Remix.eye_line : Remix.eye_off_line,
                                  size: 19,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFB),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFF3C9F89),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Please enter your password'
                                : null,
                          ),
                          const SizedBox(height: 24),

                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: isBusy ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3C9F89),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              child: isBusy
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text('Sign In'),
                                        SizedBox(width: 8),
                                        Icon(Remix.arrow_right_line, size: 18),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Security Footer
            const Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Remix.shield_check_fill, size: 16, color: Color(0xFF3C9F89)),
                  SizedBox(width: 6),
                  Text(
                    'Secured Hopkid Retail Access',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryText,
                    ),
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
