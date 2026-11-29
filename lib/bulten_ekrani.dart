import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'services/bulten_servisi.dart';

class BultenYazisi {
  final String id;
  final String kategori;
  final String tarih;
  final String baslik;
  final String ozet;
  final String tamMetin;
  final IconData kategoriIkonu;
  final String kaynak;
  final String? link;

  const BultenYazisi({
    required this.id,
    required this.kategori,
    required this.tarih,
    required this.baslik,
    required this.ozet,
    String? tamMetin,
    required this.kategoriIkonu,
    this.kaynak = 'Sade Bülten',
    this.link,
  }) : tamMetin = tamMetin ?? ozet;
}

class SadeBultenEkrani extends StatefulWidget {
  const SadeBultenEkrani({super.key});

  @override
  State<SadeBultenEkrani> createState() => _SadeBultenEkraniState();
}

class _SadeBultenEkraniState extends State<SadeBultenEkrani> {
  String seciliKategori = 'Tümü';
  final Set<String> kaydedilenIdler = {};
  bool _yukleniyor = true;
  bool _canliVeri = false;
  List<BultenYazisi> _canliYazilar = const [];

  final List<String> kategoriler = const [
    'Tümü',
    'Piyasa & Faiz',
    'Altın & Değerli',
    'Ekonomi & Finans',
  ];

  final List<BultenYazisi> _varsayilanYazilar = const [
    BultenYazisi(
      id: 'b1',
      kategori: 'Piyasa & Faiz',
      tarih: 'Güncel',
      baslik: 'Merkez Bankası Faiz Kararı ve Tasarruf Dengesi',
      ozet:
          'Politika faizi beklentileri mevduat ve fiziksel birikim tercihlerini doğrudan etkiliyor. Dengeli sepet yaklaşımı önemini koruyor.',
      kategoriIkonu: Icons.trending_up,
    ),
    BultenYazisi(
      id: 'b2',
      kategori: 'Altın & Değerli',
      tarih: 'Güncel',
      baslik: 'Küresel Ons Fiyatları ve Gram Altın Görünümü',
      ozet:
          'Küresel ons fiyatları ve döviz hareketleriyle birlikte gram altın yatırımcıların güvenli liman odağında kalmayı sürdürüyor.',
      kategoriIkonu: Icons.toll_outlined,
    ),
    BultenYazisi(
      id: 'b3',
      kategori: 'Ekonomi & Finans',
      tarih: 'Güncel',
      baslik: '50/30/20 Kuralını Zarf Sistemine Uyarlamak',
      ozet:
          'Gelirinizin yüzde 20\'sini doğrudan birikim zarfına ayırarak harcamadan önce biriktirme disiplinini kolayca oturtabilirsiniz.',
      kategoriIkonu: Icons.lightbulb_outline,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _haberleriYukle();
  }

  Future<void> _haberleriYukle({bool zorlaYenile = false}) async {
    if (mounted) {
      setState(() => _yukleniyor = true);
    }
    final gelenler = await BultenServisi.haberleriGetir(
      zorlaYenile: zorlaYenile,
    );
    if (!mounted) return;
    setState(() {
      if (gelenler.isNotEmpty) {
        _canliYazilar = gelenler
            .map(
              (h) => BultenYazisi(
                id: h.id,
                kategori: h.kategori,
                tarih: h.tarih,
                baslik: h.baslik,
                ozet: h.ozet,
                tamMetin: h.tamMetin,
                kategoriIkonu: h.kategoriIkonu,
                kaynak: h.kaynak,
                link: h.link,
              ),
            )
            .toList();
        _canliVeri = true;
      }
      _yukleniyor = false;
    });
  }

  List<BultenYazisi> get yazilar =>
      _canliYazilar.isNotEmpty ? _canliYazilar : _varsayilanYazilar;

  List<BultenYazisi> get filtrelenmisYazilar {
    if (seciliKategori == 'Tümü') return yazilar;
    return yazilar.where((y) => y.kategori == seciliKategori).toList();
  }

  void _kaydetToggle(BultenYazisi yazi) {
    setState(() {
      if (kaydedilenIdler.contains(yazi.id)) {
        kaydedilenIdler.remove(yazi.id);
      } else {
        kaydedilenIdler.add(yazi.id);
      }
    });

    final kaydedildi = kaydedilenIdler.contains(yazi.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          kaydedildi
              ? '"${yazi.baslik}" kaydedildi.'
              : 'Kaydedilenlerden çıkarıldı.',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _paylas(BultenYazisi yazi) {
    final paylasimMetni = yazi.link != null
        ? '${yazi.baslik}\n${yazi.link}'
        : '${yazi.baslik}\n${yazi.ozet}';
    Clipboard.setData(ClipboardData(text: paylasimMetni));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${yazi.baslik}" panoya kopyalandı.'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _haberDetayAc(BultenYazisi yazi) {
    const Color accentPink = Color(0xFFD81B60);
    const Color softPinkBg = Color(0xFFFCE4EC);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, sheetSetState) {
            final kaydedildi = kaydedilenIdler.contains(yazi.id);
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              minChildSize: 0.45,
              maxChildSize: 0.92,
              builder: (_, scrollController) {
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 48,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: softPinkBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  yazi.kategoriIkonu,
                                  size: 14,
                                  color: accentPink,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  yazi.kategori,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: accentPink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            yazi.tarih,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        yazi.baslik,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                          color: Color(0xFF1F1F24),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Kaynak: ${yazi.kaynak}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFE5E7EB)),
                      const SizedBox(height: 16),
                      Text(
                        yazi.tamMetin,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Color(0xFF374151),
                        ),
                      ),
                      if (yazi.link != null && yazi.link!.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F6F9),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.link,
                                size: 18,
                                color: Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  yazi.link!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: yazi.link!),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Haber bağlantısı panoya kopyalandı.',
                                      ),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Kopyala',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: accentPink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _kaydetToggle(yazi);
                                sheetSetState(() {});
                              },
                              icon: Icon(
                                kaydedildi
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                size: 18,
                                color: accentPink,
                              ),
                              label: Text(
                                kaydedildi ? 'Kaydedildi' : 'Kaydet',
                                style: const TextStyle(color: accentPink),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: accentPink),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _paylas(yazi),
                              icon: const Icon(
                                Icons.share_outlined,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Paylaş',
                                style: TextStyle(color: Colors.white),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: accentPink,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color accentPink = Color(0xFFD81B60);
    const Color softPinkBg = Color(0xFFFCE4EC);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sade Bülten',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F1F24),
                  letterSpacing: -0.5,
                ),
              ),
              InkWell(
                onTap: _yukleniyor
                    ? null
                    : () => _haberleriYukle(zorlaYenile: true),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 3.5,
                        backgroundColor: _yukleniyor
                            ? const Color(0xFFB08327)
                            : (_canliVeri
                                  ? const Color(0xFF16A34A)
                                  : accentPink),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _yukleniyor
                            ? 'Yükleniyor'
                            : (_canliVeri ? 'Canlı Akış' : 'Çevrimdışı'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.refresh,
                        size: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFECEAEF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: softPinkBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: accentPink,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Genç Tasarrufçular İçin Sade Finans',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F1F24),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Piyasa terimlerini jargonsuz 2-3 cümlede özetliyoruz. Canlı borsa takibi yerine temel farkındalık sunar.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...kategoriler.map((kat) {
                  final secili = seciliKategori == kat;
                  IconData? chipIcon;
                  if (kat == 'Piyasa & Faiz') chipIcon = Icons.trending_up;
                  if (kat == 'Altın & Değerli') chipIcon = Icons.toll_outlined;
                  if (kat == 'Ekonomi & Finans') {
                    chipIcon = Icons.lightbulb_outline;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: chipIcon != null
                          ? Icon(
                              chipIcon,
                              size: 16,
                              color: secili
                                  ? Colors.white
                                  : const Color(0xFF4B5563),
                            )
                          : null,
                      label: Text(kat),
                      selected: secili,
                      onSelected: (_) => setState(() => seciliKategori = kat),
                      selectedColor: const Color(0xFF1F1F24),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: secili
                            ? Colors.white
                            : const Color(0xFF374151),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_yukleniyor && !_canliVeri)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: CircularProgressIndicator(color: accentPink),
              ),
            )
          else if (filtrelenmisYazilar.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Text(
                'Bu kategoride henüz yeni haber bulunamadı. "Tümü" sekmesinden tüm güncel gelişmeleri görebilirsiniz.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: Color(0xFF6B7280),
                ),
              ),
            )
          else
            ...filtrelenmisYazilar.map((yazi) {
            final kaydedildi = kaydedilenIdler.contains(yazi.id);
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _haberDetayAc(yazi),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            yazi.kategoriIkonu,
                            size: 15,
                            color: const Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            yazi.kategori,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        yazi.tarih,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    yazi.baslik,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F1F24),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    yazi.ozet,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => _kaydetToggle(yazi),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                kaydedildi
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                size: 17,
                                color: kaydedildi
                                    ? accentPink
                                    : const Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                kaydedildi ? 'Kaydedildi' : 'Kaydet',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: kaydedildi
                                      ? accentPink
                                      : const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      InkWell(
                        onTap: () => _paylas(yazi),
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.share_outlined,
                                size: 17,
                                color: Color(0xFF6B7280),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Paylaş',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            yazi.kaynak,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: Color(0xFF9CA3AF),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
        ],
      ),
    );
  }
}
