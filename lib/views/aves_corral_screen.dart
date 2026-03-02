import 'package:flutter/material.dart';
import 'hamburger_menu.dart';

// ══════════════════════════════════════════════════════
//  COLORES (mismo que hamburger_menu.dart)
// ══════════════════════════════════════════════════════
const Color kAccent    = Color(0xFF8AC926);
const Color kBg        = Color(0xFF0E1109);
const Color kBg2       = Color(0xFF161C0D);
const Color kCardBg    = Color(0xFF1A2210);
const Color kText      = Color(0xFFE2E8D5);
const Color kTextMuted = Color(0xFF8A9478);
const Color kBorder    = Color(0xFF2A3A15);
const Color kWarn      = Color(0xFFE67E22);
const Color kDanger    = Color(0xFFE74C3C);

// ══════════════════════════════════════════════════════
//  PANTALLA PRINCIPAL
// ══════════════════════════════════════════════════════
class AvesCorralScreen extends StatefulWidget {
  const AvesCorralScreen({super.key});

  @override
  State<AvesCorralScreen> createState() => _AvesCorralScreenState();
}

class _AvesCorralScreenState extends State<AvesCorralScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<_TabData> _tabs = const [
    _TabData(label: 'General',        icon: Icons.info_outline_rounded),
    _TabData(label: 'Razas',          icon: Icons.format_list_bulleted_rounded),
    _TabData(label: 'Alimentación',   icon: Icons.grass_rounded),
    _TabData(label: 'Sanidad',        icon: Icons.health_and_safety_rounded),
    _TabData(label: 'Instalaciones',  icon: Icons.home_work_rounded),
    _TabData(label: 'Economía',       icon: Icons.monetization_on_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: kBg,
    body: Stack(
      children: [
        NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              backgroundColor: kBg,
              automaticallyImplyLeading: false, // ← quita la flecha
              flexibleSpace: FlexibleSpaceBar(
                background: _HeroSection(),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(50),
                child: _TabBar(tabController: _tabController, tabs: _tabs),
              ),
            ),
          ],
          body: TabBarView(
            controller: _tabController,
            children: [
              _TabGeneral(),
              _TabRazas(),
              _TabAlimentacion(),
              _TabSanidad(),
              _TabInstalaciones(),
              _TabEconomia(),
            ],
          ),
        ),

        // ── Menú hamburguesa flotante ──
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 8, right: 16),
              child: HamburgerMenu(),
            ),
          ),
        ),
      ],
    ),
  );
}
}

// ══════════════════════════════════════════════════════
//  HERO SECTION
// ══════════════════════════════════════════════════════
class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kBg2,
        border: Border(bottom: BorderSide(color: kBorder)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Texto
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: kAccent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.egg_alt_rounded, color: kBg, size: 13),  //ojojojojojojojojojojojjjjooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooo
                      SizedBox(width: 5),
                      Text('AVICULTURA',
                          style: TextStyle(
                            color: kBg,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Aves de Corral',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    )),
                const SizedBox(height: 4),
                const Text('Guía para pequeños y medianos productores',
                    style: TextStyle(color: kTextMuted, fontSize: 12)),
                const SizedBox(height: 16),
                // Stats
                Row(
                  children: [
                    _HeroStat(value: '300', label: 'Huevos/año'),
                    const SizedBox(width: 20),
                    _HeroStat(value: '18', label: 'Sem. inicio'),
                    const SizedBox(width: 20),
                    _HeroStat(value: '5m²', label: 'Pastoreo'),
                  ],
                ),
              ],
            ),
          ),
          // Imagen
          Image.network(
            'https://certifiedhumanelatino.org/wp-content/uploads/2021/11/Design-sem-nome-2.png',
            width: 110,
            height: 110,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.egg_alt_rounded,
              color: kAccent,
              size: 80,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;
  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                color: kAccent, fontSize: 20, fontWeight: FontWeight.w800)),
        Text(label,
            style: const TextStyle(color: kTextMuted, fontSize: 10)),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════
//  TAB BAR PERSONALIZADA
// ══════════════════════════════════════════════════════
class _TabData {
  final String label;
  final IconData icon;
  const _TabData({required this.label, required this.icon});
}

class _TabBar extends StatelessWidget {
  final TabController tabController;
  final List<_TabData> tabs;
  const _TabBar({required this.tabController, required this.tabs});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kBg2,
      child: TabBar(
        controller: tabController,
        isScrollable: true,
        indicatorColor: kAccent,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: kAccent,
        unselectedLabelColor: kTextMuted,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        tabs: tabs.map((t) => Tab(
          height: 44,
          child: Row(
            children: [
              Icon(t.icon, size: 15),
              const SizedBox(width: 5),
              Text(t.label),
            ],
          ),
        )).toList(),
      ),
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
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: child,
    );
  }
}

class _CardTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  const _CardTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: kAccent, size: 18),
          const SizedBox(width: 10),
          Text(title,
              style: const TextStyle(
                  color: kAccent,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _TipBox extends StatelessWidget {
  final String text;
  final bool isWarning;
  const _TipBox({required this.text, this.isWarning = false});

  @override
  Widget build(BuildContext context) {
    final color = isWarning ? kDanger : kAccent;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Text(text,
          style: TextStyle(color: kTextMuted, fontSize: 12.5, height: 1.5)),
    );
  }
}

// ══════════════════════════════════════════════════════
//  TAB: GENERAL
// ══════════════════════════════════════════════════════
class _TabGeneral extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Por qué criar gallinas ──
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.flutter_dash, title: '¿Por qué criar gallinas?'),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                'https://bogota.gov.co/sites/default/files/inline-images/gallinas-2_0.jpeg',
                height: 160, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 160, color: kBg2,
                  child: const Center(child: Icon(Icons.image_not_supported, color: kTextMuted)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Las gallinas son una de las apuestas más rentables para el pequeño y mediano productor colombiano. Ofrecen retorno constante en huevos, carne y abono orgánico.',
              style: TextStyle(color: kTextMuted, fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _InfoBox(
                  icon: Icons.check_circle_rounded,
                  title: 'Ventajas',
                  color: kAccent,
                  items: ['Ciclo productivo corto', 'Alta demanda del mercado', 'Abono de alta calidad', 'Fácil integración con cultivos'],
                )),
                const SizedBox(width: 10),
                Expanded(child: _InfoBox(
                  icon: Icons.warning_amber_rounded,
                  title: 'Retos',
                  color: kWarn,
                  items: ['Control sanitario constante', 'Costo de alimento', 'Variación precio huevo', 'Predadores en campo'],
                )),
              ],
            ),
          ],
        )),

        // ── Curiosidades ──
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.lightbulb_rounded, title: 'Curiosidades'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.6,
              children: const [
                _CuriosityCard(icon: Icons.psychology_rounded,   text: 'Reconocen hasta 100 rostros humanos'),
                _CuriosityCard(icon: Icons.mic_rounded,          text: 'Más de 30 vocalizaciones diferentes'),
                _CuriosityCard(icon: Icons.bedtime_rounded,      text: 'Son capaces de soñar en REM'),
                _CuriosityCard(icon: Icons.visibility_rounded,   text: 'Visión tetracromática avanzada'),
                _CuriosityCard(icon: Icons.emoji_events_rounded, text: 'Forman jerarquías: la "gallina alfa"'),
                _CuriosityCard(icon: Icons.favorite_rounded,     text: 'Gallinas felices = huevos más nutritivos'),
              ],
            ),
          ],
        )),
      ],
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final List<String> items;
  const _InfoBox({required this.icon, required this.title, required this.color, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(title, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 8),
          ...items.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('• $e', style: const TextStyle(color: kTextMuted, fontSize: 11.5)),
          )),
        ],
      ),
    );
  }
}

class _CuriosityCard extends StatelessWidget {
  final IconData icon;
  final String text;
  const _CuriosityCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kAccent.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: kAccent, size: 20),
          const SizedBox(height: 6),
          Text(text, textAlign: TextAlign.center,
              style: const TextStyle(color: kTextMuted, fontSize: 11, height: 1.4)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  TAB: RAZAS
// ══════════════════════════════════════════════════════
class _TabRazas extends StatelessWidget {
  final List<List<String>> _razas = const [
    ['Isa Brown',         'Postura',          '300–320', '2.0 kg',         'Tranquila'],
    ['Lohmann Brown',     'Postura',          '290–310', '2.1 kg',         'Dócil'],
    ['Rhode Island Red',  'Doble propósito',  '200–280', '3.5 kg',         'Activa'],
    ['Plymouth Rock',     'Doble propósito',  '180–200', '3.8 kg',         'Calmada'],
    ['Ross 308',          'Carne (Broiler)',  '—',       '2.5 kg (42d)',   'Sedentaria'],
    ['Criollo / Patio',   'Traspatio',        '80–120',  '2.0–2.5 kg',    'Rústica'],
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.format_list_bulleted_rounded, title: 'Razas según tu objetivo'),
            ..._razas.map((r) => _RazaItem(
              nombre: r[0], tipo: r[1], huevos: r[2], peso: r[3], temperamento: r[4],
            )),
            _TipBox(text: 'Para sistemas de traspatio en clima cálido, las razas de doble propósito como la Rhode Island Red son más resistentes y versátiles.'),
          ],
        )),
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.thermostat_rounded, title: 'Razas según el clima'),
            _ClimateSection(emoji: '🌡️', title: 'Clima cálido (<1.500 msnm)',   items: ['Rhode Island Red', 'Isa Brown', 'Criollo de patio']),
            const SizedBox(height: 10),
            _ClimateSection(emoji: '🌤️', title: 'Clima templado (1.500–2.200 msnm)', items: ['Lohmann Brown', 'Plymouth Rock', 'Rhode Island Red']),
            const SizedBox(height: 10),
            _ClimateSection(emoji: '❄️', title: 'Clima frío (>2.200 msnm)',     items: ['Plymouth Rock', 'Sussex', 'Wyandotte']),
          ],
        )),
      ],
    );
  }
}

class _RazaItem extends StatelessWidget {
  final String nombre, tipo, huevos, peso, temperamento;
  const _RazaItem({required this.nombre, required this.tipo, required this.huevos, required this.peso, required this.temperamento});

  Color get _badgeColor {
    if (tipo.contains('Postura')) return kAccent;
    if (tipo.contains('Doble')) return const Color(0xFFF1C40F);
    if (tipo.contains('Carne')) return kWarn;
    return const Color(0xFF3B82F6);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(tipo, style: TextStyle(color: _badgeColor, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ],
          )),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(huevos, style: const TextStyle(color: kAccent, fontSize: 12, fontWeight: FontWeight.w700)),
            Text('huevos/año', style: const TextStyle(color: kTextMuted, fontSize: 10)),
            const SizedBox(height: 2),
            Text(peso, style: const TextStyle(color: kTextMuted, fontSize: 11)),
          ]),
        ],
      ),
    );
  }
}

class _ClimateSection extends StatelessWidget {
  final String emoji, title;
  final List<String> items;
  const _ClimateSection({required this.emoji, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 8),
        ...items.map((e) => Row(children: [
          Icon(Icons.check_circle_rounded, color: kAccent, size: 14),
          const SizedBox(width: 6),
          Text(e, style: const TextStyle(color: kTextMuted, fontSize: 12)),
        ])),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════
//  TAB: ALIMENTACIÓN
// ══════════════════════════════════════════════════════
class _TabAlimentacion extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.grass_rounded, title: 'Etapas de alimentación'),
            _StageItem(num: '1', title: 'Pollita (0–8 semanas)',    desc: 'Iniciador con 20–22% proteína. Agua limpia a libre acceso. Temperatura: 32°C semana 1, reducir 3°C/semana.'),
            _StageItem(num: '2', title: 'Levante (8–18 semanas)',   desc: 'Crecimiento con 15–17% proteína. Controlar el peso semanal para llegar a la puesta con el peso ideal.'),
            _StageItem(num: '3', title: 'Prepostura (18–20 sem.)',  desc: 'Transición al alimento de postura. Aumentar calcio gradualmente para preparar el aparato reproductor.'),
            _StageItem(num: '4', title: 'Postura (20–72 semanas)', desc: 'Postura con 16–18% proteína y 3.5–4% calcio. Consumo: 110–120 g/ave/día.', isLast: true),
          ],
        )),
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.eco_rounded, title: 'Alternativas locales'),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _InfoBox(icon: Icons.energy_savings_leaf_rounded, title: 'Energéticas', color: kAccent, items: ['Maíz amarillo', 'Yuca deshidratada', 'Sorgo', 'Plátano verde rallado'])),
              const SizedBox(width: 10),
              Expanded(child: _InfoBox(icon: Icons.fitness_center_rounded, title: 'Proteínicas', color: const Color(0xFF3B82F6), items: ['Torta de soja', 'Harina de pescado', 'Lombriz californiana', 'Larvas BSF'])),
            ]),
            _TipBox(isWarning: true, text: 'Prohibido: Cebolla, ajo en exceso, aguacate, cáscaras de cítrico, sal, carne cruda, alimentos mohosos o fermentados.'),
          ],
        )),
      ],
    );
  }
}

class _StageItem extends StatelessWidget {
  final String num, title, desc;
  final bool isLast;
  const _StageItem({required this.num, required this.title, required this.desc, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: kAccent, shape: BoxShape.circle),
              child: Center(child: Text(num, style: const TextStyle(color: kBg, fontWeight: FontWeight.w800, fontSize: 13))),
            ),
            if (!isLast) Expanded(child: Container(width: 2, color: kBorder)),
          ]),
          const SizedBox(width: 14),
          Expanded(child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 6),
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 4),
              Text(desc, style: const TextStyle(color: kTextMuted, fontSize: 12, height: 1.5)),
            ]),
          )),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  TAB: SANIDAD
// ══════════════════════════════════════════════════════
class _TabSanidad extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.health_and_safety_rounded, title: 'Enfermedades más comunes'),
            _DiseaseItem(name: 'Newcastle',           risk: 'Alto riesgo',     riskColor: kDanger,  desc: 'Síntomas: Descarga nasal, dificultad respiratoria, diarrea verde, torticolis. Prevención: Vacunar a los 7, 21 y 60 días.'),
            _DiseaseItem(name: 'Marek',               risk: 'Alto riesgo',     riskColor: kDanger,  desc: 'Síntomas: Parálisis de patas y alas, tumores. Prevención: Vacunar al día de vida. No tiene tratamiento.'),
            _DiseaseItem(name: 'Gumboro (IBD)',       risk: 'Riesgo medio',    riskColor: kWarn,    desc: 'Síntomas: Depresión, diarrea blanquecina, temblores. Prevención: Vacunar a los 14 y 21 días.'),
            _DiseaseItem(name: 'Bronquitis Infec.',   risk: 'Riesgo medio',    riskColor: kWarn,    desc: 'Síntomas: Tos, jadeo, reducción de postura, huevos deformes. Prevención: Vacunación H120 y H52.'),
            _DiseaseItem(name: 'Coccidiosis',         risk: 'Manejo regular',  riskColor: const Color(0xFF3B82F6), desc: 'Síntomas: Diarrea con sangre, pérdida de peso. Prevención: Cama seca y coccidiostatos.'),
          ],
        )),
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.calendar_month_rounded, title: 'Calendario sanitario básico'),
            _VacItem(day: 'Día 1',        name: 'Marek (en incubadora)'),
            _VacItem(day: 'Día 7',        name: 'Newcastle B1 + Bronquitis H120'),
            _VacItem(day: 'Día 14',       name: 'Gumboro cepa intermedia'),
            _VacItem(day: 'Día 21',       name: 'Gumboro refuerzo + Newcastle'),
            _VacItem(day: 'Día 28',       name: 'Vitaminas + desparasitación'),
            _VacItem(day: 'Semana 8',     name: 'Viruela aviar + Newcastle'),
            _VacItem(day: 'Semana 16',    name: 'Newcastle + Bronquitis pre-postura'),
            _VacItem(day: 'Cada 3 meses', name: 'Desparasitación + Newcastle'),
            _TipBox(text: 'Consultar siempre con un médico veterinario antes de aplicar cualquier vacuna. El calendario varía según la región.'),
          ],
        )),
      ],
    );
  }
}

class _DiseaseItem extends StatelessWidget {
  final String name, risk, desc;
  final Color riskColor;
  const _DiseaseItem({required this.name, required this.risk, required this.riskColor, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: riskColor.withOpacity(0.15), borderRadius: BorderRadius.circular(999)),
            child: Text(risk, style: TextStyle(color: riskColor, fontSize: 10, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 6),
        Text(desc, style: const TextStyle(color: kTextMuted, fontSize: 12, height: 1.5)),
      ]),
    );
  }
}

class _VacItem extends StatelessWidget {
  final String day, name;
  const _VacItem({required this.day, required this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(999)),
          child: Text(day, style: const TextStyle(color: kBg, fontSize: 10, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(name, style: const TextStyle(color: kText, fontSize: 12.5))),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════
//  TAB: INSTALACIONES
// ══════════════════════════════════════════════════════
class _TabInstalaciones extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.home_work_rounded, title: 'Dimensionamiento del gallinero'),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                'https://paduamateriales.com/wp-content/uploads/que-tamano-debe-tener-un-gallinero-para-100-gallinas-1.webp',
                height: 150, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 150, color: kBg2, child: const Center(child: Icon(Icons.home, color: kTextMuted, size: 40))),
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 2.2,
              children: const [
                _MeasureCard(value: '1 m²',  desc: 'por gallina interior'),
                _MeasureCard(value: '5 m²',  desc: 'por gallina pastoreo'),
                _MeasureCard(value: '20 cm', desc: 'de percha por ave'),
                _MeasureCard(value: '1:5',   desc: 'nidal por 5 gallinas'),
              ],
            ),
            const SizedBox(height: 14),
            ...[
              '🧭 Orientar el eje largo de este a oeste para ventilación cruzada.',
              '☀️ Techo con alero para evitar lluvias y sol extremo.',
              '🪵 Cama de 10–15 cm de viruta. Voltear semanalmente.',
              '🔒 Cierre perimetral enterrado 30 cm contra roedores.',
              '💡 Iluminación: 16 horas luz/día para mantener postura.',
            ].map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(e, style: const TextStyle(color: kTextMuted, fontSize: 12.5, height: 1.5)),
            )),
          ],
        )),
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.recycling_rounded, title: 'Beneficios ecológicos'),
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.4,
              children: const [
                _EcoCard(icon: Icons.recycling_rounded,   text: 'Residuos orgánicos → abono de alta calidad (gallinaza)'),
                _EcoCard(icon: Icons.bug_report_rounded,  text: 'Control natural de insectos en potreros y cultivos'),
                _EcoCard(icon: Icons.grass_rounded,       text: 'Fertilizan el suelo al pastar en la huerta'),
                _EcoCard(icon: Icons.sync_rounded,        text: 'Ciclo cerrado: estiércol → compost → cultivo → gallinas'),
              ],
            ),
          ],
        )),
      ],
    );
  }
}

class _MeasureCard extends StatelessWidget {
  final String value, desc;
  const _MeasureCard({required this.value, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kAccent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kAccent.withOpacity(0.25)),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(value, style: const TextStyle(color: kAccent, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: kTextMuted, fontSize: 10)),
      ]),
    );
  }
}

class _EcoCard extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EcoCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: kAccent, size: 22),
        const SizedBox(height: 6),
        Text(text, textAlign: TextAlign.center, style: const TextStyle(color: kTextMuted, fontSize: 11, height: 1.4)),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════
//  TAB: ECONOMÍA
// ══════════════════════════════════════════════════════
class _TabEconomia extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.calculate_rounded, title: 'Estimación (100 gallinas/mes)'),
            _EconSection(title: '📦 COSTOS', items: const [
              ['Concentrado postura', '\$480.000 – \$600.000'],
              ['Agua, luz, gas',      '\$50.000 – \$80.000'],
              ['Medicamentos',        '\$30.000 – \$50.000'],
              ['Mano de obra',        '\$200.000 – \$400.000'],
            ], totalLabel: 'Total costos', totalValue: '\$760.000 – \$1.130.000', isExpense: true),
            const SizedBox(height: 14),
            _EconSection(title: '💰 INGRESOS', items: const [
              ['Venta de huevos',  '\$765.000 – \$1.020.000'],
              ['Venta gallinaza',  '\$40.000 – \$80.000'],
              ['Venta de aves',    '\$80.000 – \$150.000'],
            ], totalLabel: 'Total ingresos', totalValue: '\$885.000 – \$1.250.000', isExpense: false),
            _TipBox(text: 'Margen neto estimado: entre \$125.000 y \$300.000 mensuales por cada 100 gallinas. La clave: reducir costo de alimento y vender directo al consumidor.'),
          ],
        )),
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(icon: Icons.storefront_rounded, title: 'Canales de comercialización'),
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.1,
              children: const [
                _MarketCard(icon: Icons.person_rounded,      title: 'Venta directa',   desc: 'Mayor precio. Mercados campesinos y ferias.',     badge: 'Mayor margen',  badgeColor: kAccent),
                _MarketCard(icon: Icons.store_rounded,       title: 'Tiendas',         desc: 'Volumen constante. Requiere buen empaque.',       badge: 'Margen medio',  badgeColor: Color(0xFFF1C40F)),
                _MarketCard(icon: Icons.local_shipping_rounded, title: 'Intermediarios', desc: 'Menor precio pero garantiza salida del lote.',  badge: 'Menor margen',  badgeColor: kWarn),
                _MarketCard(icon: Icons.phone_android_rounded, title: 'Redes / WhatsApp', desc: 'Canal creciente en zonas urbanas.',            badge: 'Emergente',     badgeColor: Color(0xFF3B82F6)),
              ],
            ),
          ],
        )),
      ],
    );
  }
}

class _EconSection extends StatelessWidget {
  final String title, totalLabel, totalValue;
  final List<List<String>> items;
  final bool isExpense;
  const _EconSection({required this.title, required this.items, required this.totalLabel, required this.totalValue, required this.isExpense});

  @override
  Widget build(BuildContext context) {
    final color = isExpense ? kDanger : kAccent;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: kTextMuted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
      const SizedBox(height: 6),
      ...items.map((row) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(row[0], style: const TextStyle(color: kTextMuted, fontSize: 12))),
          Text(row[1], style: const TextStyle(color: kText, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      )),
      const Divider(color: kBorder),
      Row(children: [
        Expanded(child: Text(totalLabel, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700))),
        Text(totalValue, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w800)),
      ]),
    ]);
  }
}

class _MarketCard extends StatelessWidget {
  final IconData icon;
  final String title, desc, badge;
  final Color badgeColor;
  const _MarketCard({required this.icon, required this.title, required this.desc, required this.badge, required this.badgeColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: kAccent, size: 24),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
        const SizedBox(height: 4),
        Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: kTextMuted, fontSize: 10, height: 1.4)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: badgeColor.withOpacity(0.15), borderRadius: BorderRadius.circular(999)),
          child: Text(badge, style: TextStyle(color: badgeColor, fontSize: 9, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}
