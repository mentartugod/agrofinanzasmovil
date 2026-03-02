import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../views/hamburger_menu.dart';

// ── Colores ───────────────────────────────────────────
const Color _bg      = Color(0xFF0F172A);
const Color _card    = Color(0xFF1E293B);
const Color _border  = Color(0xFF334155);
const Color _text    = Color(0xFFF8FAFC);
const Color _muted   = Color(0xFF94A3B8);
const Color _accent  = Color(0xFF8AC926);

// Colores por tipo
const _typeColors = {
  'income':     Color(0xFF10B981),
  'expense':    Color(0xFFEF4444),
  'investment': Color(0xFF3B82F6),
  'debt':       Color(0xFFF59E0B),
  'inventory':  Color(0xFFA855F7),
  'costs':      Color(0xFF14B8A6),
};

final _typeLabels = {
  'income':     'Ingreso',
  'expense':    'Gasto',
  'investment': 'Inversión',
  'debt':       'Deuda',
  'inventory':  'Inventario',
  'costs':      'Costos',
};

final _typeIcons = {
  'income':     Icons.trending_up_rounded,
  'expense':    Icons.trending_down_rounded,
  'investment': Icons.business_rounded,
  'debt':       Icons.credit_card_rounded,
  'inventory':  Icons.inventory_2_rounded,
  'costs':      Icons.grass_rounded,
};

// ══════════════════════════════════════════════════════
//  PANTALLA PRINCIPAL
// ══════════════════════════════════════════════════════
class FinanzasScreen extends StatefulWidget {
  const FinanzasScreen({super.key});
  @override
  State<FinanzasScreen> createState() => _FinanzasScreenState();
}

class _FinanzasScreenState extends State<FinanzasScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  late final Animation<double>    _fade;

  List<Map<String, dynamic>> _finances  = [];
  Map<String, dynamic>       _stats     = {};
  String  _filter    = 'all';
  bool    _loading   = true;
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
      final user = await ApiService.getUser();
      final userId = user?['id'];
      if (userId == null) { setState(() => _error = 'Usuario no encontrado.'); return; }

      final res = await ApiService.get('finances?user_id=$userId&filter=$_filter');
      final statsRes = await ApiService.get('finances/statistics/summary?user_id=$userId');

      if (!mounted) return;
      setState(() {
        _finances = (res['data'] as List? ?? res['finances'] as List? ?? [])
            .map((e) => Map<String, dynamic>.from(e)).toList();
        _stats = statsRes['data'] ?? statsRes['statistics'] ?? statsRes;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo conectar al servidor.');
    } finally {
      if (mounted) { setState(() => _loading = false); _ac.forward(from: 0); }
    }
  }

  void _openForm(String type) async {
    final result = await Navigator.push<bool>(context,
      MaterialPageRoute(builder: (_) => _FinanceFormScreen(type: type)));
    if (result == true) _loadData();
  }

  @override
  void dispose() { _ac.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        title: Row(children: [
          Icon(Icons.bar_chart_rounded, color: _accent, size: 20),
          const SizedBox(width: 8),
          const Text('Mis Finanzas',
            style: TextStyle(color: _accent, fontSize: 17, fontWeight: FontWeight.w700)),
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
                    color: _accent,
                    backgroundColor: _card,
                    onRefresh: _loadData,
                    child: CustomScrollView(slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        sliver: SliverList(delegate: SliverChildListDelegate([
                          // ── Tarjetas resumen ──
                          _buildSummaryCards(),
                          const SizedBox(height: 24),
                          // ── Botones registrar ──
                          _buildRegisterButtons(),
                          const SizedBox(height: 24),
                          // ── Filtros ──
                          _buildFilters(),
                          const SizedBox(height: 16),
                          // ── Lista ──
                          _buildList(),
                        ])),
                      ),
                    ]),
                  ),
                ),
    );
  }

  // ── Tarjetas de resumen ───────────────────────────────────────
  Widget _buildSummaryCards() {
    final totalIncome     = _toDouble(_stats['total_income']     ?? _stats['totalIncome']     ?? 0);
    final totalExpense    = _toDouble(_stats['total_expense']    ?? _stats['totalExpense']    ?? 0);
    final balance         = _toDouble(_stats['balance']                                       ?? 0);
    final totalInvestment = _toDouble(_stats['total_investment'] ?? _stats['totalInvestment'] ?? 0);
    final totalDebt       = _toDouble(_stats['total_debt']       ?? _stats['totalDebt']       ?? 0);
    final totalInventory  = _toDouble(_stats['total_inventory']  ?? _stats['totalInventory']  ?? 0);
    final totalCosts      = _toDouble(_stats['total_costs']      ?? _stats['totalCosts']      ?? 0);

    return Column(children: [
      // Fila principal: Ingresos / Gastos / Balance
      Row(children: [
        Expanded(child: _SummaryCard(label: 'Ingresos',  value: totalIncome,  color: _typeColors['income']!,  icon: Icons.trending_up_rounded)),
        const SizedBox(width: 10),
        Expanded(child: _SummaryCard(label: 'Gastos',    value: totalExpense, color: _typeColors['expense']!, icon: Icons.trending_down_rounded)),
        const SizedBox(width: 10),
        Expanded(child: _SummaryCard(label: 'Balance',   value: balance,      color: _accent,                icon: Icons.account_balance_rounded)),
      ]),
      const SizedBox(height: 10),
      // Fila secundaria
      Row(children: [
        Expanded(child: _SummaryCardSmall(label: 'Inversiones', value: totalInvestment, color: _typeColors['investment']!)),
        const SizedBox(width: 8),
        Expanded(child: _SummaryCardSmall(label: 'Deudas',      value: totalDebt,       color: _typeColors['debt']!)),
        const SizedBox(width: 8),
        Expanded(child: _SummaryCardSmall(label: 'Inventario',  value: totalInventory,  color: _typeColors['inventory']!)),
        const SizedBox(width: 8),
        Expanded(child: _SummaryCardSmall(label: 'Costos',      value: totalCosts,      color: _typeColors['costs']!)),
      ]),
    ]);
  }

  // ── Botones de registro ───────────────────────────────────────
  Widget _buildRegisterButtons() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Registrar', style: TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      GridView.count(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10,
        childAspectRatio: 1.6,
        children: _typeColors.keys.map((type) => _RegisterButton(
          label: _typeLabels[type]!,
          icon:  _typeIcons[type]!,
          color: _typeColors[type]!,
          onTap: () => _openForm(type),
        )).toList(),
      ),
    ]);
  }

  // ── Filtros ───────────────────────────────────────────────────
  Widget _buildFilters() {
    final filters = ['all', ..._typeColors.keys];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final f = filters[i];
          final isAll = f == 'all';
          final color = isAll ? _accent : _typeColors[f]!;
          final active = _filter == f;
          return GestureDetector(
            onTap: () { setState(() => _filter = f); _loadData(); },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: active ? color.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: active ? color : _border),
              ),
              child: Text(
                isAll ? 'Todos' : _typeLabels[f]!,
                style: TextStyle(color: active ? color : _muted,
                    fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w500),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Lista de registros ────────────────────────────────────────
  Widget _buildList() {
    if (_finances.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        child: Column(children: [
          Icon(Icons.inbox_rounded, color: _muted, size: 48),
          const SizedBox(height: 12),
          const Text('No hay registros', style: TextStyle(color: _muted, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Registra tu primera transacción', style: TextStyle(color: _muted.withOpacity(0.6), fontSize: 12)),
        ]),
      );
    }

    return Column(children: _finances.map((f) => _FinanceItem(
      finance: f,
      onDeleted: _loadData,
      onEdit: (finance) async {
        final result = await Navigator.push<bool>(context,
          MaterialPageRoute(builder: (_) => _EditFinanceScreen(finance: finance)));
        if (result == true) _loadData();
      },
    )).toList());
  }

  double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
}

// ══════════════════════════════════════════════════════
//  TARJETAS RESUMEN
// ══════════════════════════════════════════════════════
class _SummaryCard extends StatelessWidget {
  final String label;
  final double value;
  final Color  color;
  final IconData icon;
  const _SummaryCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 28, height: 28,
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(7)),
          child: Icon(icon, color: color, size: 15)),
        const SizedBox(width: 6),
        Expanded(child: Text(label, style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
      ]),
      const SizedBox(height: 10),
      Text('\$${_fmt(value)}', style: TextStyle(color: _text, fontSize: 13, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
    ]),
  );

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000)    return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }
}

class _SummaryCardSmall extends StatelessWidget {
  final String label;
  final double value;
  final Color  color;
  const _SummaryCardSmall({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: _card, borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text('\$${_fmt(value)}', style: const TextStyle(color: _text, fontSize: 11, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
    ]),
  );

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000)    return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }
}

// ══════════════════════════════════════════════════════
//  BOTÓN REGISTRAR
// ══════════════════════════════════════════════════════
class _RegisterButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color  color;
  final VoidCallback onTap;
  const _RegisterButton({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
      ]),
    ),
  );
}

// ══════════════════════════════════════════════════════
//  ITEM DE FINANZA EN LA LISTA
// ══════════════════════════════════════════════════════
class _FinanceItem extends StatelessWidget {
  final Map<String, dynamic> finance;
  final VoidCallback onDeleted;
  final void Function(Map<String, dynamic>) onEdit;
  const _FinanceItem({required this.finance, required this.onDeleted, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final type   = finance['type'] as String? ?? 'income';
    final color  = _typeColors[type] ?? _accent;
    final amount = double.tryParse(finance['amount']?.toString() ?? '0') ?? 0;
    final date   = finance['date_formatted'] ?? finance['date'] ?? '';
    final desc   = finance['description'] as String? ?? '';

    // Detalle específico según tipo
    String? detail;
    if (type == 'investment') detail = finance['asset_name'] as String?;
    else if (type == 'debt')  detail = finance['creditor'] as String?;
    else if (type == 'inventory') detail = finance['product_name'] as String?;
    else if (type == 'costs') detail = finance['crop_name'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Icon(_typeIcons[type]!, color: color, size: 18),
        ),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Text(_typeLabels[type]!, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
          ),
          const Spacer(),
          Text('\$${_fmt(amount)}',
            style: const TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w700)),
        ]),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 4),
          if (detail != null) Text(detail, style: const TextStyle(color: _text, fontSize: 12)),
          if (desc.isNotEmpty) Text(desc, style: TextStyle(color: _muted, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(date, style: TextStyle(color: _muted.withOpacity(0.7), fontSize: 10)),
        ]),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          // Pagar cuota (solo deuda)
          if (type == 'debt' && _canPayDebt(finance))
            _ActionBtn(icon: Icons.attach_money_rounded, color: _typeColors['income']!,
              onTap: () => _payInstallment(context)),
          _ActionBtn(icon: Icons.edit_rounded, color: _typeColors['investment']!,
            onTap: () => onEdit(finance)),
          _ActionBtn(icon: Icons.delete_outline_rounded, color: _typeColors['expense']!,
            onTap: () => _confirmDelete(context)),
        ]),
      ),
    );
  }

  bool _canPayDebt(Map<String, dynamic> f) {
    final paid  = int.tryParse(f['paid_installments']?.toString() ?? '0') ?? 0;
    final total = int.tryParse(f['installments']?.toString() ?? '0') ?? 0;
    return total > 0 && paid < total;
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      backgroundColor: _card,
      title: const Text('¿Eliminar?', style: TextStyle(color: _text)),
      content: const Text('Esta acción no se puede deshacer.', style: TextStyle(color: _muted)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar', style: TextStyle(color: _muted))),
        TextButton(onPressed: () => Navigator.pop(context, true),
          child: Text('Eliminar', style: TextStyle(color: _typeColors['expense']!))),
      ],
    ));
    if (ok != true) return;
    try {
      await ApiService.delete('finances/${finance['id']}');
      onDeleted();
    } catch (_) {}
  }

  Future<void> _payInstallment(BuildContext context) async {
    try {
      await ApiService.post('finances/${finance['id']}/pay-installment', {});
      onDeleted();
    } catch (_) {}
  }

  String _fmt(double v) => v >= 1000000 ? '${(v/1000000).toStringAsFixed(1)}M'
      : v >= 1000 ? '${(v/1000).toStringAsFixed(0)}K' : v.toStringAsFixed(0);
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32, height: 32, margin: const EdgeInsets.only(left: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
        color: color.withOpacity(0.08),
      ),
      child: Icon(icon, color: color, size: 15),
    ),
  );
}

// ══════════════════════════════════════════════════════
//  FORMULARIO DE REGISTRO
// ══════════════════════════════════════════════════════
class _FinanceFormScreen extends StatefulWidget {
  final String type;
  const _FinanceFormScreen({required this.type});
  @override
  State<_FinanceFormScreen> createState() => _FinanceFormScreenState();
}

class _FinanceFormScreenState extends State<_FinanceFormScreen> {
  final _amountCtrl      = TextEditingController();
  final _descCtrl        = TextEditingController();
  final _categoryCtrl    = TextEditingController();
  final _assetCtrl       = TextEditingController();
  final _creditorCtrl    = TextEditingController();
  final _cropCtrl        = TextEditingController();
  final _areaCtrl        = TextEditingController();
  final _installCtrl     = TextEditingController();
  final _interestCtrl    = TextEditingController();
  final _deprCtrl        = TextEditingController();
  final _quantityCtrl    = TextEditingController();
  final _unitCostCtrl    = TextEditingController();
  final _cycleCtrl       = TextEditingController();

  DateTime? _date;
  DateTime? _dueDate;
  String    _gender      = '';
  String    _unit        = '';
  String    _category    = '';
  String    _productName = '';
  bool      _saving      = false;
  String?   _error;

  Color get _color => _typeColors[widget.type]!;

  @override
  void dispose() {
    for (final c in [_amountCtrl, _descCtrl, _categoryCtrl, _assetCtrl, _creditorCtrl,
        _cropCtrl, _areaCtrl, _installCtrl, _interestCtrl, _deprCtrl,
        _quantityCtrl, _unitCostCtrl, _cycleCtrl]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _save() async {
    if (_amountCtrl.text.trim().isEmpty) { setState(() => _error = 'El monto es obligatorio.'); return; }
    if (_date == null) { setState(() => _error = 'La fecha es obligatoria.'); return; }
    setState(() { _saving = true; _error = null; });

    try {
      final user   = await ApiService.getUser();
      final userId = user?['id'];
      final dateStr = '${_date!.year}-${_date!.month.toString().padLeft(2,'0')}-${_date!.day.toString().padLeft(2,'0')}';

      final body = <String, dynamic>{
        'user_id': userId,
        'type':    widget.type,
        'amount':  double.tryParse(_amountCtrl.text.trim()) ?? 0,
        'date':    dateStr,
        if (_descCtrl.text.trim().isNotEmpty) 'description': _descCtrl.text.trim(),
      };

      // Campos específicos por tipo
      switch (widget.type) {
        case 'investment':
          if (_assetCtrl.text.trim().isNotEmpty) body['asset_name'] = _assetCtrl.text.trim();
          if (_category.isNotEmpty)              body['category']   = _category;
          if (_deprCtrl.text.trim().isNotEmpty)  body['depreciation_years'] = int.tryParse(_deprCtrl.text.trim());
          break;
        case 'debt':
          if (_creditorCtrl.text.trim().isNotEmpty) body['creditor'] = _creditorCtrl.text.trim();
          if (_interestCtrl.text.trim().isNotEmpty) body['interest_rate'] = double.tryParse(_interestCtrl.text.trim());
          if (_installCtrl.text.trim().isNotEmpty)  body['installments'] = int.tryParse(_installCtrl.text.trim());
          if (_dueDate != null) body['due_date'] = '${_dueDate!.year}-${_dueDate!.month.toString().padLeft(2,'0')}-${_dueDate!.day.toString().padLeft(2,'0')}';
          body['paid_installments'] = 0;
          break;
        case 'inventory':
          final pName = _productName.isNotEmpty ? _productName : _category;
          if (pName.isNotEmpty)                     body['product_name'] = pName;
          if (_quantityCtrl.text.trim().isNotEmpty) body['quantity']   = double.tryParse(_quantityCtrl.text.trim());
          if (_unit.isNotEmpty)                     body['unit']       = _unit;
          if (_unitCostCtrl.text.trim().isNotEmpty) body['unit_cost']  = double.tryParse(_unitCostCtrl.text.trim());
          break;
        case 'costs':
          if (_cropCtrl.text.trim().isNotEmpty)  body['crop_name']  = _cropCtrl.text.trim();
          if (_areaCtrl.text.trim().isNotEmpty)  body['area']       = double.tryParse(_areaCtrl.text.trim());
          if (_category.isNotEmpty)              body['category']   = _category;
          if (_cycleCtrl.text.trim().isNotEmpty) body['production_cycle'] = _cycleCtrl.text.trim();
          break;
        case 'expense':
        case 'income':
          break;
      }

      final res = await ApiService.post('finances', body);
      if (!mounted) return;

      if (res['success'] == true || res['data'] != null || res['id'] != null) {
        Navigator.pop(context, true);
      } else {
        final errors = res['errors'];
        setState(() => _error = errors != null
            ? (errors as Map).values.map((e) => e is List ? e.first : e.toString()).join('\n')
            : res['message'] ?? 'Error al guardar.');
      }
    } catch (_) {
      setState(() => _error = 'No se pudo conectar al servidor.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate({bool isDue = false}) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.dark(primary: _color, onSurface: _text, surface: _card),
        ), child: child!,
      ),
    );
    if (d != null) setState(() => isDue ? _dueDate = d : _date = d);
  }

  @override
  Widget build(BuildContext context) {
    final label = _typeLabels[widget.type]!;
    final icon  = _typeIcons[widget.type]!;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(children: [
          Container(width: 30, height: 30,
            decoration: BoxDecoration(color: _color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: _color, size: 16)),
          const SizedBox(width: 10),
          Text('Registrar $label', style: const TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Línea de color en la parte superior del card
          Container(height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.transparent, _color, Colors.transparent]),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 20),

          if (_error != null) _AlertBox(text: _error!, color: _typeColors['expense']!),

          // ── Monto (siempre) ──
          _FieldLabel('Monto *', color: _color),
          _NumField(ctrl: _amountCtrl, hint: 'Ej: 150000', color: _color, icon: Icons.attach_money_rounded),
          const SizedBox(height: 14),

          // ── Fecha (siempre) ──
          _FieldLabel('Fecha *', color: _color),
          _DateField(
            date: _date, hint: 'Seleccionar fecha', color: _color,
            onTap: () => _pickDate(),
          ),
          const SizedBox(height: 14),

          // ── Campos específicos por tipo ──
          ..._buildSpecificFields(),

          // ── Descripción (siempre) ──
          _FieldLabel('Descripción', color: _color),
          _TextField(ctrl: _descCtrl, hint: _descHint(), maxLines: 3, color: _color),
          const SizedBox(height: 28),

          // ── Botón guardar ──
          GestureDetector(
            onTap: _saving ? null : _save,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: _color.withOpacity(_saving ? 0.4 : 1),
                borderRadius: BorderRadius.circular(12),
                boxShadow: _saving ? [] : [BoxShadow(color: _color.withOpacity(0.35), blurRadius: 15, offset: const Offset(0, 4))],
              ),
              child: Center(child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.save_rounded, color: widget.type == 'income' ? Colors.black : Colors.white, size: 17),
                    const SizedBox(width: 8),
                    Text('Guardar $label',
                      style: TextStyle(
                        color: widget.type == 'income' ? Colors.black : Colors.white,
                        fontSize: 14, fontWeight: FontWeight.w700)),
                  ])),
            ),
          ),
        ]),
      ),
    );
  }

  List<Widget> _buildSpecificFields() {
    switch (widget.type) {
      case 'investment':
        return [
          _FieldLabel('Nombre del activo *', color: _color),
          _TextField(ctrl: _assetCtrl, hint: 'Ej: Tractor John Deere', color: _color),
          const SizedBox(height: 14),
          _FieldLabel('Tipo de inversión', color: _color),
          _DropdownField(
            value: _category.isEmpty ? null : _category,
            hint: 'Seleccionar...', color: _color,
            items: const ['Maquinaria','Infraestructura','Terreno','Vehículo','Equipo','Otro'],
            onChanged: (v) => setState(() => _category = v ?? ''),
          ),
          const SizedBox(height: 14),
          _FieldLabel('Años de depreciación', color: _color),
          _NumField(ctrl: _deprCtrl, hint: 'Ej: 10', color: _color, icon: Icons.timeline_rounded),
          const SizedBox(height: 14),
        ];

      case 'debt':
        return [
          _FieldLabel('Acreedor / Banco *', color: _color),
          _TextField(ctrl: _creditorCtrl, hint: 'Ej: Banco Agrario', color: _color),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _FieldLabel('Tasa de interés (%)', color: _color),
              _NumField(ctrl: _interestCtrl, hint: 'Ej: 8.5', color: _color, icon: Icons.percent_rounded),
            ])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _FieldLabel('Nº cuotas', color: _color),
              _NumField(ctrl: _installCtrl, hint: 'Ej: 24', color: _color, icon: Icons.format_list_numbered_rounded, isInt: true),
            ])),
          ]),
          const SizedBox(height: 14),
          _FieldLabel('Fecha de vencimiento', color: _color),
          _DateField(date: _dueDate, hint: 'Opcional', color: _color, onTap: () => _pickDate(isDue: true)),
          const SizedBox(height: 14),
        ];

      case 'inventory':
        return [
          _FieldLabel('Tipo de producto *', color: _color),
          _DropdownField(
            value: _category.isEmpty ? null : _category,
            hint: 'Seleccionar...', color: _color,
            items: const ['Café pergamino','Café cereza','Café tostado','Aguacate Hass','Aguacate criollo',
              'Maíz','Fríjol','Caña','Plátano','Yuca','Fertilizante','Plaguicida','Semillas','Abono orgánico','otro'],
            onChanged: (v) {
              setState(() {
                _category = v ?? '';
                _productName = v == 'otro' ? '' : (v ?? '');
              });
            },
          ),
          if (_category == 'otro') ...[
            const SizedBox(height: 14),
            _FieldLabel('Especifica el producto *', color: _color),
            _TextField(ctrl: _cropCtrl, hint: 'Ej: Mora, Tomate de árbol...', color: _color),
          ],
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _FieldLabel('Cantidad *', color: _color),
              _NumField(ctrl: _quantityCtrl, hint: 'Ej: 500', color: _color, icon: Icons.numbers_rounded),
            ])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _FieldLabel('Unidad *', color: _color),
              _DropdownField(
                value: _unit.isEmpty ? null : _unit,
                hint: 'Unidad', color: _color,
                items: const ['kg','toneladas','litros','arrobas','bultos','unidades','cajas','hectareas'],
                onChanged: (v) => setState(() => _unit = v ?? ''),
              ),
            ])),
          ]),
          const SizedBox(height: 14),
          _FieldLabel('Valor unitario', color: _color),
          _NumField(ctrl: _unitCostCtrl, hint: 'Ej: 7000', color: _color, icon: Icons.attach_money_rounded),
          const SizedBox(height: 14),
        ];

      case 'costs':
        return [
          _FieldLabel('Cultivo / Producción *', color: _color),
          _TextField(ctrl: _cropCtrl, hint: 'Ej: Maíz', color: _color),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _FieldLabel('Área (hectáreas)', color: _color),
              _NumField(ctrl: _areaCtrl, hint: 'Ej: 5', color: _color, icon: Icons.map_rounded),
            ])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _FieldLabel('Tipo de costo', color: _color),
              _DropdownField(
                value: _category.isEmpty ? null : _category,
                hint: 'Tipo', color: _color,
                items: const ['Semillas','Fertilizante','Mano de obra','Maquinaria','Riego','Plaguicidas','Otro'],
                onChanged: (v) => setState(() => _category = v ?? ''),
              ),
            ])),
          ]),
          const SizedBox(height: 14),
          _FieldLabel('Ciclo de producción', color: _color),
          _TextField(ctrl: _cycleCtrl, hint: 'Ej: Semestre A 2025', color: _color),
          const SizedBox(height: 14),
        ];

      default:
        return [];
    }
  }

  String _descHint() {
    switch (widget.type) {
      case 'income':     return 'Ej: Venta de productos agrícolas';
      case 'expense':    return 'Ej: Compra de fertilizantes';
      case 'investment': return 'Ej: Tractor para labores de labranza';
      case 'debt':       return 'Ej: Préstamo para mejoras en infraestructura';
      case 'inventory':  return 'Ej: Bodega principal, lote 5...';
      case 'costs':      return 'Ej: Costos de siembra y preparación del terreno';
      default:           return 'Descripción...';
    }
  }
}

// ══════════════════════════════════════════════════════
//  PANTALLA DE EDICIÓN
// ══════════════════════════════════════════════════════
class _EditFinanceScreen extends StatefulWidget {
  final Map<String, dynamic> finance;
  const _EditFinanceScreen({required this.finance});
  @override
  State<_EditFinanceScreen> createState() => _EditFinanceScreenState();
}

class _EditFinanceScreenState extends State<_EditFinanceScreen> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _categoryCtrl;
  DateTime? _date;
  bool   _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _amountCtrl   = TextEditingController(text: widget.finance['amount']?.toString() ?? '');
    _descCtrl     = TextEditingController(text: widget.finance['description'] ?? '');
    _categoryCtrl = TextEditingController(text: widget.finance['category'] ?? '');
    final dateStr = widget.finance['date_original'] ?? widget.finance['date'];
    if (dateStr != null) try { _date = DateTime.parse(dateStr); } catch (_) {}
  }

  @override
  void dispose() { _amountCtrl.dispose(); _descCtrl.dispose(); _categoryCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    setState(() { _saving = true; _error = null; });
    try {
      final dateStr = _date != null
          ? '${_date!.year}-${_date!.month.toString().padLeft(2,'0')}-${_date!.day.toString().padLeft(2,'0')}'
          : null;
      final body = <String, dynamic>{
        'amount': double.tryParse(_amountCtrl.text.trim()) ?? 0,
        if (dateStr != null) 'date': dateStr,
        if (_descCtrl.text.trim().isNotEmpty) 'description': _descCtrl.text.trim(),
        if (_categoryCtrl.text.trim().isNotEmpty) 'category': _categoryCtrl.text.trim(),
      };
      final res = await ApiService.put('finances/${widget.finance['id']}', body);
      if (!mounted) return;
      if (res['success'] == true || res['data'] != null) {
        Navigator.pop(context, true);
      } else {
        setState(() => _error = res['message'] ?? 'Error al actualizar.');
      }
    } catch (_) {
      setState(() => _error = 'No se pudo conectar.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type  = widget.finance['type'] as String? ?? 'income';
    final color = _typeColors[type] ?? _accent;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _text), onPressed: () => Navigator.pop(context)),
        title: Text('Editar ${_typeLabels[type]}', style: const TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (_error != null) _AlertBox(text: _error!, color: _typeColors['expense']!),
          _FieldLabel('Monto', color: color),
          _NumField(ctrl: _amountCtrl, hint: 'Monto', color: color, icon: Icons.attach_money_rounded),
          const SizedBox(height: 14),
          _FieldLabel('Fecha', color: color),
          _DateField(date: _date, hint: 'Seleccionar fecha', color: color, onTap: () async {
            final d = await showDatePicker(context: context,
              initialDate: _date ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100),
              builder: (ctx, child) => Theme(data: Theme.of(ctx).copyWith(
                colorScheme: ColorScheme.dark(primary: color, onSurface: _text, surface: _card)), child: child!));
            if (d != null) setState(() => _date = d);
          }),
          const SizedBox(height: 14),
          _FieldLabel('Categoría', color: color),
          _TextField(ctrl: _categoryCtrl, hint: 'Categoría', color: color),
          const SizedBox(height: 14),
          _FieldLabel('Descripción', color: color),
          _TextField(ctrl: _descCtrl, hint: 'Descripción...', maxLines: 3, color: color),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: _saving ? null : _save,
            child: Container(
              width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: color.withOpacity(0.35), blurRadius: 15, offset: const Offset(0, 4))]),
              child: Center(child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Guardar Cambios', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))),
            ),
          ),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  WIDGETS REUTILIZABLES
// ══════════════════════════════════════════════════════
class _FieldLabel extends StatelessWidget {
  final String text;
  final Color  color;
  const _FieldLabel(this.text, {required this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(text, style: TextStyle(color: color.withOpacity(0.85), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
  );
}

class _TextField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final int    maxLines;
  final Color  color;
  const _TextField({required this.ctrl, required this.hint, this.maxLines = 1, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 0),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.05),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white.withOpacity(0.1)),
    ),
    child: TextField(
      controller: ctrl, maxLines: maxLines,
      style: const TextStyle(color: _text, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint, hintStyle: TextStyle(color: _muted, fontSize: 13),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
    ),
  );
}

class _NumField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final Color  color;
  final IconData icon;
  final bool isInt;
  const _NumField({required this.ctrl, required this.hint, required this.color, required this.icon, this.isInt = false});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.05),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white.withOpacity(0.1)),
    ),
    child: Row(children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 13),
        child: Icon(icon, color: color, size: 16)),
      Expanded(child: TextField(
        controller: ctrl,
        keyboardType: isInt ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: isInt ? [FilteringTextInputFormatter.digitsOnly] : [],
        style: const TextStyle(color: _text, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint, hintStyle: TextStyle(color: _muted, fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
        ),
      )),
    ]),
  );
}

class _DateField extends StatelessWidget {
  final DateTime? date;
  final String hint;
  final Color  color;
  final VoidCallback onTap;
  const _DateField({required this.date, required this.hint, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(children: [
        Icon(Icons.calendar_today_outlined, color: color, size: 16),
        const SizedBox(width: 10),
        Text(
          date != null ? '${date!.day}/${date!.month}/${date!.year}' : hint,
          style: TextStyle(color: date != null ? _text : _muted, fontSize: 14),
        ),
      ]),
    ),
  );
}

class _DropdownField extends StatelessWidget {
  final String? value;
  final String hint;
  final Color  color;
  final List<String> items;
  final void Function(String?) onChanged;
  const _DropdownField({required this.value, required this.hint, required this.color, required this.items, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.05),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white.withOpacity(0.1)),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value, isExpanded: true,
        hint: Text(hint, style: TextStyle(color: _muted, fontSize: 13)),
        dropdownColor: _card, style: const TextStyle(color: _text, fontSize: 13),
        iconEnabledColor: _muted,
        items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
        onChanged: onChanged,
      ),
    ),
  );
}

class _AlertBox extends StatelessWidget {
  final String text;
  final Color  color;
  const _AlertBox({required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(9),
      border: Border.all(color: color.withOpacity(0.35)),
    ),
    child: Row(children: [
      Icon(Icons.error_outline_rounded, color: color, size: 17),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 12.5))),
    ]),
  );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.wifi_off_rounded, color: _muted, size: 48),
    const SizedBox(height: 12),
    Text(message, style: const TextStyle(color: _muted)),
    const SizedBox(height: 16),
    GestureDetector(onTap: onRetry,
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(color: _accent.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: _accent.withOpacity(0.4))),
        child: const Text('Reintentar', style: TextStyle(color: _accent, fontWeight: FontWeight.w600)))),
  ]));
}
