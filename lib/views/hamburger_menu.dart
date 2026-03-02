import 'package:flutter/material.dart';
import '../services/api_service.dart';

// ── Colores del tema ──────────────────────────────────
const Color _bg      = Color(0xFF0E1109);
const Color _card    = Color(0xFF161C0D);
const Color _accent  = Color(0xFF8AC926);
const Color _cream   = Color(0xFFEAF2D7);
const Color _muted   = Color(0x72EAF2D7);
const Color _border  = Color(0x228AC926);
const Color _danger  = Color(0xFFE74C3C);

class HamburgerMenu extends StatefulWidget {
  const HamburgerMenu({super.key});
  @override
  State<HamburgerMenu> createState() => _HamburgerMenuState();
}

class _HamburgerMenuState extends State<HamburgerMenu> {
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final u = await ApiService.getUser();
    if (mounted) setState(() => _user = u);
  }

  void _openDrawer(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'menu',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim, _, __) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: _DrawerContent(user: _user),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openDrawer(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ProfileAvatar(user: _user, size: 36),
          const SizedBox(width: 8),
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border),
            ),
            child: const Icon(Icons.menu_rounded, color: _cream, size: 20),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  AVATAR
// ══════════════════════════════════════════════════════
class _ProfileAvatar extends StatelessWidget {
  final Map<String, dynamic>? user;
  final double size;
  const _ProfileAvatar({required this.user, required this.size});

  @override
  Widget build(BuildContext context) {
    final photoUrl = user?['profile_photo'] as String?;
    final name     = user?['name'] as String? ?? '';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join()
        : '?';

    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _accent.withOpacity(0.5), width: 2),
        boxShadow: [BoxShadow(color: _accent.withOpacity(0.2), blurRadius: 8)],
      ),
      child: ClipOval(
        child: photoUrl != null && photoUrl.isNotEmpty
            ? Image.network(photoUrl, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _Initials(initials: initials, size: size))
            : _Initials(initials: initials, size: size),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  final String initials;
  final double size;
  const _Initials({required this.initials, required this.size});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    color: _accent.withOpacity(0.15),
    child: Center(child: Text(initials,
      style: TextStyle(color: _accent, fontSize: size * 0.35, fontWeight: FontWeight.w700))),
  );
}

// ══════════════════════════════════════════════════════
//  DRAWER
// ══════════════════════════════════════════════════════
class _DrawerContent extends StatefulWidget {
  final Map<String, dynamic>? user;
  const _DrawerContent({required this.user});
  @override
  State<_DrawerContent> createState() => _DrawerContentState();
}

class _DrawerContentState extends State<_DrawerContent> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user     = widget.user;
    final name     = user?['name']  as String? ?? 'Agricultor';
    final email    = user?['email'] as String? ?? '';
    final expYears = user?['experience_years'];

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.78,
        height: double.infinity,
        decoration: BoxDecoration(
          color: _bg,
          border: Border(left: BorderSide(color: _border)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 30)],
        ),
        child: SafeArea(
          child: Column(children: [
            // ── Header perfil ──
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: BoxDecoration(
                color: _card,
                border: Border(bottom: BorderSide(color: _border)),
              ),
              child: Column(children: [
                Row(children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close_rounded, color: _muted, size: 22),
                  ),
                  const Spacer(),
                  _ProfileAvatar(user: user, size: 56),
                ]),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: const TextStyle(color: _cream, fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(email, style: const TextStyle(color: _muted, fontSize: 12)),
                    if (expYears != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: _accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: _border),
                        ),
                        child: Text('$expYears años en el campo',
                          style: const TextStyle(color: _accent, fontSize: 10.5, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ]),
                ),
                const SizedBox(height: 14),
                // Botón editar perfil
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/perfil');
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _border),
                      color: _accent.withOpacity(0.06),
                    ),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.edit_rounded, color: _accent, size: 15),
                      SizedBox(width: 7),
                      Text('Editar perfil',
                        style: TextStyle(color: _accent, fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
              ]),
            ),

            // ── Nav items ──
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                children: [
                  _SectionLabel('MÓDULOS'),
                  _NavItem(icon: Icons.egg_alt_rounded,   label: 'Aves de Corral', route: '/aves-corral'),
                  _NavItem(icon: Icons.pets_rounded,      label: 'Ganado Vacuno',  route: '/ganado-vacuno'),
                  _NavItem(icon: Icons.eco_rounded,       label: 'Aguacate',       route: '/aguacate'),
                  _NavItem(icon: Icons.coffee_rounded,    label: 'Café',           route: '/cafe'),
                  const SizedBox(height: 8),
                  _SectionLabel('FINANZAS'),
                  _NavItem(icon: Icons.account_balance_wallet_rounded,
                  label: 'Mis Finanzas', route: '/finanzas'),
                  const SizedBox(height: 8),
                  _SectionLabel('COMUNIDAD'),
                  _NavItem(icon: Icons.people_rounded,
                    label: 'Comunidad', route: '/comunidad'),
                ],
              ),
            ),

            // ── Cerrar sesión ──
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: _border))),
              child: GestureDetector(
                onTap: _loggingOut ? null : _logout,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: _danger.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _danger.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: _loggingOut
                        ? const SizedBox(width: 18, height: 18,
                            child: CircularProgressIndicator(color: _danger, strokeWidth: 2))
                        : const Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.logout_rounded, color: _danger, size: 17),
                            SizedBox(width: 8),
                            Text('Cerrar sesión',
                              style: TextStyle(color: _danger, fontSize: 14, fontWeight: FontWeight.w700)),
                          ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
    child: Text(text, style: const TextStyle(
      color: _muted, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 2)),
  );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label, route;
  final bool disabled;
  const _NavItem({required this.icon, required this.label,
      required this.route, this.disabled = false});

  @override
  Widget build(BuildContext context) {
    final isCurrent = ModalRoute.of(context)?.settings.name == route;
    return GestureDetector(
      onTap: disabled ? null : () {
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isCurrent ? _accent.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isCurrent ? _border : Colors.transparent),
        ),
        child: Row(children: [
          Icon(icon,
            color: disabled ? _muted.withOpacity(0.3) : (isCurrent ? _accent : _muted),
            size: 19),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: TextStyle(
            color: disabled ? _muted.withOpacity(0.3) : (isCurrent ? _accent : _cream),
            fontSize: 14,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
          ))),
          if (disabled) Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: _muted.withOpacity(0.06),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text('Pronto', style: TextStyle(
              color: _muted.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.w600)),
          ),
          if (!disabled && isCurrent) Container(
            width: 6, height: 6,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: _accent)),
        ]),
      ),
    );
  }
}