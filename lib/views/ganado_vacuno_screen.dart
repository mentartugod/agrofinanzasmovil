import 'package:flutter/material.dart';
import 'hamburger_menu.dart';

// ══════════════════════════════════════════════════════
//  COLORES
// ══════════════════════════════════════════════════════
const Color gAccent    = Color(0xFF5A8C2F);
const Color gGreen     = Color(0xFF7AB840);
const Color gLight     = Color(0xFFA8D46B);
const Color gBg        = Color(0xFF0C1209);
const Color gBg2       = Color(0xFF121A0E);
const Color gCardBg    = Color(0xFF192614);
const Color gCream     = Color(0xFFE8F0D8);
const Color gMuted     = Color(0x6BE8F0D8);
const Color gBorder    = Color(0x2E5A8C2F);
const Color gDanger    = Color(0xFFE74C3C);
const Color gBlue      = Color(0xFF3498DB);

// ══════════════════════════════════════════════════════
//  PANTALLA PRINCIPAL
// ══════════════════════════════════════════════════════
class GanadoVacunoScreen extends StatefulWidget {
  const GanadoVacunoScreen({super.key});

  @override
  State<GanadoVacunoScreen> createState() => _GanadoVacunoScreenState();
}

class _GanadoVacunoScreenState extends State<GanadoVacunoScreen> {
  int _section = 0; // 0=Razas, 1=Ciclo, 2=Pastoreo, 3=Noticias

  final List<_NavItem> _navItems = const [
    _NavItem(label: 'Razas',    icon: Icons.pets_rounded),
    _NavItem(label: 'Ciclo',    icon: Icons.loop_rounded),
    _NavItem(label: 'Pastoreo', icon: Icons.grass_rounded),
    _NavItem(label: 'Noticias', icon: Icons.newspaper_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Hero ──
              SliverToBoxAdapter(child: _HeroSection()),

              // ── Nav pills ──
              SliverPersistentHeader(
                pinned: true,
                delegate: _NavDelegate(
                  navItems: _navItems,
                  selected: _section,
                  onTap: (i) => setState(() => _section = i),
                ),
              ),

              // ── Contenido según sección ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildSection(),
                ),
              ),
            ],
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

  Widget _buildSection() {
    switch (_section) {
      case 0: return _SectionRazas();
      case 1: return _SectionCiclo();
      case 2: return _SectionPastoreo();
      case 3: return _SectionNoticias();
      default: return _SectionRazas();
    }
  }
}

// ══════════════════════════════════════════════════════
//  HERO
// ══════════════════════════════════════════════════════
class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A3010), gBg],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 70, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Eyebrow
          Row(children: [
            Container(width: 20, height: 1, color: gAccent),
            const SizedBox(width: 8),
            const Text('AGROFINANZAS',
                style: TextStyle(color: gAccent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 4)),
          ]),
          const SizedBox(height: 14),
          // Título
          RichText(text: const TextSpan(
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.1, color: gCream),
            children: [
              TextSpan(text: 'Manejo y Producción\n'),
              TextSpan(text: 'Ganadera', style: TextStyle(color: gLight, fontStyle: FontStyle.italic)),
            ],
          )),
          const SizedBox(height: 10),
          const Text(
            'Gestión integral del ganado bovino — genética, nutrición, sanidad y comercialización.',
            style: TextStyle(color: gMuted, fontSize: 13, height: 1.6),
          ),
          const SizedBox(height: 20),
          // Stats rápidos
          Row(children: const [
            _HeroStat(value: '3', label: 'Sistemas\npastoreo'),
            SizedBox(width: 24),
            _HeroStat(value: '45L', label: 'Leche/día\nHolstein'),
            SizedBox(width: 24),
            _HeroStat(value: '1.8kg', label: 'GDP\nFeedlot'),
          ]),
          const SizedBox(height: 20),
          // Imagen
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              'https://aurocha.com/wp-content/uploads/2021/12/vacas-angus-aberdeen-scaled.jpg',
              height: 180, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 180, color: gCardBg,
                child: const Center(child: Icon(Icons.pets_rounded, color: gAccent, size: 50)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value, label;
  const _HeroStat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: const TextStyle(color: gLight, fontSize: 22, fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(color: gMuted, fontSize: 10, height: 1.3)),
    ]);
  }
}

// ══════════════════════════════════════════════════════
//  NAV PILLS (persistente)
// ══════════════════════════════════════════════════════
class _NavItem {
  final String label;
  final IconData icon;
  const _NavItem({required this.label, required this.icon});
}

class _NavDelegate extends SliverPersistentHeaderDelegate {
  final List<_NavItem> navItems;
  final int selected;
  final void Function(int) onTap;

  const _NavDelegate({required this.navItems, required this.selected, required this.onTap});

  @override
  double get minExtent => 56;
  @override
  double get maxExtent => 56;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: gBg2,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: navItems.length,
        itemBuilder: (context, i) {
          final isSelected = i == selected;
          return GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? gAccent : gCardBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: isSelected ? gAccent : gBorder),
              ),
              child: Row(children: [
                Icon(navItems[i].icon, size: 14,
                    color: isSelected ? gBg : gMuted),
                const SizedBox(width: 6),
                Text(navItems[i].label,
                    style: TextStyle(
                      color: isSelected ? gBg : gMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    )),
              ]),
            ),
          );
        },
      ),
    );
  }

  @override
bool shouldRebuild(covariant _NavDelegate old) =>
    old.selected != selected;
}

// ══════════════════════════════════════════════════════
//  WIDGETS REUTILIZABLES
// ══════════════════════════════════════════════════════
class _GCard extends StatelessWidget {
  final Widget child;
  const _GCard({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: gCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gBorder),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String eyebrow, title, subtitle;
  const _SectionTitle({required this.eyebrow, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(eyebrow, style: const TextStyle(color: gAccent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 3)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(color: gCream, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: gMuted, fontSize: 12.5, height: 1.5)),
      ]),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color? color;
  const _Tag(this.text, {this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? gAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withOpacity(0.3)),
      ),
      child: Text(text, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: RAZAS
// ══════════════════════════════════════════════════════
class _SectionRazas extends StatelessWidget {
  final List<_RazaData> _razas = const [
    _RazaData(
      nombre: 'Angus',
      eyebrow: 'Carne Premium',
      img: 'https://asoangusbrangus.org.co/images/razas/raza_angus.jpg',
      desc: 'Raza escocesa sin cuernos, reconocida mundialmente por su carne con marmoleo superior y terneza excepcional. Alta eficiencia en conversión de alimento.',
      stats: [('Tipo', 'Cárnico'), ('Peso adulto', '500–750 kg'), ('GDP ceba', '1.2–1.6 kg')],
      tags: ['Marmoleo superior', 'Sin cuernos', 'Alta eficiencia'],
      badgeColor: Color(0xFF5A8C2F),
    ),
    _RazaData(
      nombre: 'Holstein Friesian',
      eyebrow: 'Alta Leche',
      img: 'https://upload.wikimedia.org/wikipedia/commons/a/a8/Koe_zijaanzicht_2.JPG',
      desc: 'Principal raza lechera del mundo. Alta producción diaria con manejo nutricional preciso. Manto blanco y negro inconfundible.',
      stats: [('Leche/día', '25–45 L'), ('Grasa', '3.5–4.0%'), ('Sistema', 'Intensivo')],
      tags: ['Alta producción', 'Nutrición precisa', 'Larga vida productiva'],
      badgeColor: Color(0xFF3498DB),
    ),
    _RazaData(
      nombre: 'Brahman',
      eyebrow: 'Clima Tropical',
      img: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQv3lIeK4cZ4g7u_3WHY4cRiyGjWIKeW4ammQ&s',
      desc: 'Adaptado a climas tropicales. Resistente al calor, parásitos y enfermedades. Giba dorsal y papada característica.',
      stats: [('Clima', 'Tropical'), ('Temp.', '+35°C OK'), ('Tipo', 'Doble propósito')],
      tags: ['Resistente al calor', 'Anti-parásitos', 'Base de cruces'],
      badgeColor: Color(0xFFE67E22),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SectionTitle(
        eyebrow: 'GENÉTICA BOVINA',
        title: 'Razas Bovinas',
        subtitle: 'Selecciona la raza según objetivo productivo, clima y sistema de manejo.',
      ),
      ..._razas.map((r) => _RazaCard(data: r)),
      // Panel selección racial
      _GCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Criterios de Selección Racial',
            style: TextStyle(color: gLight, fontSize: 15, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic)),
        const SizedBox(height: 10),
        const Text(
          'La selección debe basarse en criterios técnicos objetivos que garanticen rentabilidad y sostenibilidad a largo plazo.',
          style: TextStyle(color: gMuted, fontSize: 12.5, height: 1.6),
        ),
        const SizedBox(height: 14),
        ...[
          ('Objetivo productivo:', 'carne, leche o doble propósito.'),
          ('Adaptación climática:', 'impacto directo en rendimiento.'),
          ('Sistema de manejo:', 'intensivo, semi-intensivo o extensivo.'),
          ('Calidad genética:', 'EPDs y registros de producción verificados.'),
        ].map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('▸ ', style: TextStyle(color: gAccent, fontSize: 12)),
            Expanded(child: RichText(text: TextSpan(children: [
              TextSpan(text: e.$1 + ' ', style: const TextStyle(color: gCream, fontSize: 12, fontWeight: FontWeight.w700)),
              TextSpan(text: e.$2, style: const TextStyle(color: gMuted, fontSize: 12)),
            ]))),
          ]),
        )),
      ])),
    ]);
  }
}

class _RazaData {
  final String nombre, eyebrow, img, desc;
  final List<(String, String)> stats;
  final List<String> tags;
  final Color badgeColor;
  const _RazaData({
    required this.nombre, required this.eyebrow, required this.img,
    required this.desc, required this.stats, required this.tags, required this.badgeColor,
  });
}

class _RazaCard extends StatefulWidget {
  final _RazaData data;
  const _RazaCard({required this.data});
  @override
  State<_RazaCard> createState() => _RazaCardState();
}

class _RazaCardState extends State<_RazaCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return _GCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Imagen
      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(children: [
          Image.network(d.img, height: 160, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 160, color: gBg,
                  child: const Center(child: Icon(Icons.pets_rounded, color: gAccent, size: 40)))),
          Positioned(top: 10, right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: gBg.withOpacity(0.85),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: d.badgeColor.withOpacity(0.4)),
              ),
              child: Text(d.eyebrow, style: TextStyle(color: d.badgeColor, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Text(d.nombre, style: const TextStyle(color: gCream, fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(d.desc, style: const TextStyle(color: gMuted, fontSize: 12.5, height: 1.5)),
      const SizedBox(height: 14),
      // Stats
      Row(children: d.stats.map((s) => Expanded(child: Column(children: [
        Text(s.$1, style: const TextStyle(color: gAccent, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
        const SizedBox(height: 3),
        Text(s.$2, style: const TextStyle(color: gCream, fontSize: 12, fontWeight: FontWeight.w600)),
      ]))).toList()),
      // Tags desplegables
      AnimatedSize(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInOut,
        child: _expanded ? Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Divider(color: gBorder),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: d.tags.map((t) => _Tag(t)).toList()),
          ]),
        ) : const SizedBox.shrink(),
      ),
      // Botón ver más
      GestureDetector(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(children: [
            Text(_expanded ? 'Ocultar detalles' : 'Ver detalles técnicos',
                style: const TextStyle(color: gAccent, fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(width: 4),
            AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 220),
              child: const Icon(Icons.keyboard_arrow_down_rounded, color: gAccent, size: 16),
            ),
          ]),
        ),
      ),
    ]));
  }
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: CICLO PRODUCTIVO
// ══════════════════════════════════════════════════════
class _SectionCiclo extends StatelessWidget {
  final List<(String, IconData, String)> _etapas = const [
    ('Nacimiento & Calostrado', Icons.star_rounded,       'Ingesta temprana de calostro para garantizar inmunidad pasiva y reducir mortalidad neonatal.'),
    ('Crianza (Lactancia)',     Icons.water_drop_rounded,  'Desarrollo del sistema digestivo y fortalecimiento del crecimiento inicial mediante manejo nutricional cuidadoso.'),
    ('Destete',                Icons.content_cut_rounded, 'Transición controlada a dieta sólida para minimizar estrés y pérdidas productivas.'),
    ('Levante (Recría)',       Icons.trending_up_rounded, 'Crecimiento óseo y muscular sostenido que define el potencial productivo futuro del animal.'),
    ('Ceba (Engorde)',         Icons.monitor_weight_rounded, 'Optimización de ganancia de peso diaria y eficiencia de conversión alimenticia.'),
    ('Comercialización',       Icons.storefront_rounded,  'Logística, trazabilidad completa y transporte bajo normas de bienestar animal.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SectionTitle(
        eyebrow: 'CICLO PRODUCTIVO',
        title: 'Del Nacimiento al Mercado',
        subtitle: 'Cada etapa exige un manejo específico para maximizar el potencial productivo.',
      ),
      // Timeline
      _GCard(child: Column(children: List.generate(_etapas.length, (i) {
        final e = _etapas[i];
        final isLast = i == _etapas.length - 1;
        return IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: gCardBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: gAccent.withOpacity(0.4), width: 2),
                ),
                child: Icon(e.$2, color: gLight, size: 16),
              ),
              if (!isLast) Expanded(child: Container(width: 1, color: gBorder)),
            ]),
            const SizedBox(width: 14),
            Expanded(child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20, top: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.$1, style: const TextStyle(color: gCream, fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 4),
                Text(e.$3, style: const TextStyle(color: gMuted, fontSize: 12, height: 1.5)),
              ]),
            )),
          ]),
        );
      }))),

      // Prácticas
      _GCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Prácticas de Manejo', style: TextStyle(color: gLight, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        _PracticeItem(icon: Icons.restaurant_rounded,    title: 'Manejo Nutricional',
            desc: 'Dietas balanceadas según etapa productiva para maximizar ganancia de peso y salud digestiva.'),
        const SizedBox(height: 10),
        _PracticeItem(icon: Icons.health_and_safety_rounded, title: 'Control Sanitario',
            desc: 'Vacunación, desparasitación y seguimiento veterinario continuo.'),
        const SizedBox(height: 10),
        _PracticeItem(icon: Icons.favorite_rounded,      title: 'Bienestar Animal',
            desc: 'Espacios adecuados y manejo sin estrés bajo normativas vigentes de las 5 Libertades.'),
      ])),

      // Vacunas clave
      _GCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Vacunas Esenciales', style: TextStyle(color: gLight, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        ...[
          ('Fiebre Aftosa',    'Obligatoria – 2 ciclos/año',      gDanger),
          ('Brucelosis',       'Obligatoria – hembras reproductoras', gDanger),
          ('Carbón sintomático', 'Recomendada – terneros',        gAccent),
          ('Clostridiosis',    'Recomendada – todos los bovinos', gAccent),
          ('IBR / DVB',        'Recomendada – reproductores',     gBlue),
        ].map((v) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: gBg, borderRadius: BorderRadius.circular(999)),
              child: Text(v.$1, style: TextStyle(color: v.$3, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(v.$2, style: const TextStyle(color: gMuted, fontSize: 12))),
          ]),
        )),
      ])),
    ]);
  }
}

class _PracticeItem extends StatelessWidget {
  final IconData icon;
  final String title, desc;
  const _PracticeItem({required this.icon, required this.title, required this.desc});
  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: gAccent.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: gAccent.withOpacity(0.22)),
        ),
        child: Icon(icon, color: gLight, size: 18),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: gCream, fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 3),
        Text(desc, style: const TextStyle(color: gMuted, fontSize: 12, height: 1.5)),
      ])),
    ]);
  }
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: PASTOREO
// ══════════════════════════════════════════════════════
class _SectionPastoreo extends StatelessWidget {
  final List<_PastoreoData> _sistemas = const [
    _PastoreoData(
      nombre: 'Pastoreo Extensivo',
      eyebrow: 'Bajo Insumo',
      img: 'https://www.uoc.edu/content/dam/news/images/noticies/2023/200-la-tecnologia-dona-pas-al-pasturatge-digital.jpg',
      desc: 'Animales en grandes áreas libres. Menor inversión inicial pero baja carga animal por hectárea y mayor degradación del suelo.',
      stats: [('Inversión', 'Baja'), ('Carga/ha', '0.5–1 UA'), ('Rentabilidad', 'Baja–Media')],
      tags: ['Bajo costo', 'Grandes extensiones', 'Baja productividad'],
      color: Color(0xFF8A9478),
    ),
    _PastoreoData(
      nombre: 'Rotacional (Voisin)',
      eyebrow: 'Alta Eficiencia',
      img: 'https://infopastosyforrajes.com/wp-content/uploads/2020/04/Sistemas-de-Pastoreo-2.jpg',
      desc: 'Potreros divididos con cercas eléctricas. Períodos de ocupación de 1-3 días y descanso de 30-60 días. Maximiza la biomasa del pasto.',
      stats: [('Carga/ha', '2–4 UA'), ('Descanso', '30–60 días'), ('Eficiencia', 'Alta')],
      tags: ['Cerca eléctrica', 'Mayor producción/ha', 'Suelo mejorado'],
      color: Color(0xFF7AB840),
    ),
    _PastoreoData(
      nombre: 'Confinamiento (Feedlot)',
      eyebrow: 'Intensivo',
      img: 'https://a.storyblok.com/f/160385/a33fe0d0ac/aumentar-espacio-vital-ganado-esta-confinamiento.jpg',
      desc: 'Alimentación controlada en corrales con Ración Total Mezclada (TMR). Máxima ganancia de peso diaria en el menor tiempo posible.',
      stats: [('GDP promedio', '1.2–1.8 kg'), ('Días en corral', '90–150'), ('Conversión', '5–7 kg MS/kg')],
      tags: ['TMR formulada', 'Control estricto', 'Alta inversión'],
      color: Color(0xFFE67E22),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SectionTitle(
        eyebrow: 'ALIMENTACIÓN',
        title: 'Sistemas de Pastoreo',
        subtitle: 'El sistema de alimentación determina la productividad y rentabilidad de la finca.',
      ),
      ..._sistemas.map((s) => _PastoreoCard(data: s)),
    ]);
  }
}

class _PastoreoData {
  final String nombre, eyebrow, img, desc;
  final List<(String, String)> stats;
  final List<String> tags;
  final Color color;
  const _PastoreoData({
    required this.nombre, required this.eyebrow, required this.img,
    required this.desc, required this.stats, required this.tags, required this.color,
  });
}

class _PastoreoCard extends StatelessWidget {
  final _PastoreoData data;
  const _PastoreoCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return _GCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(children: [
          Image.network(data.img, height: 150, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 150, color: gBg,
                  child: Center(child: Icon(Icons.grass_rounded, color: gAccent, size: 40)))),
          Positioned(top: 10, right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: gBg.withOpacity(0.85),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(data.eyebrow, style: TextStyle(color: data.color, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Text(data.nombre, style: const TextStyle(color: gCream, fontSize: 15, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(data.desc, style: const TextStyle(color: gMuted, fontSize: 12.5, height: 1.5)),
      const SizedBox(height: 14),
      Row(children: data.stats.map((s) => Expanded(child: Column(children: [
        Text(s.$1, style: TextStyle(color: data.color.withOpacity(0.7), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
        const SizedBox(height: 3),
        Text(s.$2, style: const TextStyle(color: gCream, fontSize: 11.5, fontWeight: FontWeight.w600)),
      ]))).toList()),
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, children: data.tags.map((t) => _Tag(t, color: data.color)).toList()),
    ]));
  }
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: NOTICIAS
// ══════════════════════════════════════════════════════
class _SectionNoticias extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SectionTitle(
        eyebrow: 'ACTUALIDAD',
        title: 'Mercados y Noticias',
        subtitle: 'Precios, sanidad e innovación tecnológica para el sector pecuario.',
      ),
      _NoticiaCard(
        img: 'https://www.asoregan.co/wp-content/uploads/2024/09/Claves-para-la-Compra-Rentable-de-Ganado.jpg',
        badge: 'MERCADO', badgeColor: gAccent,
        title: 'Tendencia de Precios en Subasta',
        desc: 'El ganado en pie mantiene estabilidad. Los machos de levante lideran la demanda entre cebadores.',
      ),
      _NoticiaCard(
        img: 'https://img.lalr.co/cms/2020/04/13165837/Eco_vacunacionAftosa_AGRO.jpg',
        badge: 'SANIDAD', badgeColor: gDanger,
        title: 'Ciclo de Vacunación 2024',
        desc: 'Autoridades sanitarias anuncian fechas para el primer ciclo contra fiebre aftosa y brucelosis bovina.',
      ),
      _NoticiaCard(
        img: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRd4Ez5yfKD6A81dZd55Q1Cx2s1bi16_v30ug&s',
        badge: 'INNOVACIÓN', badgeColor: gBlue,
        title: 'Identificación RFID Ganadera',
        desc: 'Crotales con tecnología RFID permiten control preciso de ganancia diaria de peso e historial sanitario individual.',
      ),
      // Recursos
      _GCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Recursos Técnicos', style: TextStyle(color: gLight, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...[
          ('FEDEGAN – Federación Ganadera', 'https://www.fedegan.org.co'),
          ('ICA – Sanidad Bovina',          'https://www.ica.gov.co'),
          ('AGROSAVIA – Investigación',     'https://www.agrosavia.co'),
        ].map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            const Icon(Icons.open_in_new_rounded, color: gAccent, size: 14),
            const SizedBox(width: 8),
            Text(r.$1, style: const TextStyle(color: gLight, fontSize: 12.5, decoration: TextDecoration.underline, decorationColor: gLight)),
          ]),
        )),
      ])),
    ]);
  }
}

class _NoticiaCard extends StatelessWidget {
  final String img, badge, title, desc;
  final Color badgeColor;
  const _NoticiaCard({required this.img, required this.badge, required this.badgeColor, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return _GCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(img, height: 140, width: double.infinity, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(height: 140, color: gBg,
                child: const Center(child: Icon(Icons.article_rounded, color: gMuted, size: 40)))),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: badgeColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: badgeColor.withOpacity(0.3)),
        ),
        child: Text(badge, style: TextStyle(color: badgeColor, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
      ),
      const SizedBox(height: 8),
      Text(title, style: const TextStyle(color: gCream, fontSize: 14, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(desc, style: const TextStyle(color: gMuted, fontSize: 12, height: 1.5)),
    ]));
  }
}
