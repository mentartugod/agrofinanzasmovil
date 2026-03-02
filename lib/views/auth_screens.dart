import 'package:flutter/material.dart';
import '../services/api_service.dart';

// ══════════════════════════════════════════════════════
//  COLORES  (idénticos al CSS web)
// ══════════════════════════════════════════════════════
const Color _green     = Color(0xFF8AC926);
const Color _greenDim  = Color(0x1F8AC926);
const Color _dark      = Color(0xFF050905);
const Color _darkCard  = Color(0xFF0C0F0C);
const Color _darkInput = Color(0x0AFFFFFF);
const Color _border    = Color(0x2E8AC926);
const Color _text      = Color(0xFFE8EDE8);
const Color _muted     = Color(0x72E8EDE8);
const Color _danger    = Color(0xFFE74C3C);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading  = false;
  bool _showPass = false;
  String? _error;

  late final AnimationController _ac;
  late final Animation<double>    _fadeIn;
  late final Animation<Offset>    _slideIn;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeIn  = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _slideIn = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeOut));
    _ac.forward();
  }

  @override
  void dispose() {
    _ac.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.login(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      if (res['success'] == true) {
        Navigator.pushReplacementNamed(context, '/aves-corral');
      } else if (res['not_verified'] == true) {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => VerifyScreen(userId: res['user_id'], email: res['email']),
        ));
      } else {
        final errors = res['errors'];
        setState(() => _error = errors != null
            ? (errors as Map).values.map((e) => e is List ? e.first : e).join('\n')
            : res['message'] ?? 'Error al iniciar sesión.');
      }
    } catch (_) {
      setState(() => _error = 'No se pudo conectar al servidor.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _dark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Fondo imagen (como la web) ──
          Image.network(
            'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=1400',
            fit: BoxFit.cover,
            color: const Color(0xCC050905),
            colorBlendMode: BlendMode.multiply,
            errorBuilder: (_, __, ___) => Container(color: _dark),
          ),
          // ── Gradiente overlay ──
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xCC050905), Color(0x99050905)],
              ),
            ),
          ),
          // ── Círculo decorativo (como .verify-particles en web) ──
          Positioned(top: -150, left: -150, child: _GlowCircle(size: 500, opacity: 0.05)),
          Positioned(bottom: -100, right: -100, child: _GlowCircle(size: 350, opacity: 0.04)),
          // ── Contenido centrado ──
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: FadeTransition(
                  opacity: _fadeIn,
                  child: SlideTransition(
                    position: _slideIn,
                    child: _buildCard(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 440),
      decoration: BoxDecoration(
        color: _darkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.55), blurRadius: 80, offset: const Offset(0, 40)),
          BoxShadow(color: Colors.white.withOpacity(0.03), blurRadius: 0, spreadRadius: 1),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Línea verde superior (idéntica a .verify-card::before)
          Positioned(
            top: 0, left: 60, right: 60,
            child: Container(height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Colors.transparent, _green, Colors.transparent]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(36, 44, 36, 36),
            child: Column(
              children: [
                // ── Logo ──
                _LogoIcon(),
                const SizedBox(height: 20),

                // ── Eyebrow ──
                const Text('AGROFINANZAS',
                  style: TextStyle(color: _green, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 3.5)),
                const SizedBox(height: 12),

                // ── Título ──
                const Text('Iniciar Sesión',
                  style: TextStyle(color: _text, fontSize: 26, fontWeight: FontWeight.w700, height: 1.1)),
                const SizedBox(height: 6),
                const Text('Bienvenido de vuelta',
                  style: TextStyle(color: _muted, fontSize: 13)),
                const SizedBox(height: 28),

                // ── Error banner ──
                if (_error != null) ...[
                  _AlertBanner(text: _error!, isError: true),
                  const SizedBox(height: 16),
                ],

                // ── Email ──
                _FieldLabel('Correo electrónico'),
                _AuthField(
                  ctrl: _emailCtrl,
                  hint: 'correo@ejemplo.com',
                  icon: Icons.email_outlined,
                  type: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),

                // ── Contraseña ──
                _FieldLabel('Contraseña'),
                _AuthField(
                  ctrl: _passwordCtrl,
                  hint: 'Tu contraseña',
                  icon: Icons.lock_outline_rounded,
                  obscure: !_showPass,
                  suffix: GestureDetector(
                    onTap: () => setState(() => _showPass = !_showPass),
                    child: Icon(
                      _showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: _muted, size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // ── Botón ──
                _GreenButton(
                  label: 'Ingresar',
                  icon: Icons.login_rounded,
                  loading: _loading,
                  onTap: _loading ? null : _login,
                ),
                const SizedBox(height: 20),

                // ── Link registro ──
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: RichText(text: const TextSpan(
                    text: '¿No tienes cuenta? ',
                    style: TextStyle(color: _muted, fontSize: 12.5),
                    children: [TextSpan(text: 'Regístrate aquí',
                        style: TextStyle(color: _green, fontWeight: FontWeight.w700))],
                  )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  REGISTER SCREEN
// ══════════════════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _expCtrl   = TextEditingController();

  DateTime? _birthDate;
  String  _gender   = 'male';
  bool    _loading  = false;
  bool    _showPass = false;
  String? _error;
  int     _passStrength = 0; // 0–4

  late final AnimationController _ac;
  late final Animation<double>    _fadeIn;
  late final Animation<Offset>    _slideIn;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeIn  = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _slideIn = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeOut));
    _ac.forward();
    _passCtrl.addListener(() => _checkStrength(_passCtrl.text));
  }

  void _checkStrength(String v) {
    int s = 0;
    if (v.length >= 8)            s++;
    if (RegExp(r'[A-Z]').hasMatch(v)) s++;
    if (RegExp(r'[0-9]').hasMatch(v)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(v)) s++;
    setState(() => _passStrength = s);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(1995),
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(const Duration(days: 1)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(primary: _green, onSurface: _text, surface: _darkCard),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _birthDate = d);
  }

  Future<void> _register() async {
    if (_birthDate == null) { setState(() => _error = 'Selecciona tu fecha de nacimiento.'); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.register(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        birthDate: '${_birthDate!.year}-${_birthDate!.month.toString().padLeft(2,'0')}-${_birthDate!.day.toString().padLeft(2,'0')}',
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        gender: _gender,
        experienceYears: int.tryParse(_expCtrl.text.trim()),
      );
      if (!mounted) return;
      if (res['success'] == true) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => VerifyScreen(userId: res['user_id'], email: res['email']),
        ));
      } else {
        final errors = res['errors'];
        setState(() => _error = errors != null
            ? (errors as Map).values.map((e) => e is List ? e.first : e.toString()).join('\n')
            : res['message'] ?? 'Error en el registro.');
      }
    } catch (_) {
      setState(() => _error = 'No se pudo conectar al servidor.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _ac.dispose();
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _phoneCtrl.dispose(); _expCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _dark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://s3.amazonaws.com/rtvc-assets-qa-sistemasenalcolombia.gov.co/noticias/unnamed_4_3.jpg',
            fit: BoxFit.cover,
            color: const Color(0xCC050905),
            colorBlendMode: BlendMode.multiply,
            errorBuilder: (_, __, ___) => Container(color: _dark),
          ),
          Container(decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xCC050905), Color(0x99050905)]),
          )),
          Positioned(top: -150, left: -150, child: _GlowCircle(size: 500, opacity: 0.05)),
          Positioned(bottom: -100, right: -100, child: _GlowCircle(size: 350, opacity: 0.04)),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeIn,
              child: SlideTransition(
                position: _slideIn,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Center(child: _buildCard()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    final strengthColors = [_danger, Color(0xFFE67E22), Color(0xFFF1C40F), Color(0xFF2ECC71)];
    final strengthLabels = ['Muy débil', 'Débil', 'Moderada', 'Fuerte'];

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 440),
      decoration: BoxDecoration(
        color: _darkCard, borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.55), blurRadius: 80, offset: const Offset(0, 40)),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(top: 0, left: 60, right: 60,
            child: Container(height: 1, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.transparent, _green, Colors.transparent]),
            )),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Header centrado
              Center(child: Column(children: [
                _LogoIcon(),
                const SizedBox(height: 16),
                const Text('AGROFINANZAS', style: TextStyle(color: _green, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 3.5)),
                const SizedBox(height: 10),
                const Text('Crear cuenta', style: TextStyle(color: _text, fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Únete a AgroFinanzas y gestiona tu campo', style: TextStyle(color: _muted, fontSize: 12.5)),
              ])),
              const SizedBox(height: 28),

              if (_error != null) ...[_AlertBanner(text: _error!, isError: true), const SizedBox(height: 16)],

              // Nombre
              _FieldLabel('Nombre completo'),
              _AuthField(ctrl: _nameCtrl, hint: 'Juan Pérez', icon: Icons.person_outline_rounded),
              const SizedBox(height: 12),

              // Email
              _FieldLabel('Correo electrónico'),
              _AuthField(ctrl: _emailCtrl, hint: 'correo@ejemplo.com', icon: Icons.email_outlined, type: TextInputType.emailAddress),
              const SizedBox(height: 12),

              // Teléfono
              Row(children: [
                const Text('Teléfono', style: TextStyle(color: _text, fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(width: 6),
                Text('(opcional)', style: TextStyle(color: _muted, fontSize: 11)),
              ]),
              const SizedBox(height: 6),
              _AuthField(ctrl: _phoneCtrl, hint: '300 123 4567', icon: Icons.phone_outlined, type: TextInputType.phone),
              const SizedBox(height: 12),

              // Contraseña + medidor de fortaleza
              _FieldLabel('Contraseña'),
              _AuthField(
                ctrl: _passCtrl, hint: 'Mínimo 8 caracteres',
                icon: Icons.lock_outline_rounded, obscure: !_showPass,
                suffix: GestureDetector(
                  onTap: () => setState(() => _showPass = !_showPass),
                  child: Icon(_showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: _muted, size: 20),
                ),
              ),
              if (_passCtrl.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _passStrength / 4,
                      backgroundColor: Colors.white.withOpacity(0.06),
                      color: strengthColors[(_passStrength - 1).clamp(0, 3)],
                      minHeight: 4,
                    ),
                  )),
                  const SizedBox(width: 10),
                  Text(
                    _passStrength > 0 ? strengthLabels[(_passStrength - 1).clamp(0, 3)] : '',
                    style: TextStyle(color: _passStrength > 0 ? strengthColors[(_passStrength - 1).clamp(0, 3)] : _muted, fontSize: 10.5),
                  ),
                ]),
              ],
              const SizedBox(height: 12),

              // Fecha de nacimiento
              _FieldLabel('Fecha de nacimiento'),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                  decoration: BoxDecoration(
                    color: _darkInput, borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _border),
                  ),
                  child: Row(children: [
                    const Icon(Icons.calendar_today_outlined, color: _muted, size: 18),
                    const SizedBox(width: 12),
                    Text(
                      _birthDate == null ? 'Seleccionar fecha'
                          : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}',
                      style: TextStyle(color: _birthDate == null ? _muted : _text, fontSize: 13.5),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 12),

              // Fila Género + Experiencia
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('Género', style: TextStyle(color: _text, fontSize: 12.5, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 4),
                    Text('(opcional)', style: TextStyle(color: _muted, fontSize: 11)),
                  ]),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: _darkInput, borderRadius: BorderRadius.circular(10), border: Border.all(color: _border)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _gender, isExpanded: true,
                        dropdownColor: _darkCard,
                        style: const TextStyle(color: _text, fontSize: 13),
                        iconEnabledColor: _muted,
                        items: const [
                          DropdownMenuItem(value: 'male',   child: Text('Masculino')),
                          DropdownMenuItem(value: 'female', child: Text('Femenino')),
                          DropdownMenuItem(value: 'other',  child: Text('Otro')),
                        ],
                        onChanged: (v) => setState(() => _gender = v!),
                      ),
                    ),
                  ),
                ])),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('Años campo', style: TextStyle(color: _text, fontSize: 12.5, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 4),
                    Text('(opcional)', style: TextStyle(color: _muted, fontSize: 11)),
                  ]),
                  const SizedBox(height: 6),
                  _AuthField(ctrl: _expCtrl, hint: 'Ej: 5', icon: Icons.grass_rounded, type: TextInputType.number),
                ])),
              ]),
              const SizedBox(height: 26),

              _GreenButton(label: 'Crear Cuenta', icon: Icons.person_add_rounded, loading: _loading, onTap: _loading ? null : _register),
              const SizedBox(height: 18),

              Center(child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: RichText(text: const TextSpan(
                  text: '¿Ya tienes cuenta? ',
                  style: TextStyle(color: _muted, fontSize: 12.5),
                  children: [TextSpan(text: 'Inicia sesión aquí', style: TextStyle(color: _green, fontWeight: FontWeight.w700))],
                )),
              )),
            ]),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  VERIFY SCREEN
// ══════════════════════════════════════════════════════
class VerifyScreen extends StatefulWidget {
  final int userId;
  final String email;
  const VerifyScreen({super.key, required this.userId, required this.email});
  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _ctrls  = List.generate(6, (_) => TextEditingController());
  final List<FocusNode>             _focuses = List.generate(6, (_) => FocusNode());

  bool    _loading   = false;
  bool    _resending = false;
  String? _error;
  String? _success;
  int     _timeLeft  = 15 * 60; // 900 s

  late final AnimationController _ac;
  late final Animation<double>    _fadeIn;
  late final Animation<Offset>    _slideIn;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeIn  = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _slideIn = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeOut));
    _ac.forward();
    _startTimer();
    Future.delayed(const Duration(milliseconds: 950), () {
      if (mounted) _focuses[0].requestFocus();
    });
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _timeLeft--);
      return _timeLeft > 0;
    });
  }

  String get _timerText {
    final m = (_timeLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_timeLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get _code => _ctrls.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_code.length < 6) { setState(() => _error = 'Ingresa los 6 dígitos.'); return; }
    setState(() { _loading = true; _error = null; _success = null; });
    try {
      final res = await ApiService.verifyCode(userId: widget.userId, code: _code);
      if (!mounted) return;
      if (res['success'] == true) {
        Navigator.pushReplacementNamed(context, '/aves-corral');
      } else if (res['expired'] == true) {
        setState(() => _error = 'El código expiró. Reenvía uno nuevo.');
      } else {
        setState(() => _error = res['message'] ?? 'Código incorrecto.');
      }
    } catch (_) {
      setState(() => _error = 'No se pudo conectar.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() { _resending = true; _error = null; _success = null; });
    try {
      final res = await ApiService.resendCode(userId: widget.userId);
      if (!mounted) return;
      if (res['success'] == true) {
        setState(() { _success = 'Código reenviado a ${widget.email}'; _timeLeft = 15 * 60; });
        for (final c in _ctrls) c.clear();
        _focuses[0].requestFocus();
      } else {
        setState(() => _error = res['message'] ?? 'Error al reenviar.');
      }
    } catch (_) {
      setState(() => _error = 'No se pudo conectar.');
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  void dispose() {
    _ac.dispose();
    for (final c in _ctrls) c.dispose();
    for (final f in _focuses) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _dark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=1400',
            fit: BoxFit.cover,
            color: const Color(0xE6050905),
            colorBlendMode: BlendMode.multiply,
            errorBuilder: (_, __, ___) => Container(color: _dark),
          ),
          Container(decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xCC050905), Color(0x99050905)]),
          )),
          Positioned(top: -150, left: -150, child: _GlowCircle(size: 500, opacity: 0.06)),
          Positioned(bottom: -100, right: -100, child: _GlowCircle(size: 400, opacity: 0.04)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: FadeTransition(
                  opacity: _fadeIn,
                  child: SlideTransition(position: _slideIn, child: _buildCard()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    final allFilled = _code.length == 6;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 440),
      decoration: BoxDecoration(
        color: _darkCard, borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.55), blurRadius: 80, offset: const Offset(0, 40))],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Línea verde superior
          Positioned(top: 0, left: 60, right: 60,
            child: Container(height: 1, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.transparent, _green, Colors.transparent]),
            )),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 44, 32, 36),
            child: Column(children: [
              // ── Ícono animado (como .verify-icon-ring) ──
              _PulsingIcon(),
              const SizedBox(height: 18),

              const Text('PASO FINAL', style: TextStyle(color: _green, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 3.5)),
              const SizedBox(height: 10),
              const Text('Verifica tu correo', style: TextStyle(color: _text, fontSize: 24, fontWeight: FontWeight.w700, height: 1.1)),
              const SizedBox(height: 10),
              RichText(textAlign: TextAlign.center, text: TextSpan(
                style: const TextStyle(color: _muted, fontSize: 12.5, height: 1.65),
                children: [
                  const TextSpan(text: 'Ingresa el código de 6 dígitos que enviamos a\n'),
                  TextSpan(text: widget.email,
                      style: const TextStyle(color: _text, fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              )),
              const SizedBox(height: 28),

              if (_error != null) ...[_AlertBanner(text: _error!, isError: true), const SizedBox(height: 14)],
              if (_success != null) ...[_AlertBanner(text: _success!, isError: false), const SizedBox(height: 14)],

              // ── 6 cajas de dígitos (como .digit-input) ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) {
                  return _DigitBox(
                    ctrl: _ctrls[i],
                    focus: _focuses[i],
                    onChanged: (v) {
                      if (v.isNotEmpty && i < 5) _focuses[i + 1].requestFocus();
                      else if (v.isEmpty && i > 0) _focuses[i - 1].requestFocus();
                      setState(() {});
                    },
                  );
                }),
              ),
              const SizedBox(height: 24),

              // ── Botón verificar ──
              _GreenButton(
                label: 'Verificar cuenta',
                icon: Icons.shield_rounded,
                loading: _loading,
                onTap: (allFilled && !_loading) ? _verify : null,
                enabled: allFilled,
              ),
              const SizedBox(height: 16),

              // ── Separador ──
              Row(children: [
                Expanded(child: Container(height: 1, color: Colors.white.withOpacity(0.06))),
                Container(width: 4, height: 4, margin: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.1))),
                Expanded(child: Container(height: 1, color: Colors.white.withOpacity(0.06))),
              ]),
              const SizedBox(height: 16),

              // ── Timer (como .timer-badge) ──
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Expira en ', style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 12)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (_timeLeft <= 60 ? _danger : _green).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: (_timeLeft <= 60 ? _danger : _green).withOpacity(0.2)),
                  ),
                  child: Text(_timeLeft > 0 ? _timerText : 'Expirado',
                    style: TextStyle(
                      color: _timeLeft <= 60 ? _danger : _green,
                      fontWeight: FontWeight.w700, fontSize: 13,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )),
                ),
              ]),
              const SizedBox(height: 18),

              // ── Reenviar ──
              Text('¿No llegó el correo?', style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 12)),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _resending ? null : _resend,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _green.withOpacity(0.25)),
                  ),
                  child: _resending
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: _green, strokeWidth: 2))
                      : const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.refresh_rounded, color: _green, size: 15),
                          SizedBox(width: 6),
                          Text('Reenviar código', style: TextStyle(color: _green, fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ]),
                ),
              ),
              const SizedBox(height: 16),

              // ── Volver ──
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.arrow_back_rounded, color: Colors.white.withOpacity(0.18), size: 14),
                  const SizedBox(width: 5),
                  Text('Volver al registro', style: TextStyle(color: Colors.white.withOpacity(0.18), fontSize: 12)),
                ]),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  WIDGETS COMPARTIDOS
// ══════════════════════════════════════════════════════

class _GlowCircle extends StatelessWidget {
  final double size, opacity;
  const _GlowCircle({required this.size, required this.opacity});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: _green.withOpacity(opacity * 2), width: 1),
    ),
  );
}

class _LogoIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 60, height: 60,
    decoration: BoxDecoration(
      color: _greenDim, shape: BoxShape.circle,
      border: Border.all(color: _green.withOpacity(0.3)),
    ),
    child: const Icon(Icons.eco_rounded, color: _green, size: 28),
  );
}

class _PulsingIcon extends StatefulWidget {
  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}
class _PulsingIconState extends State<_PulsingIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double>   _pulse;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.0, end: 1.0).animate(_c);
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _greenDim,
          border: Border.all(color: _green.withOpacity(0.3)),
          boxShadow: [BoxShadow(color: _green.withOpacity(0.06 + _pulse.value * 0.1), blurRadius: 20 + _pulse.value * 20, spreadRadius: _pulse.value * 8)],
        ),
        child: Stack(children: [
          const Center(child: Icon(Icons.mark_email_unread_rounded, color: _green, size: 32)),
          Positioned(top: 8, right: 8, child: Container(
            width: 10, height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle, color: _green,
              boxShadow: [BoxShadow(color: _green, blurRadius: 6)],
            ),
          )),
        ]),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(text, style: const TextStyle(color: _text, fontSize: 12.5, fontWeight: FontWeight.w600)),
  );
}

class _AuthField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? type;
  final Widget? suffix;
  const _AuthField({required this.ctrl, required this.hint, required this.icon,
      this.obscure = false, this.type, this.suffix});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: _darkInput, borderRadius: BorderRadius.circular(10),
      border: Border.all(color: _border),
    ),
    child: Row(children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 13), child: Icon(icon, color: _muted, size: 18)),
      Expanded(child: TextField(
        controller: ctrl, obscureText: obscure, keyboardType: type,
        style: const TextStyle(color: _text, fontSize: 13.5),
        decoration: InputDecoration(
          hintText: hint, hintStyle: const TextStyle(color: _muted, fontSize: 13),
          border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      )),
      if (suffix != null) Padding(padding: const EdgeInsets.only(right: 13), child: suffix!),
    ]),
  );
}

class _GreenButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool loading;
  final VoidCallback? onTap;
  final bool enabled;
  const _GreenButton({required this.label, required this.icon, required this.loading, this.onTap, this.enabled = true});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: enabled && !loading ? _green : _green.withOpacity(0.35),
          borderRadius: BorderRadius.circular(10),
          boxShadow: (enabled && !loading) ? [BoxShadow(color: _green.withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 8))] : [],
        ),
        child: Center(child: loading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, color: const Color(0xFF060C06), size: 17),
                const SizedBox(width: 8),
                Text(label, style: const TextStyle(color: Color(0xFF060C06), fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
              ]),
        ),
      ),
    ),
  );
}

class _AlertBanner extends StatelessWidget {
  final String text;
  final bool isError;
  const _AlertBanner({required this.text, required this.isError});
  @override
  Widget build(BuildContext context) {
    final c = isError ? _danger : _green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withOpacity(0.25)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, color: c, size: 17),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(color: c, fontSize: 12.5, height: 1.5))),
      ]),
    );
  }
}

class _DigitBox extends StatelessWidget {
  final TextEditingController ctrl;
  final FocusNode focus;
  final void Function(String) onChanged;
  const _DigitBox({required this.ctrl, required this.focus, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44, height: 54,
      child: Container(
        decoration: BoxDecoration(
          color: _darkInput, borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: ctrl.text.isNotEmpty ? _green : (focus.hasFocus ? _green.withOpacity(0.6) : _border),
            width: ctrl.text.isNotEmpty || focus.hasFocus ? 1.5 : 1,
          ),
          boxShadow: focus.hasFocus ? [BoxShadow(color: _green.withOpacity(0.12), blurRadius: 12)] : [],
        ),
        child: TextField(
          controller: ctrl, focusNode: focus,
          textAlign: TextAlign.center, maxLength: 1,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: _green, fontSize: 20, fontWeight: FontWeight.w800),
          decoration: const InputDecoration(counterText: '', border: InputBorder.none),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
