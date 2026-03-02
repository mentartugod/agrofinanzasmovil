import 'package:flutter/material.dart';
import 'hamburger_menu.dart';

// ══════════════════════════════════════════════════════
//  COLORES - Tema Café
// ══════════════════════════════════════════════════════
const Color cDark    = Color(0xFF1A0E08);
const Color cMid     = Color(0xFF2C1810);
const Color cWarm    = Color(0xFF3D2012);
const Color cAccent  = Color(0xFFC8722A);
const Color cGold    = Color(0xFFE8A84C);
const Color cCream   = Color(0xFFF5EAD8);
const Color cLight   = Color(0xFFD4B896);
const Color cMuted   = Color(0x72F5EAD8);
const Color cCardBg  = Color(0xFF2C1810);
const Color cBorder  = Color(0x2EC8722A);

// ══════════════════════════════════════════════════════
//  DATOS
// ══════════════════════════════════════════════════════
class _CoffeeItem {
  final String key, eyebrow, title, img, desc;
  final List<(String, String)> stats;
  final String tagsTitle;
  final List<String> tags;
  const _CoffeeItem({
    required this.key, required this.eyebrow, required this.title,
    required this.img, required this.desc, required this.stats,
    required this.tagsTitle, required this.tags,
  });
}

const List<_CoffeeItem> _variedades = [
  _CoffeeItem(
    key: 'arabica', eyebrow: 'Variedad Premium', title: 'Café Arábica',
    img: 'https://cafeyciencia.com/wp-content/uploads/2018/02/2018-02-01-4.png',
    desc: 'La especie de mayor valor comercial, cultivada entre 1.200 y 2.200 msnm. Menos cafeína que el Robusta, sabor suave y dulce con notas de frutas, flores y chocolate.',
    stats: [('Cafeína', '~1.5%'), ('Altitud', '1.200–2.200m'), ('Acidez', 'Alta–Media')],
    tagsTitle: 'Perfil de sabor', tags: ['Dulce', 'Aromático', 'Frutal', 'Floral', 'Suave'],
  ),
  _CoffeeItem(
    key: 'robusta', eyebrow: 'Alto Contenido Cafeína', title: 'Café Robusta',
    img: 'https://perfectdailygrind.com/wp-content/uploads/2020/06/Fine-Robusta-Brazil-2.jpg',
    desc: 'Más resistente a plagas, prospera en altitudes bajas. Casi el doble de cafeína que el Arábica, cuerpo intenso. Fundamental en mezclas de espresso y café instantáneo.',
    stats: [('Cafeína', '2.5–4.5%'), ('Altitud', '0–1.000m'), ('Cuerpo', 'Muy Alto')],
    tagsTitle: 'Perfil de sabor', tags: ['Fuerte', 'Amargo', 'Terroso', 'Crema densa'],
  ),
  _CoffeeItem(
    key: 'liberica', eyebrow: 'Variedad Exótica', title: 'Café Liberica',
    img: 'https://api.globy.com/public/market/66ba04c4104aa800965833bd/photos/66ba04c4104aa800965833c4/66ba04c4104aa800965833c4_lg.webp',
    desc: 'Especie poco comercial muy apreciada por conocedores. Granos asimétricos más grandes. Notas ahumadas, maderosas y afrutadas con aroma muy distintivo.',
    stats: [('Cafeína', 'Media–Baja'), ('Origen', 'África Occidental'), ('Prod.', 'Muy Limitada')],
    tagsTitle: 'Perfil de sabor', tags: ['Ahumado', 'Maderoso', 'Floral', 'Exótico'],
  ),
];

const List<_CoffeeItem> _procesos = [
  _CoffeeItem(
    key: 'natural', eyebrow: 'Proceso de Beneficio', title: 'Proceso Natural',
    img: 'https://ineffablecoffee.com/cdn/shop/articles/blog-ineffable-coffee-proceso-natural-featured_31acac96-c706-44cf-a0a5-6d4bd77e8826.jpg?v=1759146546&width=2048',
    desc: 'El más antiguo. El fruto entero se seca al sol 3–6 semanas. El grano absorbe azúcares y aromas de la pulpa generando un perfil intensamente frutal, dulce y con mucho cuerpo.',
    stats: [('Dulzor', 'Muy Alto'), ('Cuerpo', 'Alto'), ('Acidez', 'Baja')],
    tagsTitle: 'Notas de cata', tags: ['Arándano', 'Mango', 'Vino', 'Miel', 'Chocolate negro'],
  ),
  _CoffeeItem(
    key: 'honey', eyebrow: 'Proceso de Beneficio', title: 'Proceso Honey',
    img: 'https://www.cafebritt.com/cdn/shop/articles/blog-honey-processed-coffee_bd5d2a8a-c490-4e49-94a9-95cc3abe69a2.webp?v=1752698091',
    desc: 'Se retira la pulpa pero se deja parte del mucílago. Clasificado en Yellow, Red o Black Honey según la cantidad retenida. Mayor dulzor que el lavado y más limpieza que el natural.',
    stats: [('Dulzor', 'Alto'), ('Cuerpo', 'Medio–Alto'), ('Acidez', 'Media')],
    tagsTitle: 'Notas de cata', tags: ['Durazno', 'Caramelo', 'Miel', 'Albaricoque'],
  ),
  _CoffeeItem(
    key: 'lavado', eyebrow: 'Proceso de Beneficio', title: 'Proceso Lavado',
    img: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS6asjCz-Kgp-WeyY4Uif7RCWzsKGo_cgbSbA&s',
    desc: 'Mucílago eliminado completamente por fermentación y lavado con agua. Produce taza limpia donde el terroir se expresa con claridad. Preferido para cafés de especialidad.',
    stats: [('Dulzor', 'Medio'), ('Limpieza', 'Muy Alta'), ('Acidez', 'Alta y Brillante')],
    tagsTitle: 'Notas de cata', tags: ['Cítrico', 'Limón', 'Té negro', 'Floral'],
  ),
];

const List<_CoffeeItem> _cosecha = [
  _CoffeeItem(
    key: 'selectiva', eyebrow: 'Método Premium', title: 'Cosecha Selectiva',
    img: 'https://perfectdailygrind.com/es/wp-content/uploads/sites/2/2021/01/Recoleccion-Selectiva-1.jpg',
    desc: 'Solo frutos maduros (rojos) cosechados a mano. Recolectores pasan varias veces por la misma planta. Máxima calidad, homogeneidad y precio comercial superior.',
    stats: [('Calidad', 'Muy Alta'), ('Uniformidad', 'Excelente'), ('Costo', 'Alto')],
    tagsTitle: 'Ventajas clave', tags: ['Solo frutos maduros', 'Homogeneidad total', 'Menos defectos'],
  ),
  _CoffeeItem(
    key: 'barrido', eyebrow: 'Método Rápido', title: 'Recolección por Barrido',
    img: 'https://www.eje21.com.co/site/wp-content/uploads/2020/07/recolector-de-cafe.-imagen-gobernacion-de-caldas..jpg',
    desc: 'Toda la rama de una sola pasada, recogiendo frutos en distintos estados de madurez. Más rápido y económico pero afecta la uniformidad del lote.',
    stats: [('Velocidad', 'Alta'), ('Uniformidad', 'Media'), ('Costo', 'Bajo')],
    tagsTitle: 'Consideraciones', tags: ['Rápido', 'Económico', 'Requiere clasificación'],
  ),
  _CoffeeItem(
    key: 'mecanica', eyebrow: 'Método Industrial', title: 'Cosecha Mecánica',
    img: 'https://www.mundocafeto.com/wp-content/uploads/2018/06/1-Recolecci%C3%B3n-mec%C3%A1nica-de-caf%C3%A9-1.jpg',
    desc: 'Máquinas derribadoras o vibradoras. Solo viable en terrenos con pendiente <10%. Aplicado principalmente en Brasil. Maximiza eficiencia pero requiere clasificación intensiva.',
    stats: [('Escala', 'Industrial'), ('Eficiencia', 'Máxima'), ('Terreno', 'Plano <10%')],
    tagsTitle: 'Aplicación típica', tags: ['Brasil', 'Grandes fincas', 'Café commodity'],
  ),
];

// ══════════════════════════════════════════════════════
//  PANTALLA PRINCIPAL
// ══════════════════════════════════════════════════════
class CafeScreen extends StatefulWidget {
  const CafeScreen({super.key});
  @override
  State<CafeScreen> createState() => _CafeScreenState();
}

class _CafeScreenState extends State<CafeScreen> {
  int _section = 0;

  final List<(String, IconData)> _navItems = const [
    ('Variedades', Icons.coffee_rounded),
    ('Proceso',    Icons.science_rounded),
    ('Cosecha',    Icons.agriculture_rounded),
    ('Noticias',   Icons.newspaper_rounded),
  ];

  void _openDetail(BuildContext ctx, _CoffeeItem item) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CoffeeDetailSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cDark,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _HeroSection()),
              SliverPersistentHeader(
                pinned: true,
                delegate: _CafeNavDelegate(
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

  Widget _buildSection(BuildContext ctx) {
    switch (_section) {
      case 0: return _SectionVariedades(onTap: (i) => _openDetail(ctx, i));
      case 1: return _SectionProceso(onTap: (i) => _openDetail(ctx, i));
      case 2: return _SectionCosecha(onTap: (i) => _openDetail(ctx, i));
      case 3: return _SectionNoticias();
      default: return _SectionVariedades(onTap: (i) => _openDetail(ctx, i));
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
      height: 270,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=1200',
            fit: BoxFit.cover,
            color: const Color(0xAA1A0E08),
            colorBlendMode: BlendMode.multiply,
            errorBuilder: (_, __, ___) => Container(color: cMid),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, cDark],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 80, 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Eyebrow
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(width: 18, height: 1, color: cAccent),
                    const SizedBox(width: 8),
                    const Text('AGROFINANZAS', style: TextStyle(color: cAccent, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 4)),
                    const SizedBox(width: 8),
                    Container(width: 18, height: 1, color: cAccent),
                  ]),
                  const SizedBox(height: 12),
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.1),
                      children: [
                        TextSpan(text: 'Cuidado y Manejo\ndel ', style: TextStyle(color: cCream)),
                        TextSpan(text: 'Café', style: TextStyle(color: cGold, fontStyle: FontStyle.italic)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Del cerezo a la taza — variedades, procesos y técnicas que definen el café de calidad.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cMuted, fontSize: 12, height: 1.55),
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
class _CafeNavDelegate extends SliverPersistentHeaderDelegate {
  final List<(String, IconData)> items;
  final int selected;
  final void Function(int) onTap;
  const _CafeNavDelegate({required this.items, required this.selected, required this.onTap});

  @override double get minExtent => 56;
  @override double get maxExtent => 56;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: cMid,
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
                color: sel ? cAccent : cCardBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: sel ? cAccent : cBorder),
              ),
              child: Row(children: [
                Icon(items[i].$2, size: 14, color: sel ? cDark : cMuted),
                const SizedBox(width: 6),
                Text(items[i].$1, style: TextStyle(
                  color: sel ? cDark : cMuted,
                  fontSize: 12.5, fontWeight: FontWeight.w700,
                )),
              ]),
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _CafeNavDelegate old) => old.selected != selected;
}

// ══════════════════════════════════════════════════════
//  WIDGETS REUTILIZABLES
// ══════════════════════════════════════════════════════
class _CCard extends StatelessWidget {
  final Widget child;
  const _CCard({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: cCardBg, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: cBorder),
    ),
    child: child,
  );
}

class _CSecTitle extends StatelessWidget {
  final String eyebrow, title, sub;
  const _CSecTitle({required this.eyebrow, required this.title, required this.sub});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(eyebrow, style: const TextStyle(color: cAccent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 3)),
      const SizedBox(height: 4),
      Text(title, style: const TextStyle(color: cCream, fontSize: 20, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(sub, style: const TextStyle(color: cMuted, fontSize: 12.5, height: 1.5)),
    ]),
  );
}

class _CTag extends StatelessWidget {
  final String text;
  const _CTag(this.text);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: cAccent.withOpacity(0.12), borderRadius: BorderRadius.circular(999),
      border: Border.all(color: cAccent.withOpacity(0.25)),
    ),
    child: Text(text, style: const TextStyle(color: cGold, fontSize: 11, fontWeight: FontWeight.w600)),
  );
}

// Card reutilizable para variedades/cosecha
class _CoffeeCard extends StatelessWidget {
  final _CoffeeItem item;
  final String badge;
  final VoidCallback onTap;
  const _CoffeeCard({required this.item, required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: cCardBg, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cBorder),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            Image.network(item.img, height: 190, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 190, color: cWarm,
                    child: const Center(child: Icon(Icons.coffee_rounded, color: cAccent, size: 50)))),
            Positioned.fill(child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC1A0E08)]),
              ),
            )),
            Positioned(top: 12, right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cDark.withOpacity(0.88), borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: cBorder),
                ),
                child: Text(badge, style: const TextStyle(color: cGold, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: const TextStyle(color: cCream, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(item.desc, style: const TextStyle(color: cMuted, fontSize: 12.5, height: 1.5), maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 14),
              Row(children: item.stats.map((s) => Expanded(child: Column(children: [
                Text(s.$1, style: const TextStyle(color: cAccent, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 3),
                Text(s.$2, style: const TextStyle(color: cCream, fontSize: 11.5, fontWeight: FontWeight.w600)),
              ]))).toList()),
              const SizedBox(height: 12),
              const Row(children: [
                Text('Ver detalles', style: TextStyle(color: cAccent, fontSize: 12, fontWeight: FontWeight.w700)),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, color: cAccent, size: 14),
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
class _CoffeeDetailSheet extends StatelessWidget {
  final _CoffeeItem item;
  const _CoffeeDetailSheet({required this.item});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: cCardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: cBorder)),
        ),
        child: ListView(
          controller: controller,
          padding: EdgeInsets.zero,
          children: [
            // Handle
            Center(child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(width: 40, height: 4, decoration: BoxDecoration(
                color: cBorder, borderRadius: BorderRadius.circular(999),
              )),
            )),
            // Imagen
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(item.img, height: 220, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(height: 220, color: cWarm,
                        child: const Center(child: Icon(Icons.coffee_rounded, color: cAccent, size: 60)))),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.eyebrow, style: const TextStyle(color: cAccent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 3)),
                const SizedBox(height: 6),
                Text(item.title, style: const TextStyle(color: cCream, fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                Text(item.desc, style: const TextStyle(color: cMuted, fontSize: 13, height: 1.7)),
                const SizedBox(height: 20),
                // Stats
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cDark, borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cBorder),
                  ),
                  child: Row(children: item.stats.map((s) => Expanded(child: Column(children: [
                    Text(s.$1, style: const TextStyle(color: cAccent, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(s.$2, style: const TextStyle(color: cCream, fontSize: 13, fontWeight: FontWeight.w700)),
                  ]))).toList()),
                ),
                const SizedBox(height: 20),
                Text(item.tagsTitle, style: const TextStyle(color: cGold, fontSize: 14, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic)),
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: item.tags.map((t) => _CTag(t)).toList()),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: cAccent.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.arrow_back_rounded, color: cGold, size: 16),
                      SizedBox(width: 8),
                      Text('Volver', style: TextStyle(color: cGold, fontSize: 13, fontWeight: FontWeight.w700)),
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

// ══════════════════════════════════════════════════════
//  SECCIÓN: VARIEDADES
// ══════════════════════════════════════════════════════
class _SectionVariedades extends StatelessWidget {
  final void Function(_CoffeeItem) onTap;
  const _SectionVariedades({required this.onTap});

  @override
  Widget build(BuildContext context) {
    const badges = ['Alta Calidad', 'Alta Cafeína', 'Exótico'];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _CSecTitle(
        eyebrow: 'VARIEDADES',
        title: 'Principales Especies',
        sub: 'Cada variedad tiene un perfil único de sabor, cafeína y adaptación climática.',
      ),
      ...List.generate(_variedades.length, (i) => _CoffeeCard(
        item: _variedades[i],
        badge: badges[i],
        onTap: () => onTap(_variedades[i]),
      )),
      // Slider informativo horizontal
      _CSecTitle(
        eyebrow: 'DATOS CLAVE',
        title: 'El Café en Números',
        sub: 'Colombia produce cafés de clase mundial.',
      ),
      SizedBox(
        height: 120,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: const [
            _StatPill(value: '600.000', label: 'Familias\ncafeteras CO', icon: Icons.people_rounded),
            _StatPill(value: '800K', label: 'Ton/año\nproducción CO', icon: Icons.local_shipping_rounded),
            _StatPill(value: '1.200m', label: 'Altitud\nmínima ideal', icon: Icons.terrain_rounded),
            _StatPill(value: '3°C', label: 'Variación\nideal anual', icon: Icons.thermostat_rounded),
            _StatPill(value: '80%', label: 'Arábica del\nmercado global', icon: Icons.bar_chart_rounded),
          ],
        ),
      ),
      const SizedBox(height: 16),
    ]);
  }
}

class _StatPill extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _StatPill({required this.value, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    width: 130,
    margin: const EdgeInsets.only(right: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: cCardBg, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: cBorder),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: cAccent, size: 20),
      const SizedBox(height: 8),
      Text(value, style: const TextStyle(color: cGold, fontSize: 18, fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(color: cMuted, fontSize: 10.5, height: 1.4)),
    ]),
  );
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: PROCESO
// ══════════════════════════════════════════════════════
class _SectionProceso extends StatelessWidget {
  final void Function(_CoffeeItem) onTap;
  const _SectionProceso({required this.onTap});

  // Timeline del cerezo a la taza
  static const List<(String, IconData, String)> _etapas = [
    ('Cultivo & Recolección',   Icons.grass_rounded,         'La cereza madura es cosechada manual o mecánicamente según el sistema productivo.'),
    ('Beneficio (Despulpado)',   Icons.settings_rounded,      'Se retira la pulpa exterior para exponer el grano y comenzar el desarrollo de aromas.'),
    ('Fermentación & Lavado',   Icons.water_drop_rounded,    'Proceso clave para desarrollar los precursores aromáticos y la acidez característica.'),
    ('Secado',                  Icons.wb_sunny_rounded,      'Se reduce la humedad del grano al 10–12% para garantizar su conservación.'),
    ('Trilla & Exportación',    Icons.inventory_2_rounded,   'Se retira el pergamino, se clasifica por calidad y se prepara para exportación.'),
    ('Tostado',                 Icons.local_fire_department_rounded, 'El perfil final — claro, medio u oscuro — nace en esta etapa crítica y artesanal.'),
  ];

  @override
  Widget build(BuildContext context) {
    const procesoBadges = ['Natural', 'Honey', 'Lavado'];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _CSecTitle(
        eyebrow: 'PROCESO',
        title: 'Del Cerezo a la Taza',
        sub: 'Cada paso del procesado transforma el grano y construye el sabor final.',
      ),
      // Timeline
      _CCard(child: Column(children: List.generate(_etapas.length, (i) {
        final e = _etapas[i];
        final isLast = i == _etapas.length - 1;
        return IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: cWarm, shape: BoxShape.circle,
                  border: Border.all(color: cAccent.withOpacity(0.4), width: 2),
                ),
                child: Icon(e.$2, color: cGold, size: 16),
              ),
              if (!isLast) Expanded(child: Container(width: 1, color: cBorder)),
            ]),
            const SizedBox(width: 14),
            Expanded(child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20, top: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.$1, style: const TextStyle(color: cCream, fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 4),
                Text(e.$3, style: const TextStyle(color: cMuted, fontSize: 12, height: 1.5)),
              ]),
            )),
          ]),
        );
      }))),

      _CSecTitle(
        eyebrow: 'MÉTODOS DE BENEFICIO',
        title: 'Procesos de Secado',
        sub: 'El proceso de beneficio define el perfil de sabor del café.',
      ),
      ...List.generate(_procesos.length, (i) => _CoffeeCard(
        item: _procesos[i],
        badge: procesoBadges[i],
        onTap: () => onTap(_procesos[i]),
      )),
    ]);
  }
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: COSECHA
// ══════════════════════════════════════════════════════
class _SectionCosecha extends StatelessWidget {
  final void Function(_CoffeeItem) onTap;
  const _SectionCosecha({required this.onTap});

  @override
  Widget build(BuildContext context) {
    const badges = ['Premium', 'Rápido', 'Industrial'];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _CSecTitle(
        eyebrow: 'COSECHA',
        title: 'Métodos de Recolección',
        sub: 'El método determina la uniformidad y calidad del lote final.',
      ),
      ...List.generate(_cosecha.length, (i) => _CoffeeCard(
        item: _cosecha[i],
        badge: badges[i],
        onTap: () => onTap(_cosecha[i]),
      )),
      // Comparativa
      _CCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Comparativa de Métodos', style: TextStyle(color: cGold, fontSize: 15, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic)),
        const SizedBox(height: 14),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1),
            3: FlexColumnWidth(1),
          },
          children: [
            _tableRow(['Método', 'Calidad', 'Costo', 'Velocidad'], isHeader: true),
            _tableRow(['Selectiva', 'Alta', 'Alto', 'Lenta']),
            _tableRow(['Barrido', 'Media', 'Bajo', 'Rápida']),
            _tableRow(['Mecánica', 'Media', 'Medio', 'Muy alta']),
          ],
        ),
      ])),
    ]);
  }

  TableRow _tableRow(List<String> cells, {bool isHeader = false}) {
    return TableRow(
      decoration: BoxDecoration(
        color: isHeader ? cWarm.withOpacity(0.4) : Colors.transparent,
        border: const Border(bottom: BorderSide(color: cBorder, width: 0.5)),
      ),
      children: cells.map((c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Text(c, style: TextStyle(
          color: isHeader ? cAccent : cMuted,
          fontSize: isHeader ? 10 : 12,
          fontWeight: isHeader ? FontWeight.w800 : FontWeight.w500,
          letterSpacing: isHeader ? 1 : 0,
        )),
      )).toList(),
    );
  }
}

// ══════════════════════════════════════════════════════
//  SECCIÓN: NOTICIAS
// ══════════════════════════════════════════════════════
class _SectionNoticias extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _CSecTitle(
        eyebrow: 'ACTUALIDAD',
        title: 'Mundo Cafetero',
        sub: 'Últimas tendencias, precios y novedades del sector caficultor.',
      ),
      _NoticiaCard(
        img: 'https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=600',
        badge: 'MERCADO', badgeColor: cAccent,
        title: 'Precios del Café en Bolsa',
        desc: 'El café Arábica mantiene tendencia alcista en los mercados internacionales impulsado por la menor cosecha brasileña.',
      ),
      _NoticiaCard(
        img: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600',
        badge: 'ESPECIALIDAD', badgeColor: cGold,
        title: 'Auge del Café de Especialidad',
        desc: 'Colombia consolida su posición como productor de cafés especiales con puntuaciones superiores a 90 puntos SCA.',
      ),
      _NoticiaCard(
        img: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=600',
        badge: 'CLIMA', badgeColor: Color(0xFF3498DB),
        title: 'Impacto del Cambio Climático',
        desc: 'Investigadores proyectan reducción de zonas aptas para café en América Latina hacia 2050 por aumento de temperaturas.',
      ),
      // Recursos
      _CCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Recursos y Entidades', style: TextStyle(color: cGold, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...[
          ('Federación Nacional de Cafeteros', 'federaciondecafeteros.org'),
          ('Cenicafé – Centro de Investigación', 'cenicafe.org'),
          ('ICO – Organización Internacional del Café', 'ico.org'),
        ].map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            const Icon(Icons.open_in_new_rounded, color: cAccent, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.$1, style: const TextStyle(color: cLight, fontSize: 12.5, fontWeight: FontWeight.w600)),
              Text(r.$2, style: const TextStyle(color: cMuted, fontSize: 11)),
            ])),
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
  Widget build(BuildContext context) => _CCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(img, height: 150, width: double.infinity, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(height: 150, color: cWarm,
              child: const Center(child: Icon(Icons.article_rounded, color: cMuted, size: 40)))),
    ),
    const SizedBox(height: 12),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.12), borderRadius: BorderRadius.circular(999),
        border: Border.all(color: badgeColor.withOpacity(0.3)),
      ),
      child: Text(badge, style: TextStyle(color: badgeColor, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
    ),
    const SizedBox(height: 8),
    Text(title, style: const TextStyle(color: cCream, fontSize: 14, fontWeight: FontWeight.w700)),
    const SizedBox(height: 6),
    Text(desc, style: const TextStyle(color: cMuted, fontSize: 12, height: 1.5)),
  ]));
}
