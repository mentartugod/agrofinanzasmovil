import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

// ── Colores ───────────────────────────────────────────
const Color _bg       = Color(0xFF050905);
const Color _card     = Color(0xFF0C0F0C);
const Color _accent   = Color(0xFF8AC926);
const Color _text     = Color(0xFFE0E0E0);
const Color _muted    = Color(0xFF888888);
const Color _border   = Color(0x228AC926);
const Color _inputBg  = Color(0x0FFFFFFF);
const Color _danger   = Color(0xFFE74C3C);
const Color _success  = Color(0xFF2ECC71);
const Color _warning  = Color(0xFFE67E22);

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});
  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen>
    with SingleTickerProviderStateMixin {
  // Controladores
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _expCtrl   = TextEditingController();

  Map<String, dynamic>? _user;
  DateTime? _birthDate;
  String    _gender       = '';
  bool      _saving       = false;
  bool      _deleting     = false;
  bool      _sendingCode  = false;
  bool      _codeSent     = false;
  String?   _successMsg;
  String?   _errorMsg;
  String?   _warningMsg;
  int       _activeTip    = 0;

  // 6 dígitos para eliminar cuenta
  final List<TextEditingController> _deleteCtrls  = List.generate(6, (_) => TextEditingController());
  final List<FocusNode>             _deleteFocuses = List.generate(6, (_) => FocusNode());

  // Animación
  late final AnimationController _ac;
  late final Animation<double>    _fade;

  @override
  void initState() {
    super.initState();
    _ac   = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _ac.forward();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final u = await ApiService.getUser();
    if (mounted && u != null) {
      setState(() {
        _user    = u;
        _gender  = u['gender'] as String? ?? '';
        final bd = u['birth_date'] as String?;
        if (bd != null && bd.isNotEmpty) {
          try { _birthDate = DateTime.parse(bd); } catch (_) {}
        }
      });
    }
  }

  Future<void> _save() async {
    setState(() { _saving = true; _errorMsg = null; _successMsg = null; });
    try {
      final userId = _user?['id'];
      if (userId == null) { setState(() => _errorMsg = 'No se encontró el usuario.'); return; }

      final body = <String, dynamic>{};
      if (_nameCtrl.text.trim().isNotEmpty)  body['name']  = _nameCtrl.text.trim();
      if (_emailCtrl.text.trim().isNotEmpty) body['email'] = _emailCtrl.text.trim();
      if (_phoneCtrl.text.trim().isNotEmpty) body['phone'] = _phoneCtrl.text.trim();
      if (_expCtrl.text.trim().isNotEmpty)   body['experience_years'] = int.tryParse(_expCtrl.text.trim());
      if (_gender.isNotEmpty)                body['gender'] = _gender;
      if (_birthDate != null)                body['birth_date'] =
          '${_birthDate!.year}-${_birthDate!.month.toString().padLeft(2,'0')}-${_birthDate!.day.toString().padLeft(2,'0')}';

      if (body.isEmpty) {
        setState(() => _successMsg = 'No realizaste ningún cambio.');
        return;
      }

      final res = await ApiService.post('users/$userId/update-profile', body);
      if (!mounted) return;

      if (res['success'] == true) {
        await ApiService.saveUser(Map<String, dynamic>.from(res['user']));
        setState(() {
          _user = res['user'];
          _successMsg = 'Perfil actualizado correctamente.';
          _nameCtrl.clear(); _emailCtrl.clear();
          _phoneCtrl.clear(); _expCtrl.clear();
        });
      } else {
        final errors = res['errors'];
        setState(() => _errorMsg = errors != null
            ? (errors as Map).values.map((e) => e is List ? e.first : e.toString()).join('\n')
            : res['message'] ?? 'Error al actualizar.');
      }
    } catch (_) {
      setState(() => _errorMsg = 'No se pudo conectar al servidor.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _sendDeleteCode() async {
    setState(() { _sendingCode = true; _errorMsg = null; });
    try {
      final userId = _user?['id'];
      final res = await ApiService.post('users/$userId/send-delete-code', {});
      if (!mounted) return;
      if (res['success'] == true) {
        setState(() { _codeSent = true; _warningMsg = 'Código enviado a ${_user?['email']}'; });
      } else {
        setState(() => _errorMsg = res['message'] ?? 'Error al enviar código.');
      }
    } catch (_) {
      setState(() => _errorMsg = 'No se pudo conectar.');
    } finally {
      if (mounted) setState(() => _sendingCode = false);
    }
  }

  Future<void> _deleteAccount() async {
    final code = _deleteCtrls.map((c) => c.text).join();
    if (code.length < 6) return;
    setState(() { _deleting = true; _errorMsg = null; });
    try {
      final userId = _user?['id'];
      final res = await ApiService.delete('users/$userId?code=$code');
      if (!mounted) return;
      if (res['success'] == true) {
        await ApiService.clearToken();
        await ApiService.clearUser();
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      } else {
        setState(() => _errorMsg = res['message'] ?? 'Código incorrecto.');
      }
    } catch (_) {
      setState(() => _errorMsg = 'No se pudo conectar.');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1995),
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(const Duration(days: 1)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(primary: _accent, onSurface: _text, surface: _card),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _birthDate = d);
  }

  @override
  void dispose() {
    _ac.dispose();
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _expCtrl.dispose();
    for (final c in _deleteCtrls)  c.dispose();
    for (final f in _deleteFocuses) f.dispose();
    super.dispose();
  }

  // ── UI ────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Partículas de fondo (como el canvas web)
          const _ParticlesBg(),
          // Contenido
          FadeTransition(
            opacity: _fade,
            child: CustomScrollView(
              slivers: [
                // AppBar
                SliverAppBar(
                  backgroundColor: _bg,
                  elevation: 0,
                  pinned: true,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: _text),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Row(children: [
                    const Icon(Icons.edit_rounded, color: _accent, size: 18),
                    const SizedBox(width: 8),
                    const Text('Editar Perfil',
                      style: TextStyle(color: _accent, fontSize: 17, fontWeight: FontWeight.w700)),
                  ]),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                  sliver: SliverList(delegate: SliverChildListDelegate([
                    // ── Panel tips (colapsable en mobile, como el aside web) ──
                    _TipsPanel(activeIndex: _activeTip),
                    const SizedBox(height: 16),
                    // ── Card principal ──
                    _buildFormCard(),
                    const SizedBox(height: 16),
                    // ── Zona de peligro ──
                    _buildDangerZone(),
                  ])),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    final user    = _user;
    final name    = user?['name']  as String? ?? '';
    final email   = user?['email'] as String? ?? '';
    final phone   = user?['phone'] as String? ?? '';
    final expY    = user?['experience_years']?.toString() ?? '';
    final photo   = user?['profile_photo'] as String?;

    return _Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Alertas ──
        if (_successMsg != null) _Alert(text: _successMsg!, type: _AlertType.success),
        if (_errorMsg   != null) _Alert(text: _errorMsg!,   type: _AlertType.error),
        if (_warningMsg != null) _Alert(text: _warningMsg!, type: _AlertType.warning),

        // ── Foto ──
        Center(child: Column(children: [
          GestureDetector(
            onTap: () {/* imagen: implementar image_picker si se desea */},
            child: Stack(alignment: Alignment.center, children: [
              Container(
                width: 110, height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _accent, width: 3),
                  boxShadow: [BoxShadow(color: _accent.withOpacity(0.3), blurRadius: 20)],
                ),
                child: ClipOval(
                  child: photo != null && photo.isNotEmpty
                      ? Image.network(photo, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _InitialsPhoto(name: name))
                      : _InitialsPhoto(name: name),
                ),
              ),
              Positioned.fill(child: ClipOval(
                child: Container(color: Colors.black45,
                  child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.camera_alt_rounded, color: _accent, size: 22),
                    SizedBox(height: 2),
                    Text('Cambiar', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
                  ]),
                ),
              )),
            ]),
          ),
          const SizedBox(height: 8),
          Text('JPG, PNG · Máx 2MB',
            style: TextStyle(color: _muted, fontSize: 11)),
        ])),
        const SizedBox(height: 24),

        // ── Campos ──
        _buildField('Nombre completo', Icons.person_outline_rounded, _nameCtrl,
            hint: name.isNotEmpty ? name : 'Juan Pérez', tipIndex: 0),
        _buildField('Correo electrónico', Icons.email_outlined, _emailCtrl,
            hint: email.isNotEmpty ? email : 'correo@ejemplo.com',
            type: TextInputType.emailAddress, tipIndex: 1),
        _buildField('Teléfono', Icons.phone_outlined, _phoneCtrl,
            hint: phone.isNotEmpty ? phone : '300 123 4567',
            type: TextInputType.phone, optional: true, tipIndex: 2),

        // Fecha nacimiento
        _Label('Fecha de nacimiento', optional: true),
        GestureDetector(
          onTap: () { setState(() => _activeTip = 3); _pickDate(); },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: _inputBg, borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Row(children: [
              const Icon(Icons.calendar_today_outlined, color: _accent, size: 16),
              const SizedBox(width: 10),
              Text(
                _birthDate != null
                    ? '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}'
                    : (user?['birth_date'] != null ? user!['birth_date'] : 'Seleccionar fecha'),
                style: TextStyle(color: _birthDate != null ? _text : _muted, fontSize: 14),
              ),
            ]),
          ),
        ),

        // Género + Experiencia en fila (como .field-row en web)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Label('Género', optional: true),
            GestureDetector(
              onTap: () => setState(() => _activeTip = 4),
              child: Container(
                margin: const EdgeInsets.only(bottom: 14, right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: _inputBg, borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _gender.isEmpty ? null : _gender,
                    hint: Text(_genderLabel(user?['gender']), style: const TextStyle(color: _muted, fontSize: 13)),
                    isExpanded: true,
                    dropdownColor: _card,
                    style: const TextStyle(color: _text, fontSize: 13),
                    iconEnabledColor: _muted,
                    items: const [
                      DropdownMenuItem(value: 'male',   child: Text('Masculino')),
                      DropdownMenuItem(value: 'female', child: Text('Femenino')),
                      DropdownMenuItem(value: 'other',  child: Text('Otro')),
                    ],
                    onChanged: (v) => setState(() => _gender = v ?? ''),
                  ),
                ),
              ),
            ),
          ])),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Label('Años en el campo', optional: true),
            Focus(
              onFocusChange: (f) { if (f) setState(() => _activeTip = 5); },
              child: Container(
                margin: const EdgeInsets.only(bottom: 14, left: 6),
                decoration: BoxDecoration(
                  color: _inputBg, borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: Row(children: [
                  Padding(padding: const EdgeInsets.only(left: 12),
                    child: const Icon(Icons.grass_rounded, color: _accent, size: 16)),
                  Expanded(child: TextField(
                    controller: _expCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(color: _text, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: expY.isNotEmpty ? expY : 'Ej: 5',
                      hintStyle: TextStyle(color: _muted, fontSize: 13),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                    ),
                  )),
                ]),
              ),
            ),
          ])),
        ]),

        // ── Botón guardar ──
        SizedBox(
          width: double.infinity,
          child: GestureDetector(
            onTap: _saving ? null : _save,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  _saving ? _accent.withOpacity(0.4) : const Color(0xFF8AC926),
                  _saving ? _accent.withOpacity(0.4) : const Color(0xFF99D98C),
                ]),
                borderRadius: BorderRadius.circular(10),
                boxShadow: _saving ? [] : [BoxShadow(color: _accent.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 4))],
              ),
              child: Center(child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.save_rounded, color: Colors.black, size: 17),
                      SizedBox(width: 8),
                      Text('Guardar Cambios',
                        style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w700)),
                    ])),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildDangerZone() {
    final isVerified = _user?['is_verified'] == true;
    final deleteCode = _deleteCtrls.map((c) => c.text).join();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _danger.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _danger.withOpacity(0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header zona de peligro
        Row(children: [
          const Icon(Icons.warning_amber_rounded, color: _danger, size: 18),
          const SizedBox(width: 8),
          const Text('ZONA DE PELIGRO',
            style: TextStyle(color: _danger, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
        ]),
        Divider(color: _danger.withOpacity(0.15), height: 24),

        Text(
          isVerified
              ? 'Al eliminar tu cuenta se cerrarán todos tus datos financieros. Tus comentarios en la comunidad quedarán como anónimos.'
              : 'Tu cuenta no está verificada. Puedes eliminarla directamente.',
          style: const TextStyle(color: _muted, fontSize: 12.5, height: 1.6),
        ),
        const SizedBox(height: 16),

        if (isVerified && !_codeSent) ...[
          // Paso 1: Pedir código
          GestureDetector(
            onTap: _sendingCode ? null : _sendDeleteCode,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: _danger.withOpacity(0.45)),
              ),
              child: Center(child: _sendingCode
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: _danger, strokeWidth: 2))
                  : const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.delete_outline_rounded, color: _danger, size: 17),
                      SizedBox(width: 8),
                      Text('Eliminar mi cuenta', style: TextStyle(color: _danger, fontSize: 14, fontWeight: FontWeight.w600)),
                    ])),
            ),
          ),
        ] else if (isVerified && _codeSent) ...[
          // Paso 2: Ingresar código
          Text('Ingresa el código de 6 dígitos enviado a tu correo:',
            style: TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (i) => _DeleteDigitBox(
              ctrl: _deleteCtrls[i],
              focus: _deleteFocuses[i],
              onChanged: (v) {
                if (v.isNotEmpty && i < 5) _deleteFocuses[i + 1].requestFocus();
                else if (v.isEmpty && i > 0) _deleteFocuses[i - 1].requestFocus();
                setState(() {});
              },
            )),
          ),
          const SizedBox(height: 14),
          // Confirmar
          GestureDetector(
            onTap: (deleteCode.length == 6 && !_deleting) ? _deleteAccount : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: deleteCode.length == 6
                    ? const LinearGradient(colors: [Color(0xFFC0392B), Color(0xFFE74C3C)])
                    : null,
                color: deleteCode.length < 6 ? _danger.withOpacity(0.15) : null,
                borderRadius: BorderRadius.circular(9),
                boxShadow: deleteCode.length == 6
                    ? [BoxShadow(color: _danger.withOpacity(0.35), blurRadius: 15, offset: const Offset(0, 4))]
                    : [],
              ),
              child: Center(child: _deleting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.delete_forever_rounded,
                        color: deleteCode.length == 6 ? Colors.white : _danger.withOpacity(0.4), size: 17),
                      const SizedBox(width: 8),
                      Text('Confirmar eliminación',
                        style: TextStyle(
                          color: deleteCode.length == 6 ? Colors.white : _danger.withOpacity(0.4),
                          fontSize: 14, fontWeight: FontWeight.w700)),
                    ])),
            ),
          ),
          const SizedBox(height: 8),
          // Reenviar
          GestureDetector(
            onTap: _sendDeleteCode,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _danger.withOpacity(0.2)),
              ),
              child: const Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.refresh_rounded, color: _danger, size: 15),
                SizedBox(width: 6),
                Text('Reenviar código', style: TextStyle(color: _danger, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ])),
            ),
          ),
        ] else ...[
          // Cuenta no verificada: eliminar directo
          GestureDetector(
            onTap: _deleting ? null : () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: _card,
                  title: const Text('¿Eliminar cuenta?', style: TextStyle(color: _text)),
                  content: const Text('Esta acción no se puede deshacer.',
                    style: TextStyle(color: _muted)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar', style: TextStyle(color: _muted))),
                    TextButton(onPressed: () => Navigator.pop(context, true),
                      child: const Text('Eliminar', style: TextStyle(color: _danger))),
                  ],
                ),
              );
              if (confirm == true) _deleteAccount();
            },
            child: Container(
              width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: _danger.withOpacity(0.45)),
              ),
              child: const Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.delete_outline_rounded, color: _danger, size: 17),
                SizedBox(width: 8),
                Text('Eliminar mi cuenta', style: TextStyle(color: _danger, fontSize: 14, fontWeight: FontWeight.w600)),
              ])),
            ),
          ),
        ],
      ]),
    );
  }

  // Helpers de UI
  Widget _buildField(String label, IconData icon, TextEditingController ctrl,
      {String? hint, TextInputType? type, bool optional = false, required int tipIndex}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Label(label, optional: optional),
      Focus(
        onFocusChange: (f) { if (f) setState(() => _activeTip = tipIndex); },
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: _inputBg, borderRadius: BorderRadius.circular(9),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Row(children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 13),
              child: Icon(icon, color: _accent, size: 16)),
            Expanded(child: TextField(
              controller: ctrl, keyboardType: type,
              style: const TextStyle(color: _text, fontSize: 14),
              decoration: InputDecoration(
                hintText: hint, hintStyle: const TextStyle(color: _muted, fontStyle: FontStyle.italic, fontSize: 13),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            )),
          ]),
        ),
      ),
    ]);
  }

  String _genderLabel(dynamic g) {
    if (g == 'male')   return 'Masculino';
    if (g == 'female') return 'Femenino';
    if (g == 'other')  return 'Otro';
    return 'Sin cambiar...';
  }
}

// ══════════════════════════════════════════════════════
//  PANEL DE TIPS (como el aside web)
// ══════════════════════════════════════════════════════
class _TipsPanel extends StatelessWidget {
  final int activeIndex;
  const _TipsPanel({required this.activeIndex});

  static const _tips = [
    (Icons.person_rounded,        'Nombre completo',        'Usa tu nombre real para que otros agricultores puedan reconocerte.'),
    (Icons.email_outlined,        'Correo electrónico',     'Te enviamos alertas de precios y recomendaciones a este correo.'),
    (Icons.phone_outlined,        'Teléfono',               'Opcional pero útil para notificaciones de emergencia climática.'),
    (Icons.calendar_today_rounded,'Fecha de nacimiento',    'Personalizamos recomendaciones según tu etapa de vida productiva.'),
    (Icons.wc_rounded,            'Género',                 'Ayuda a generar estadísticas de inclusión en el sector agrícola.'),
    (Icons.grass_rounded,         'Años en el campo',       'Con más experiencia, las recomendaciones serán más avanzadas.'),
  ];

  @override
  Widget build(BuildContext context) {
    final tip = _tips[activeIndex];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withOpacity(0.15)),
      ),
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: _accent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(tip.$1, color: _accent, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.lightbulb_outline_rounded, color: _accent, size: 13),
            const SizedBox(width: 5),
            Text(tip.$2, style: const TextStyle(color: _text, fontSize: 12.5, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 3),
          Text(tip.$3, style: const TextStyle(color: _muted, fontSize: 11.5, height: 1.4)),
        ])),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════
//  WIDGETS REUTILIZABLES
// ══════════════════════════════════════════════════════
class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.1)),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 30, offset: const Offset(0, 10))],
    ),
    child: child,
  );
}

class _Label extends StatelessWidget {
  final String text;
  final bool optional;
  const _Label(this.text, {this.optional = false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(children: [
      Text(text, style: const TextStyle(color: Color(0xFFBBBBBB), fontSize: 12.5, fontWeight: FontWeight.w600)),
      if (optional) ...[
        const SizedBox(width: 6),
        const Text('(opcional)', style: TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w400)),
      ],
    ]),
  );
}

enum _AlertType { success, error, warning }

class _Alert extends StatelessWidget {
  final String text;
  final _AlertType type;
  const _Alert({required this.text, required this.type});
  @override
  Widget build(BuildContext context) {
    final c = type == _AlertType.success ? _success
            : type == _AlertType.error   ? _danger
            :                              _warning;
    final icon = type == _AlertType.success ? Icons.check_circle_outline_rounded
               : type == _AlertType.error   ? Icons.error_outline_rounded
               :                              Icons.mail_outline_rounded;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: c.withOpacity(0.35)),
      ),
      child: Row(children: [
        Icon(icon, color: c, size: 17),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(color: c, fontSize: 12.5, height: 1.5))),
      ]),
    );
  }
}

class _InitialsPhoto extends StatelessWidget {
  final String name;
  const _InitialsPhoto({required this.name});
  @override
  Widget build(BuildContext context) {
    final initials = name.trim().split(' ').take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();
    return Container(
      color: _accent.withOpacity(0.15),
      child: Center(child: Text(initials.isNotEmpty ? initials : '?',
        style: const TextStyle(color: _accent, fontSize: 36, fontWeight: FontWeight.w700))),
    );
  }
}

class _DeleteDigitBox extends StatelessWidget {
  final TextEditingController ctrl;
  final FocusNode focus;
  final void Function(String) onChanged;
  const _DeleteDigitBox({required this.ctrl, required this.focus, required this.onChanged});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 44, height: 52,
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ctrl.text.isNotEmpty ? _danger : _danger.withOpacity(0.25),
          width: ctrl.text.isNotEmpty ? 2 : 1,
        ),
      ),
      child: TextField(
        controller: ctrl, focusNode: focus,
        textAlign: TextAlign.center, maxLength: 1,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(color: _danger, fontSize: 20, fontWeight: FontWeight.w800),
        decoration: const InputDecoration(counterText: '', border: InputBorder.none),
        onChanged: onChanged,
      ),
    ),
  );
}

// ── Fondo de partículas ───────────────────────────────
class _ParticlesBg extends StatefulWidget {
  const _ParticlesBg();
  @override
  State<_ParticlesBg> createState() => _ParticlesBgState();
}

class _ParticlesBgState extends State<_ParticlesBg> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  final List<_Particle> _particles = List.generate(55, (_) => _Particle());

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat();
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, __) {
      for (final p in _particles) p.update();
      return CustomPaint(
        painter: _ParticlesPainter(_particles),
        child: const SizedBox.expand(),
      );
    },
  );
}

class _Particle {
  double x = 0, y = 0, r = 0, dx = 0, dy = 0, alpha = 0, dAlpha = 0;
  bool _init = false;

  _Particle() { _reset(); }

  void _reset() {
    x      = (800 * _r()).toDouble();
    y      = (1600 * _r()).toDouble();
    r      = _r() * 2.5 + 0.5;
    dx     = (_r() - 0.5) * 0.4;
    dy     = (_r() - 0.5) * 0.4;
    alpha  = _r() * 0.5 + 0.15;
    dAlpha = (_r() - 0.5) * 0.004;
    _init  = true;
  }

  double _r() => (DateTime.now().microsecondsSinceEpoch % 1000) / 1000.0;

  void update() {
    if (!_init) _reset();
    x += dx; y += dy; alpha += dAlpha;
    if (alpha <= 0.05 || alpha >= 0.65) dAlpha *= -1;
    if (x < 0 || x > 800)  dx *= -1;
    if (y < 0 || y > 1600) dy *= -1;
  }
}

class _ParticlesPainter extends CustomPainter {
  final List<_Particle> particles;
  _ParticlesPainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      paint.color = Color.fromRGBO(138, 201, 38, p.alpha.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(p.x % size.width, p.y % size.height), p.r, paint);
    }
    // Líneas de conexión (como en la web)
    for (int i = 0; i < particles.length; i++) {
      for (int j = i + 1; j < particles.length; j++) {
        final pi = particles[i], pj = particles[j];
        final ox = pi.x % size.width,  oy = pi.y % size.height;
        final qx = pj.x % size.width, qy = pj.y % size.height;
        final dist = ((ox - qx) * (ox - qx) + (oy - qy) * (oy - qy));
        if (dist < 10000) {
          paint.color = Color.fromRGBO(138, 201, 38, (0.06 * (1 - dist / 10000)).clamp(0, 1));
          paint.strokeWidth = 0.5;
          canvas.drawLine(Offset(ox, oy), Offset(qx, qy), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter old) => true;
}
