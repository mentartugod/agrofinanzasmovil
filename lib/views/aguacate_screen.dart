import 'package:flutter/material.dart';
import 'hamburger_menu.dart';

// ══════════════════════════════════════════════════════
//  COLORES
// ══════════════════════════════════════════════════════
const Color aAccent  = Color(0xFF4A7C2F);
const Color aGreen   = Color(0xFF6AAA3F);
const Color aLight   = Color(0xFF95D45A);
const Color aGold    = Color(0xFFC8A83C);
const Color aBg      = Color(0xFF0A0F07);
const Color aBg2     = Color(0xFF111807);
const Color aCardBg  = Color(0xFF182210);
const Color aCream   = Color(0xFFE6EDCF);
const Color aMuted   = Color(0x6BE6EDCF);
const Color aBorder  = Color(0x2E4A7C2F);
const Color aDanger  = Color(0xFFE74C3C);
const Color aBlue    = Color(0xFF3498DB);

// ══════════════════════════════════════════════════════
//  DATOS DE VARIEDADES
// ══════════════════════════════════════════════════════
class _AvoVariedad {
  final String id, nombre, eyebrow, badge, img, desc, estimatedProduction;
  final List<(String, String)> stats;
  final List<String> tags;
  const _AvoVariedad({
    required this.id,
    required this.nombre,
    required this.eyebrow,
    required this.badge,
    required this.img,
    required this.desc,
    required this.estimatedProduction,
    required this.stats,
    required this.tags,
  });
}

const List<_AvoVariedad> _variedadesPrincipales = [
  _AvoVariedad(
    id: 'hass',
    nombre: 'Hass',
    eyebrow: 'Variedad N°1 Mundial',
    badge: 'Exportación',
    img: 'https://www.reyesgutierrez.com/wp-content/uploads/2021/04/aguacate-hass.jpg',
    desc: 'La variedad más exportada del mundo, representando más del 80% de la producción global. Su piel rugosa cambia de verde a morado-negro al madurar. Alto contenido de aceite le da una textura cremosa y sabor intenso.',
    estimatedProduction: '15 – 25 ton/ha/año',
    stats: [('Aceite', '18–25%'), ('Peso', '150–300 g'), ('Floración', 'Tipo A')],
    tags: ['Alta demanda global', 'Piel rugosa', 'Larga poscosecha', 'Alta grasa saludable'],
  ),
  _AvoVariedad(
    id: 'fuerte',
    nombre: 'Fuerte',
    eyebrow: 'Híbrido Clásico',
    badge: 'Híbrido',
    img: 'https://fertilizantesecoforce.es/wp-content/uploads/2022/06/Comprar-arbol-aguacate-fuerte.jpeg',
    desc: 'Cruce natural entre raza guatemalteca y mexicana. Fue la variedad dominante de exportación antes del Hass. Piel verde lisa, sabor suave y muy apreciado en el mercado europeo.',
    estimatedProduction: '10 – 18 ton/ha/año',
    stats: [('Aceite', '14–18%'), ('Peso', '200–450 g'), ('Floración', 'Tipo B')],
    tags: ['Sabor suave', 'Piel verde lisa', 'Mercado europeo'],
  ),
  _AvoVariedad(
    id: 'gwen',
    nombre: 'Gwen',
    eyebrow: 'Variedad Premium',
    badge: 'Premium',
    img: 'https://i.etsystatic.com/32029892/r/il/1db8dd/4476791049/il_1080xN.4476791049_7t7k.jpg',
    desc: 'Derivada del Hass por la Universidad de California. Fruto más grande, piel ligeramente más suave y sabor igualmente cremoso. Muy apreciada por sus características organolépticas superiores.',
    estimatedProduction: '12 – 20 ton/ha/año',
    stats: [('Aceite', '16–22%'), ('Peso', '250–450 g'), ('Floración', 'Tipo A')],
    tags: ['Fruto grande', 'Alta cremosidad', 'Derivada del Hass'],
  ),
];

const List<_AvoVariedad> _variedadesComp = [
  _AvoVariedad(
    id: 'bacon', nombre: 'Bacon', eyebrow: 'Variedad Complementaria', badge: 'Frío',
    img: 'https://cdn.shopify.com/s/files/1/0611/0252/2576/files/2_1_0bdb538a-f436-4495-8653-1166025065a7.png?v=1729876018',
    desc: 'Variedad de raza mexicana resistente a bajas temperaturas (hasta -4°C). Usada frecuentemente como polinizador en huertos de Hass. Fruto de tamaño mediano, piel verde lisa y sabor suave.',
    estimatedProduction: '8 – 12 ton/ha/año',
    stats: [('Resistencia', 'Hasta -4°C'), ('Floración', 'Tipo B'), ('Aceite', '~8%')],
    tags: ['Resistente al frío', 'Polinizador', 'Raza mexicana'],
  ),
  _AvoVariedad(
    id: 'zutano', nombre: 'Zutano', eyebrow: 'Polinizador Premium', badge: 'Polinizador',
    img: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ0cOTcbGdhpAEe3o3GaXidm0rSfx0OTe-wEA&s',
    desc: 'Variedad de raza mexicana altamente valorada como polinizador. Floración tipo B, ideal para asegurar una polinización cruzada efectiva con Hass. Crecimiento vigoroso.',
    estimatedProduction: '7 – 11 ton/ha/año',
    stats: [('Floración', 'Tipo B'), ('Crecimiento', 'Vigoroso'), ('Clima', 'Templado-frío')],
    tags: ['Polinizador clave', 'Alta rusticidad', 'Raza mexicana'],
  ),
  _AvoVariedad(
    id: 'reed', nombre: 'Reed', eyebrow: 'Consumo Fresco', badge: 'Fresco',
    img: 'https://stcroperproduction.blob.core.windows.net/uploads-public/images/9x-45dqi-ts6iteki-hnh/lg.webp',
    desc: 'Fruto grande y redondo, muy apreciado para consumo en fresco. Cosechado en verano. Pulpa cremosa de alta calidad, competitivo en mercados especializados.',
    estimatedProduction: '10 – 16 ton/ha/año',
    stats: [('Peso', '400–700 g'), ('Floración', 'Tipo A'), ('Cosecha', 'Verano-otoño')],
    tags: ['Fruto grande', 'Forma redonda', 'Pulpa cremosa'],
  ),
  _AvoVariedad(
    id: 'pinkerton', nombre: 'Pinkerton', eyebrow: 'Alto Rendimiento', badge: 'Exportación',
    img: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTFlTO7iI6C48XZHtSMdoh8wxbebN_UlRR6gQ&s',
    desc: 'Alto rendimiento con excelente relación carne-semilla. Forma alargada y piel gruesa, muy resistente al transporte. Ideal para exportación. Produce en otoño e invierno.',
    estimatedProduction: '14 – 22 ton/ha/año',
    stats: [('Aceite', '>18%'), ('Semilla', 'Pequeña'), ('Piel', 'Gruesa')],
    tags: ['Alta relación carne/semilla', 'Resistente al transporte', 'Apto exportación'],
  ),
  _AvoVariedad(
    id: 'russell', nombre: 'Russell', eyebrow: 'Variedad Exótica', badge: 'Nicho',
    img: 'https://veliyathgarden.com/cdn/shop/files/virallongneckavocadomiamifruit_1138x-eb87f5abdf3042a38ab3c31d600dcaca_1946x.jpg?v=1747213969',
    desc: 'Famosa por su forma extremadamente alargada, llegando hasta 50 cm. Rareza botánica con sabor suave. Muy atractiva en mercados de nicho y agroturismo.',
    estimatedProduction: '5 – 9 ton/ha/año',
    stats: [('Longitud', 'Hasta 50 cm'), ('Mercado', 'Nicho/Local'), ('Origen', 'Florida, USA')],
    tags: ['Forma alargada extrema', 'Rareza botánica', 'Agroturismo'],
  ),
];

// ══════════════════════════════════════════════════════
//  PANTALLA PRINCIPAL
// ══════════════════════════════════════════════════════
class AguacateScreen extends StatefulWidget {
  const AguacateScreen({super.key});
  @override
  State<AguacateScreen> createState() => _AguacateScreenState();
}

class _AguacateScreenState extends State<AguacateScreen> {
  int _section = 0;

  final List<(String, IconData)> _navItems = const [
    ('Variedades',  Icons.eco_rounded),
    ('Cuidados',    Icons.water_drop_rounded),
    ('Métricas',    Icons.bar_chart_rounded),
  ];

  void _openDetailSheet(BuildContext ctx, _AvoVariedad v) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(variedad: v),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: aBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _HeroSection()),
              SliverPersistentHeader(
                pinned: true,
                delegate: _AvoNavDelegate(
                  items: _navItems,
                  selected: _section,
                  onTap: (i) => setState(() => _section = i),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildSection(context),
                ),
              ),
            ],
          ),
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

  Widget _buildSection(BuildContext context) {
    switch (_section) {
      case 0: return _SectionVariedades(onTap: (v) => _openDetailSheet(context, v));
      case 1: return _SectionCuidados();
      case 2: return _SectionMetricas();
      default: return _SectionVariedades(onTap: (v) => _openDetailSheet(context, v));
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
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=1200',
            fit: BoxFit.cover,
            color: const Color(0x99000000),
            colorBlendMode: BlendMode.darken,
            errorBuilder: (_, __, ___) => Container(color: aCardBg),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, aBg],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Pill badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: aAccent.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: aAccent.withOpacity(0.35)),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.eco_rounded, color: aLight, size: 13),
                      SizedBox(width: 6),
                      Text('GUÍA TÉCNICA', style: TextStyle(color: aLight, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 2.5)),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.1),
                      children: [
                        TextSpan(text: 'El Arte del\n', style: TextStyle(color: aCream)),
                        TextSpan(text: 'Aguacate', style: TextStyle(color: aLight, fontStyle: FontStyle.italic)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Variedades, manejo agronómico y parámetros técnicos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: aMuted, fontSize: 12, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  NAV PILLS
// ══════════════════════════════════════════════════════
class _AvoNavDelegate extends SliverPersistentHeaderDelegate {
  final List<(String, IconData)> items;
  final int selected;
  final void Function(int) onTap;
  const _AvoNavDelegate({required this.items, required this.selected, required this.onTap});

  @override double get minExtent => 56;
  @override double get maxExtent => 56;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: aBg2,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final sel = i == selected;
          return GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: sel ? aAccent : aCardBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: sel ? aAccent : aBorder),
              ),
              child: Row(children: [
                Icon(items[i].$2, size: 14, color: sel ? aBg : aMuted),
                const SizedBox(width: 6),
                Text(items[i].$1, style: TextStyle(color: sel ? aBg : aMuted, fontSize: 12.5, fontWeight: FontWeight.w700)),
              ]),
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _AvoNavDelegate old) => old.selected != selected;
}

// ══════════════════════════════════════════════════════
//  WIDGETS REUTILIZABLES
// ══════════════════════════════════════════════════════
class _ACard extends StatelessWidget {
  final Widget child;
  const _ACard({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: aCardBg, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: aBorder),
    ),
    child: child,
  );
}

class _SecTitle extends StatelessWidget {
  final String eyebrow, title, sub;
  const _SecTitle({required this.eyebrow, required this.title, required this.sub});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(eyebrow, style: const TextStyle(color: aAccent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 3)),
      const SizedBox(height: 4),
      Text(title, style: const TextStyle(color: aCream, fontSize: 20, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(sub, style: const TextStyle(color: aMuted, fontSize: 12.5, height: 1.5)),
    ]),
  );
}

class _ATag extends StatelessWidget {
  final String text;
  final Color? color;
  const _ATag(this.text, {this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? aAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withOpacity(0.3)),
      ),
      child: Text(text, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: VARIEDADES
// ══════════════════════════════════════════════════════
class _SectionVariedades extends StatelessWidget {
  final void Function(_AvoVariedad) onTap;
  const _SectionVariedades({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SecTitle(
        eyebrow: 'VARIEDADES PRINCIPALES',
        title: 'Aguacates Comerciales',
        sub: 'Las variedades con mayor impacto en calidad, exportación y producción a escala.',
      ),
      ..._variedadesPrincipales.map((v) => _VarCard(v: v, onTap: () => onTap(v))),

      // Info blocks
      _ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Otras variedades de aguacate',
            style: TextStyle(color: aCream, fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('Más allá de las variedades comerciales, existe un amplio espectro de tipos que se adaptan a condiciones específicas. Muchas son usadas como portainjertos o polinizadores para optimizar el cuajado del fruto.',
            style: TextStyle(color: aMuted, fontSize: 12.5, height: 1.6)),
      ])),
      _ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Importancia en la diversificación',
            style: TextStyle(color: aCream, fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('La selección estratégica de variedades complementarias puede aumentar el rendimiento total del huerto hasta en un 30% y estabiliza la oferta comercial a lo largo del año.',
            style: TextStyle(color: aMuted, fontSize: 12.5, height: 1.6)),
      ])),

      // Variedades complementarias
      _SecTitle(
        eyebrow: 'VARIEDADES COMPLEMENTARIAS',
        title: 'Más Variedades',
        sub: 'Empleadas para polinización, portainjertos y diversificación productiva.',
      ),
      SizedBox(
        height: 200,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _variedadesComp.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final v = _variedadesComp[i];
            return GestureDetector(
              onTap: () => onTap(v),
              child: Container(
                width: 150,
                decoration: BoxDecoration(
                  color: aCardBg, borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: aBorder),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                    child: Image.network(v.img, height: 110, width: 150, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(height: 110, color: aBg,
                            child: const Center(child: Icon(Icons.eco_rounded, color: aAccent)))),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(v.nombre, style: const TextStyle(color: aCream, fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text(v.badge, style: const TextStyle(color: aMuted, fontSize: 11)),
                    ]),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 16),
    ]);
  }
}

// ══════════════════════════════════════════════════════
//  CARD DE VARIEDAD
// ══════════════════════════════════════════════════════
class _VarCard extends StatelessWidget {
  final _AvoVariedad v;
  final VoidCallback onTap;
  const _VarCard({required this.v, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: aCardBg, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: aBorder),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            Image.network(v.img, height: 200, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 200, color: aBg,
                    child: const Center(child: Icon(Icons.eco_rounded, color: aAccent, size: 50)))),
            Positioned.fill(child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC0A0F07)]),
              ),
            )),
            Positioned(top: 12, right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: aBg.withOpacity(0.88), borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: aBorder),
                ),
                child: Text(v.badge, style: const TextStyle(color: aLight, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.nombre, style: const TextStyle(color: aCream, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(v.desc, style: const TextStyle(color: aMuted, fontSize: 12.5, height: 1.5)),
              const SizedBox(height: 14),
              Row(children: v.stats.map((s) => Expanded(child: Column(children: [
                Text(s.$1, style: const TextStyle(color: aAccent, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 3),
                Text(s.$2, style: const TextStyle(color: aCream, fontSize: 12, fontWeight: FontWeight.w600)),
              ]))).toList()),
              const SizedBox(height: 12),
              const Row(children: [
                Text('Explorar variedad', style: TextStyle(color: aAccent, fontSize: 12, fontWeight: FontWeight.w700)),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, color: aAccent, size: 14),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  DETAIL BOTTOM SHEET
// ══════════════════════════════════════════════════════
class _DetailSheet extends StatelessWidget {
  final _AvoVariedad variedad;
  const _DetailSheet({required this.variedad});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: aCardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: aBorder, width: 1)),
        ),
        child: ListView(
          controller: controller,
          padding: EdgeInsets.zero,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(width: 40, height: 4, decoration: BoxDecoration(
                  color: aBorder, borderRadius: BorderRadius.circular(999),
                )),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(variedad.img, height: 220, width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(height: 220, color: aBg,
                        child: const Center(child: Icon(Icons.eco_rounded, color: aAccent, size: 60)))),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(variedad.eyebrow, style: const TextStyle(color: aAccent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 3)),
                const SizedBox(height: 6),
                Text(variedad.nombre, style: const TextStyle(color: aCream, fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Información detallada del cultivo', style: TextStyle(color: aMuted, fontSize: 13)),
                const SizedBox(height: 16),
                Row(children: [
                  _InfoBox(label: 'Variedad',       value: variedad.nombre),
                  const SizedBox(width: 10),
                  _InfoBox(label: 'Prod. estimada', value: variedad.estimatedProduction),
                  const SizedBox(width: 10),
                  _InfoBox(label: 'Floración',      value: variedad.stats.length > 2 ? variedad.stats[2].$2 : '—'),
                ]),
                const SizedBox(height: 20),
                Text(variedad.desc, style: const TextStyle(color: aMuted, fontSize: 13, height: 1.7)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: aBg, borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: aBorder),
                  ),
                  child: Row(children: variedad.stats.map((s) => Expanded(child: Column(children: [
                    Text(s.$1, style: const TextStyle(color: aAccent, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(s.$2, style: const TextStyle(color: aCream, fontSize: 13, fontWeight: FontWeight.w700)),
                  ]))).toList()),
                ),
                const SizedBox(height: 20),
                const Text('Características clave', style: TextStyle(color: aLight, fontSize: 14, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic)),
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: variedad.tags.map((t) => _ATag(t)).toList()),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: aAccent.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.arrow_back_rounded, color: aLight, size: 16),
                      SizedBox(width: 8),
                      Text('Volver a variedades', style: TextStyle(color: aLight, fontSize: 13, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final String label, value;
  const _InfoBox({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    decoration: BoxDecoration(
      color: aBg, borderRadius: BorderRadius.circular(12),
      border: Border(left: BorderSide(color: aAccent, width: 3)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: aMuted, fontSize: 10)),
      const SizedBox(height: 3),
      Text(value, style: const TextStyle(color: aCream, fontSize: 12, fontWeight: FontWeight.w700)),
    ]),
  ));
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: CUIDADOS
// ══════════════════════════════════════════════════════
class _SectionCuidados extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SecTitle(
        eyebrow: 'MANEJO AGRONÓMICO',
        title: 'Recomendaciones Clave',
        sub: 'Lineamientos técnicos para una producción eficiente, responsable y sostenible.',
      ),
      _ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Prácticas Esenciales', style: TextStyle(color: aLight, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        ...[
          'Manejo responsable del riego: el aguacate es muy sensible al exceso de agua. Mantener suelo húmedo con buen drenaje para evitar Phytophthora.',
          'Fertilización balanceada según etapa vegetativa y análisis foliar periódico para ajustar la nutrición.',
          'Monitoreo constante de plagas como el barrenador del tronco (Copturus aguacatae) y la mosca del fruto.',
          'Poda técnica anual para mejorar la entrada de luz, aireación del follaje y reducir la carga alternante.',
          'Control preventivo de enfermedades fúngicas como la antracnosis, especialmente en épocas lluviosas.',
        ].map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('▸ ', style: TextStyle(color: aAccent, fontSize: 14, fontWeight: FontWeight.w800)),
            Expanded(child: Text(e, style: const TextStyle(color: aMuted, fontSize: 12.5, height: 1.6))),
          ]),
        )),
      ])),
      Row(children: [
        Expanded(child: _MiniInfoCard(
          icon: Icons.water_drop_rounded,
          title: 'Riego',
          desc: 'Técnicas y\nfrecuencias óptimas.',
          detail: 'Riego por goteo con sensor de humedad. Campo entre 50–75% capacidad. Árbol adulto: 60–80 L/día en verano.',
        )),
        const SizedBox(width: 12),
        Expanded(child: _MiniInfoCard(
          icon: Icons.eco_rounded,
          title: 'Fertilización',
          desc: 'Nutrientes clave\npor etapa.',
          detail: 'Prioritarios: N, K, Zn. pH óptimo 5.5–6.5. Análisis foliar anual obligatorio.',
        )),
      ]),
      const SizedBox(height: 16),
      _ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Enfermedades Principales', style: TextStyle(color: aLight, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        ...[
          ('Phytophthora cinnamomi', 'Pudrición de raíz por exceso de agua. La más destructiva del cultivo.', aDanger),
          ('Antracnosis',           'Hongo fúngico que afecta frutos. Control con fungicidas preventivos.', aGold),
          ('Barrenador del tronco', 'Copturus aguacatae. Control con trampas y manejo preventivo.',           aAccent),
        ].map((d) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: d.$3.withOpacity(0.12), borderRadius: BorderRadius.circular(999)),
              child: Text(d.$1, style: TextStyle(color: d.$3, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(d.$2, style: const TextStyle(color: aMuted, fontSize: 12, height: 1.4))),
          ]),
        )),
      ])),
    ]);
  }
}

class _MiniInfoCard extends StatefulWidget {
  final IconData icon;
  final String title, desc, detail;
  const _MiniInfoCard({required this.icon, required this.title, required this.desc, required this.detail});
  @override
  State<_MiniInfoCard> createState() => _MiniInfoCardState();
}

class _MiniInfoCardState extends State<_MiniInfoCard> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _open = !_open),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: aCardBg, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _open ? aAccent.withOpacity(0.5) : aBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(widget.icon, color: aLight, size: 22),
          const SizedBox(height: 8),
          Text(widget.title, style: const TextStyle(color: aCream, fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 4),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            child: Text(_open ? widget.detail : widget.desc,
                style: const TextStyle(color: aMuted, fontSize: 11.5, height: 1.5)),
          ),
          const SizedBox(height: 6),
          Text(_open ? 'Menos ↑' : 'Ver más ↓',
              style: const TextStyle(color: aAccent, fontSize: 11, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: MÉTRICAS
// ══════════════════════════════════════════════════════
class _SectionMetricas extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SecTitle(
        eyebrow: 'PARÁMETROS TÉCNICOS',
        title: 'Indicadores del Cultivo',
        sub: 'Rangos agronómicos esenciales para el desarrollo óptimo del aguacate.',
      ),
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12, mainAxisSpacing: 12,
        childAspectRatio: 1.1,
        children: const [
          _MetricCard(label: 'Temperatura',   value: '15° – 30°C',      desc: 'Rango térmico ideal para crecimiento vegetativo y formación del fruto.'),
          _MetricCard(label: 'Riego',         value: 'Controlado',       desc: 'Suelo húmedo con buen drenaje. Evitar encharcamiento y estrés radicular.'),
          _MetricCard(label: 'Tipo de Suelo', value: 'Franco–Arenoso',   desc: 'Bien aireado, buen drenaje y pH entre 5.5 y 6.5.'),
          _MetricCard(label: 'Altitud',       value: '1.200–2.500 m',    desc: 'Zonas de media y alta montaña que favorecen floración y calidad del fruto.'),
        ],
      ),
      const SizedBox(height: 16),
      _ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Rendimientos por Variedad', style: TextStyle(color: aLight, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        ...(_variedadesPrincipales + _variedadesComp).map((v) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Expanded(child: Text(v.nombre, style: const TextStyle(color: aCream, fontSize: 12.5, fontWeight: FontWeight.w600))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: aAccent.withOpacity(0.12), borderRadius: BorderRadius.circular(999)),
              child: Text(v.estimatedProduction, style: const TextStyle(color: aLight, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ]),
        )),
      ])),
    ]);
  }
}

class _MetricCard extends StatelessWidget {
  final String label, value, desc;
  const _MetricCard({required this.label, required this.value, required this.desc});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: aCardBg, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: aBorder),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: aAccent, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 2)),
      const SizedBox(height: 8),
      Text(value, style: const TextStyle(color: aLight, fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(desc, style: const TextStyle(color: aMuted, fontSize: 11, height: 1.5)),
    ]),
  );
}
