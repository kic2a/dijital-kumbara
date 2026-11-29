import 'package:material_ui/material_ui.dart';

import 'bulten_ekrani.dart';
import 'giris_ekrani.dart';
import 'kumbaralar.dart';
import 'kur_ekrani.dart';
import 'rozetler_ekrani.dart';
import 'services/auth_servisi.dart';
import 'yeni_1.dart';
import 'yeni_kumbara_modal.dart';

void main() {
  runApp(const ZarfBirikimApp());
}

class ZarfBirikimApp extends StatelessWidget {
  const ZarfBirikimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zarf Birikim',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD81B60)),
        scaffoldBackgroundColor: const Color(0xFFF7F6F9),
        useMaterial3: true,
      ),
      home: const _TelefonCerceveliKabuk(),
    );
  }
}

class _TelefonCerceveliKabuk extends StatefulWidget {
  const _TelefonCerceveliKabuk();

  @override
  State<_TelefonCerceveliKabuk> createState() => _TelefonCerceveliKabukState();
}

class _TelefonCerceveliKabukState extends State<_TelefonCerceveliKabuk> {
  KullaniciModeli? _aktifKullanici;

  Future<void> _cikisYap() async {
    await authServisi.cikisYap();
    if (!mounted) return;
    setState(() => _aktifKullanici = null);
  }

  Widget _icerik() {
    if (_aktifKullanici == null) {
      return GirisEkrani(
        servis: authServisi,
        onBasariliGiris: (kullanici) {
          setState(() => _aktifKullanici = kullanici);
        },
      );
    }
    return AnaUygulama(
      kullanici: _aktifKullanici!,
      onCikisYap: _cikisYap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool genisEkran = constraints.maxWidth > 520;
        if (!genisEkran) {
          return _icerik();
        }

        final double maxYukseklik = (constraints.maxHeight - 48).clamp(580.0, 820.0);
        final double genislik = (maxYukseklik * 0.47).clamp(340.0, 395.0);

        return Scaffold(
          backgroundColor: const Color(0xFFD6225B),
          body: Center(
            child: Container(
              width: genislik,
              height: maxYukseklik,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF141416),
                borderRadius: BorderRadius.circular(48),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 32,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(38),
                child: Column(
                  children: [
                    Container(
                      color: const Color(0xFFF7F6F9),
                      padding: const EdgeInsets.only(top: 10, bottom: 6),
                      child: Center(
                        child: Container(
                          width: 96,
                          height: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFF141416),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: _icerik()),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class AnaUygulama extends StatefulWidget {
  const AnaUygulama({
    super.key,
    required this.kullanici,
    required this.onCikisYap,
  });

  final KullaniciModeli kullanici;
  final VoidCallback onCikisYap;

  @override
  State<AnaUygulama> createState() => _AnaUygulamaState();
}

class _AnaUygulamaState extends State<AnaUygulama> {
  int _seciliSekme = 0;
  final List<KumbaraItem> _kumbaralar = List<KumbaraItem>.from(
    varsayilanKumbaralar,
  );

  Future<void> _yeniKumbaraAc() async {
    final yeni = await showModalBottomSheet<KumbaraItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final double yukseklik = MediaQuery.of(sheetContext).size.height * 0.85;
        return SizedBox(
          height: yukseklik,
          child: const YeniKumbaraEkrani(),
        );
      },
    );

    if (yeni != null) {
      setState(() {
        _kumbaralar.insert(0, yeni);
        _seciliSekme = 0;
      });
    }
  }

  Widget _aktifEkran() {
    switch (_seciliSekme) {
      case 0:
        return _KumbaralarEkrani(
          kumbaralar: _kumbaralar,
          kullanici: widget.kullanici,
          onCikisYap: widget.onCikisYap,
        );
      case 1:
        return const KurKiyasEkrani();
      case 2:
        return const SadeBultenEkrani();
      case 3:
        return const RozetlerEkrani();
      default:
        return _KumbaralarEkrani(
          kumbaralar: _kumbaralar,
          kullanici: widget.kullanici,
          onCikisYap: widget.onCikisYap,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F9),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 76),
                child: _aktifEkran(),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _AltMenuOgesi(
                            ikon: Icons.savings_outlined,
                            etiket: 'Kumbaralar',
                            secili: _seciliSekme == 0,
                            onTap: () => setState(() => _seciliSekme = 0),
                          ),
                          _AltMenuOgesi(
                            ikon: Icons.show_chart,
                            etiket: 'Kurlar',
                            secili: _seciliSekme == 1,
                            onTap: () => setState(() => _seciliSekme = 1),
                          ),
                          _AltMenuOgesi(
                            ikon: Icons.article_outlined,
                            etiket: 'Bülten',
                            secili: _seciliSekme == 2,
                            onTap: () => setState(() => _seciliSekme = 2),
                          ),
                          _AltMenuOgesi(
                            ikon: Icons.track_changes,
                            etiket: 'Rozetler',
                            secili: _seciliSekme == 3,
                            onTap: () => setState(() => _seciliSekme = 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 6,
                    shadowColor: const Color(0x26000000),
                    child: InkWell(
                      onTap: _yeniKumbaraAc,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 56,
                        height: 56,
                        child: Icon(
                          Icons.add,
                          color: Color(0xFFD81B60),
                          size: 26,
                        ),
                      ),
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

class _AltMenuOgesi extends StatelessWidget {
  const _AltMenuOgesi({
    required this.ikon,
    required this.etiket,
    required this.secili,
    required this.onTap,
  });

  final IconData ikon;
  final String etiket;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const Color accentPink = Color(0xFFD81B60);
    const Color softPinkBg = Color(0xFFFCE4EC);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: secili ? softPinkBg : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                ikon,
                size: 20,
                color: secili ? accentPink : const Color(0xFF4B5563),
              ),
              const SizedBox(height: 2),
              Text(
                etiket,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: secili ? FontWeight.w700 : FontWeight.w500,
                  color: secili ? accentPink : const Color(0xFF4B5563),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KumbaralarEkrani extends StatelessWidget {
  const _KumbaralarEkrani({
    required this.kumbaralar,
    required this.kullanici,
    required this.onCikisYap,
  });

  final List<KumbaraItem> kumbaralar;
  final KullaniciModeli kullanici;
  final VoidCallback onCikisYap;

  String _formatTl(double deger) {
    final str = deger.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buf.write('.');
      }
      buf.write(str[i]);
    }
    return '₺${buf.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    const Color accentPink = Color(0xFFD81B60);
    const Color softPinkBg = Color(0xFFFCE4EC);

    final double toplamBirikim = kumbaralar.fold(
      0,
      (toplam, item) => toplam + item.mevcutTutar,
    );
    final double toplamHedef = kumbaralar.fold(
      0,
      (toplam, item) => toplam + item.hedefTutar,
    );
    final double genelOran = toplamHedef <= 0
        ? 0.0
        : (toplamBirikim / toplamHedef).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 40),
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      'Kumbaralarım',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F1F24),
                      ),
                    ),
                    Text(
                      kullanici.adSoyad,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Çıkış Yap',
                onPressed: onCikisYap,
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 20,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    backgroundColor: const Color(0xFFF7F6F9),
                    appBar: AppBar(
                      backgroundColor: const Color(0xFFF7F6F9),
                      elevation: 0,
                      scrolledUnderElevation: 0,
                      title: const Text(
                        'Toplam Birikim',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F1F24),
                        ),
                      ),
                    ),
                    body: ToplamBirikimEkrani(kumbaralar: kumbaralar),
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Toplam Fiziksel Birikim',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Varlık Detayı',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: accentPink,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: accentPink,
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 6),
                Text(
                  _formatTl(toplamBirikim),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F1F24),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Hedef: ${_formatTl(toplamHedef)} • ${kumbaralar.length} Zarf',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: genelOran,
                      minHeight: 7,
                      backgroundColor: softPinkBg,
                      valueColor: const AlwaysStoppedAnimation<Color>(accentPink),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Aktif Zarflar',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F1F24),
            ),
          ),
          const SizedBox(height: 12),
          ...kumbaralar.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: softPinkBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.ikon,
                          color: accentPink,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.baslik,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F1F24),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_formatTl(item.mevcutTutar)} / ${_formatTl(item.hedefTutar)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '%${item.yuzde}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: accentPink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: item.oran,
                      minHeight: 6,
                      backgroundColor: softPinkBg,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        accentPink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: item.gorunenEtiketler.map((etiket) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          etiket,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
