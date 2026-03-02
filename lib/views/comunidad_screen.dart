import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../views/hamburger_menu.dart';

// ── Colores ───────────────────────────────────────────
const Color _bg      = Color(0xFF0D0F0A);
const Color _surface = Color(0xFF141710);
const Color _card    = Color(0xFF1A1E14);
const Color _accent  = Color(0xFF8AC926);
const Color _text    = Color(0xFFDDE8C8);
const Color _muted   = Color(0xFF7A8A6A);
const Color _border  = Color(0x1F8AC926);
const Color _borderH = Color(0x598AC926);

const _catColors = {
  'recomendacion': Color(0xFF8AC926),
  'opinion':       Color(0xFF3B82F6),
  'duda':          Color(0xFFF59E0B),
  'problema':      Color(0xFFEF4444),
};

const _catLabels = {
  'recomendacion': 'Recomendación',
  'opinion':       'Opinión',
  'duda':          'Duda',
  'problema':      'Problema',
};

// ══════════════════════════════════════════════════════
//  PANTALLA PRINCIPAL
// ══════════════════════════════════════════════════════
class ComunidadScreen extends StatefulWidget {
  const ComunidadScreen({super.key});
  @override
  State<ComunidadScreen> createState() => _ComunidadScreenState();
}

class _ComunidadScreenState extends State<ComunidadScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  late final Animation<double>    _fade;

  List<Map<String, dynamic>> _posts  = [];
  Map<String, dynamic>?      _user;
  String  _filter  = 'all';
  bool    _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ac   = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _loadData();
  }

  Future<void> _loadData() async {
  setState(() { _loading = true; _error = null; });
  try {
    _user = await ApiService.getUser();
    final dynamic res = await ApiService.get('recommendations');
    if (!mounted) return;

    List<dynamic> raw = [];
    if (res is List) {
      raw = res;
    } else if (res is Map && res['data'] is List) {
      raw = res['data'] as List;
    } else if (res is Map && res['recommendations'] is List) {
      raw = res['recommendations'] as List;
    }

    setState(() {
      _posts = raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    });
  } catch (e) {
  print("ERROR REAL: $e");
  if (mounted) setState(() => _error = e.toString());
} finally {
    if (mounted) { setState(() => _loading = false); _ac.forward(from: 0); }
  }
}

  List<Map<String, dynamic>> get _filtered {
    if (_filter == 'all') return _posts;
    return _posts.where((p) => p['category'] == _filter).toList();
  }

  int get _uniqueUsers {
    final ids = _posts.map((p) => p['user']?['id']).whereType<dynamic>().toSet();
    return ids.length;
  }

  @override
  void dispose() { _ac.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg, elevation: 0,
        title: Row(children: [
          Container(width: 30, height: 30,
            decoration: BoxDecoration(color: _accent, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.eco_rounded, color: Color(0xFF0D0F0A), size: 17)),
          const SizedBox(width: 10),
          const Text('Comunidad', style: TextStyle(color: _accent, fontSize: 17, fontWeight: FontWeight.w800)),
        ]),
        actions: const [HamburgerMenu(), SizedBox(width: 16)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _accent))
          : _error != null
              ? _ErrorState(message: _error!, onRetry: _loadData)
              : FadeTransition(
                  opacity: _fade,
                  child: RefreshIndicator(
                    color: _accent, backgroundColor: _card,
                    onRefresh: _loadData,
                    child: CustomScrollView(slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        sliver: SliverList(delegate: SliverChildListDelegate([
                          // ── Stats ──
                          _buildStats(),
                          const SizedBox(height: 16),
                          // ── Compose ──
                          _ComposeBox(user: _user, onPosted: _loadData),
                          const SizedBox(height: 14),
                          // ── Filtros ──
                          _buildFilters(),
                          const SizedBox(height: 14),
                          // ── Feed ──
                          ..._buildFeed(),
                        ])),
                      ),
                    ]),
                  ),
                ),
    );
  }

  Widget _buildStats() => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Row(children: [
      _StatChip(icon: Icons.forum_rounded,  value: '${_posts.length}',  label: 'Publicaciones'),
      const SizedBox(width: 10),
      _StatChip(icon: Icons.people_rounded, value: '$_uniqueUsers', label: 'Participantes'),
    ]),
  );

  Widget _buildFilters() {
    final filters = ['all', ..._catColors.keys];
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 7),
        itemBuilder: (_, i) {
          final f = filters[i];
          final isAll = f == 'all';
          final color = isAll ? _accent : _catColors[f]!;
          final active = _filter == f;
          return GestureDetector(
            onTap: () => setState(() => _filter = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: active ? color : _border),
              ),
              child: Text(
                isAll ? 'Todos' : _catLabels[f]!,
                style: TextStyle(
                  color: active ? (isAll ? const Color(0xFF0D0F0A) : Colors.white) : _muted,
                  fontSize: 11.5, fontWeight: active ? FontWeight.w700 : FontWeight.w500),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildFeed() {
    final posts = _filtered;
    if (posts.isEmpty) return [_EmptyState()];
    return posts.map((p) => _PostCard(
      post: p, currentUser: _user,
      onReplyPosted: _loadData,
    )).toList();
  }
}

// ══════════════════════════════════════════════════════
//  STAT CHIP
// ══════════════════════════════════════════════════════
class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _StatChip({required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: _card, borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _border),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: _accent, size: 15),
      const SizedBox(width: 7),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
    ]),
  );
}

// ══════════════════════════════════════════════════════
//  COMPOSE BOX
// ══════════════════════════════════════════════════════
class _ComposeBox extends StatefulWidget {
  final Map<String, dynamic>? user;
  final VoidCallback onPosted;
  const _ComposeBox({required this.user, required this.onPosted});
  @override
  State<_ComposeBox> createState() => _ComposeBoxState();
}

class _ComposeBoxState extends State<_ComposeBox> {
  final _textCtrl = TextEditingController();
  String _category = 'recomendacion';
  bool   _posting  = false;
  String? _error;

  @override
  void dispose() { _textCtrl.dispose(); super.dispose(); }

  Future<void> _post() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) { setState(() => _error = 'Escribe algo antes de publicar.'); return; }
    setState(() { _posting = true; _error = null; });
    try {
      final userId = widget.user?['id'];
      final res = await ApiService.post('recommendations', {
        'user_id':  userId,
        'text':     text,
        'category': _category,
      });
      if (!mounted) return;
      if (res['success'] == true || res['data'] != null || res['id'] != null) {
        _textCtrl.clear();
        setState(() => _category = 'recomendacion');
        widget.onPosted();
      } else {
        setState(() => _error = res['message'] ?? 'Error al publicar.');
      }
    } catch (_) {
      setState(() => _error = 'No se pudo conectar.');
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name  = widget.user?['name'] as String? ?? '';
    final photo = widget.user?['profile_photo'] as String?;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header con avatar
        Row(children: [
          _Avatar(photo: photo, name: name, size: 38),
          const SizedBox(width: 10),
          Text('¿Qué quieres compartir hoy?',
            style: TextStyle(color: _muted, fontSize: 13, fontWeight: FontWeight.w500)),
        ]),
        const SizedBox(height: 12),

        if (_error != null) _AlertBox(text: _error!),

        // Textarea
        Container(
          decoration: BoxDecoration(
            color: _surface, borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          child: TextField(
            controller: _textCtrl, maxLines: 4,
            style: const TextStyle(color: _text, fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'Escribe tu recomendación, duda u opinión con la comunidad...',
              hintStyle: TextStyle(color: Color(0xFF4A5A3A), fontSize: 12.5),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(14),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Selector categoría
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: _catColors.keys.map((cat) {
            final active = _category == cat;
            final color  = _catColors[cat]!;
            return GestureDetector(
              onTap: () => setState(() => _category = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: active ? color.withOpacity(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: active ? color : _border),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 7, height: 7,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(_catLabels[cat]!, style: TextStyle(
                    color: active ? color : _muted, fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
              ),
            );
          }).toList()),
        ),
        const SizedBox(height: 12),

        // Botón publicar
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: _posting ? null : _post,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
              decoration: BoxDecoration(
                gradient: _posting ? null : const LinearGradient(
                  colors: [Color(0xFF8AC926), Color(0xFFA8E050)]),
                color: _posting ? _accent.withOpacity(0.4) : null,
                borderRadius: BorderRadius.circular(8),
                boxShadow: _posting ? [] : [BoxShadow(color: _accent.withOpacity(0.3), blurRadius: 14, offset: const Offset(0, 4))],
              ),
              child: _posting
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.send_rounded, color: Color(0xFF0D0F0A), size: 15),
                      SizedBox(width: 7),
                      Text('Publicar', style: TextStyle(color: Color(0xFF0D0F0A), fontSize: 13, fontWeight: FontWeight.w700)),
                    ]),
            ),
          ),
        ),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════
//  POST CARD
// ══════════════════════════════════════════════════════
class _PostCard extends StatefulWidget {
  final Map<String, dynamic>  post;
  final Map<String, dynamic>? currentUser;
  final VoidCallback onReplyPosted;
  const _PostCard({required this.post, required this.currentUser, required this.onReplyPosted});
  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  bool _showReply = false;

  @override
  Widget build(BuildContext context) {
    final post     = widget.post;
    final category = post['category'] as String? ?? 'recomendacion';
    final color    = _catColors[category] ?? _accent;
    final author   = post['user'] as Map? ?? {};
    final name     = author['name'] as String? ?? 'Anónimo';
    final photo    = author['profile_photo'] as String?;
    final text     = post['text'] as String? ?? '';
    final replies  = (post['replies'] as List? ?? []).cast<Map<String, dynamic>>();
    final date     = _formatDate(post['created_at'] ?? post['date'] ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Header ──
            Row(children: [
              _Avatar(photo: photo, name: name, size: 40),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                Text(date, style: const TextStyle(color: _muted, fontSize: 11)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(_catLabels[category] ?? category,
                  style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 12),

            // ── Texto ──
            Text(text, style: const TextStyle(color: _text, fontSize: 13, height: 1.7)),
            const SizedBox(height: 12),

            // ── Footer ──
            Row(children: [
              Icon(Icons.reply_rounded, color: _accent, size: 14),
              const SizedBox(width: 5),
              Text('${replies.length} ${replies.length == 1 ? 'respuesta' : 'respuestas'}',
                style: const TextStyle(color: _muted, fontSize: 11.5)),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showReply = !_showReply),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: _showReply ? _accent.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _showReply ? _accent : _border),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.reply_rounded, color: _showReply ? _accent : _muted, size: 13),
                    const SizedBox(width: 5),
                    Text('Responder', style: TextStyle(
                      color: _showReply ? _accent : _muted, fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ]),
          ]),
        ),

        // ── Reply Form ──
        if (_showReply)
          _ReplyForm(
            postId: post['id'],
            user: widget.currentUser,
            onPosted: () { setState(() => _showReply = false); widget.onReplyPosted(); },
          ),

        // ── Replies ──
        if (replies.isNotEmpty) ...[
          Divider(color: Colors.white.withOpacity(0.05), height: 1),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: replies.map((r) => _ReplyBubble(reply: r)).toList()),
          ),
        ],
      ]),
    );
  }

  String _formatDate(String raw) {
    if (raw.isEmpty) return '';
    try {
      final d = DateTime.parse(raw).toLocal();
      final now = DateTime.now();
      final diff = now.difference(d);
      if (diff.inMinutes < 1)  return 'Hace un momento';
      if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
      if (diff.inHours < 24)   return 'Hace ${diff.inHours} h';
      if (diff.inDays < 7)     return 'Hace ${diff.inDays} días';
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) { return raw; }
  }
}

// ══════════════════════════════════════════════════════
//  REPLY FORM
// ══════════════════════════════════════════════════════
class _ReplyForm extends StatefulWidget {
  final dynamic postId;
  final Map<String, dynamic>? user;
  final VoidCallback onPosted;
  const _ReplyForm({required this.postId, required this.user, required this.onPosted});
  @override
  State<_ReplyForm> createState() => _ReplyFormState();
}

class _ReplyFormState extends State<_ReplyForm> {
  final _ctrl = TextEditingController();
  bool _posting = false;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _post() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _posting = true);
    try {
      final userId = widget.user?['id'];
      await ApiService.post('recommendations', {
        'user_id':   userId,
        'text':      text,
        'category':  'recomendacion',
        'parent_id': widget.postId,
      });
      if (mounted) widget.onPosted();
    } catch (_) {} finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name  = widget.user?['name'] as String? ?? '';
    final photo = widget.user?['profile_photo'] as String?;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Avatar(photo: photo, name: name, size: 30),
          const SizedBox(width: 10),
          Expanded(child: Container(
            decoration: BoxDecoration(
              color: _card, borderRadius: BorderRadius.circular(9),
              border: Border.all(color: _border),
            ),
            child: TextField(
              controller: _ctrl, maxLines: 3,
              style: const TextStyle(color: _text, fontSize: 12.5),
              decoration: const InputDecoration(
                hintText: 'Escribe una respuesta...',
                hintStyle: TextStyle(color: _muted, fontSize: 12),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(10),
              ),
            ),
          )),
        ]),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: _posting ? null : _post,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: _posting ? _accent.withOpacity(0.4) : _accent,
                borderRadius: BorderRadius.circular(7),
              ),
              child: _posting
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.send_rounded, color: Color(0xFF0D0F0A), size: 13),
                      SizedBox(width: 5),
                      Text('Responder', style: TextStyle(color: Color(0xFF0D0F0A), fontSize: 12, fontWeight: FontWeight.w700)),
                    ]),
            ),
          ),
        ),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════
//  REPLY BUBBLE
// ══════════════════════════════════════════════════════
class _ReplyBubble extends StatelessWidget {
  final Map<String, dynamic> reply;
  const _ReplyBubble({required this.reply});

  @override
  Widget build(BuildContext context) {
    final author = reply['user'] as Map? ?? {};
    final name   = author['name'] as String? ?? 'Anónimo';
    final photo  = author['profile_photo'] as String?;
    final text   = reply['text'] as String? ?? '';
    final date   = _fmt(reply['created_at'] ?? '');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Avatar(photo: photo, name: name, size: 30),
        const SizedBox(width: 9),
        Expanded(child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _surface, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(name, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Text(date, style: const TextStyle(color: _muted, fontSize: 10.5)),
            ]),
            const SizedBox(height: 5),
            Text(text, style: const TextStyle(color: _text, fontSize: 12.5, height: 1.6)),
          ]),
        )),
      ]),
    );
  }

  String _fmt(String raw) {
    if (raw.isEmpty) return '';
    try {
      final d    = DateTime.parse(raw).toLocal();
      final diff = DateTime.now().difference(d);
      if (diff.inMinutes < 1)  return 'Ahora';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m';
      if (diff.inHours < 24)   return '${diff.inHours}h';
      return '${d.day}/${d.month}';
    } catch (_) { return ''; }
  }
}

// ══════════════════════════════════════════════════════
//  AVATAR
// ══════════════════════════════════════════════════════
class _Avatar extends StatelessWidget {
  final String? photo;
  final String  name;
  final double  size;
  const _Avatar({required this.photo, required this.name, required this.size});

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().split(' ').take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _accent, width: 1.5),
        boxShadow: [BoxShadow(color: _accent.withOpacity(0.25), blurRadius: 8)],
      ),
      child: ClipOval(
        child: photo != null && photo!.isNotEmpty
            ? Image.network(photo!, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _initials(initials, size))
            : _initials(initials, size),
      ),
    );
  }

  Widget _initials(String i, double s) => Container(
    color: _accent.withOpacity(0.12),
    child: Center(child: Text(i.isNotEmpty ? i : '?',
      style: TextStyle(color: _accent, fontSize: s * 0.35, fontWeight: FontWeight.w700))),
  );
}

// ══════════════════════════════════════════════════════
//  MISC
// ══════════════════════════════════════════════════════
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(40),
    decoration: BoxDecoration(
      color: _card, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _border, style: BorderStyle.solid),
    ),
    child: Column(children: [
      Container(width: 64, height: 64,
        decoration: BoxDecoration(color: _accent.withOpacity(0.08), shape: BoxShape.circle),
        child: const Icon(Icons.eco_rounded, color: _accent, size: 32)),
      const SizedBox(height: 16),
      const Text('¡Sé el primero en compartir!',
        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      const Text('Aún no hay publicaciones. Comparte tu experiencia.',
        style: TextStyle(color: _muted, fontSize: 12), textAlign: TextAlign.center),
    ]),
  );
}

class _AlertBox extends StatelessWidget {
  final String text;
  const _AlertBox({required this.text});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFEF4444).withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3)),
    ),
    child: Row(children: [
      const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 15),
      const SizedBox(width: 7),
      Expanded(child: Text(text, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12))),
    ]),
  );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.wifi_off_rounded, color: _muted, size: 48),
    const SizedBox(height: 12),
    Text(message, style: const TextStyle(color: _muted)),
    const SizedBox(height: 16),
    GestureDetector(onTap: onRetry,
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(color: _accent.withOpacity(0.1), borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _accent.withOpacity(0.4))),
        child: const Text('Reintentar', style: TextStyle(color: _accent, fontWeight: FontWeight.w600)))),
  ]));
}
