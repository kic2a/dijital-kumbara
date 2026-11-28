import 'package:flutter/material.dart';

class BultenYazisi {
  final String id;
  final String kategori;
  final String tarih;
  final String baslik;
  final String ozet;
  final IconData kategoriIkonu;

  const BultenYazisi({
    required this.id,
    required this.kategori,
    required this.tarih,
    required this.baslik,
    required this.ozet,
    required this.kategoriIkonu,
  });
}

class SadeBultenEkrani extends StatefulWidget {
  const SadeBultenEkrani({super.key});

  @override
  State<SadeBultenEkrani> createState() => _SadeBultenEkraniState();
}

class _SadeBultenEkraniState extends State<SadeBultenEkrani> {
  String seciliKategori = 'Tümü';
  final Set<String> kaydedilenIdler = {};

  final List<String> kategoriler = const [
    'Tümü',
    'Piyasa & Faiz',
    'Altın & Değerli',
    'Tasarruf İpucu',
  ];

  final List<BultenYazisi> yazilar = const [
    BultenYazisi(
      id: 'b1',
      kategori: 'Piyasa & Faiz',
      tarih: '31 May',
      baslik: 'Merkez Bankası Faizi Sabit Bıraktı',
      ozet:
          'Politika faizi bu ay yüzde 50 düzeyinde korundu. Birikimlerini mevduatta veya fiziksel tutanlar için getiri dengesi stabil seyrini sürdürüyor.',
      kategoriIkonu: Icons.trending_up,
    ),
    BultenYazisi(
      id: 'b2',
      kategori: 'Altın & Değerli',
      tarih: '30 May',
      baslik: 'Gram Altın 2.450 TL Bandında Dengelendi',
      ozet:
          'Küresel ons fiyatları ve iç piyasa talebiyle birlikte gram altın serbest piyasada 2.450 TL bandına yerleşti.',
      kategoriIkonu: Icons.toll_outlined,
    ),
    BultenYazisi(
      id: 'b3',
      kategori: 'Piyasa & Faiz',
      tarih: '28 May',
      baslik: 'Döviz Paritelerinde Haftalık Görünüm',
      ozet:
          'Dolar ve Avro pariteleri haftayı dar bantta tamamlarken, fiziksel döviz biriktirenler için reel getiri hesaplamalarında enflasyon farkını gözetmek önem taşıyor.',
      kategoriIkonu: Icons.trending_up,
    ),
    BultenYazisi(
      id: 'b4',
      kategori: 'Altın & Değerli',
      tarih: '25 May',
      baslik: 'Çeyrek mi Gram Altın mı Tercih Edilmeli?',
      ozet:
          'İşçilik farkı düşük olan sertifikalı gram altınlar, öğrenci ve genç tasarrufçuların bütçelerine esnek alım avantajı sağladığı için öne çıkıyor.',
      kategoriIkonu: Icons.toll_outlined,
    ),
    BultenYazisi(
      id: 'b5',
      kategori: 'Tasarruf İpucu',
      tarih: '23 May',
      baslik: '50/30/20 Kuralını Zarf Sistemine Uyarlamak',
      ozet:
          'Gelirinizin yüzde 20\'sini doğrudan fiziksel birikim zarfına ayırarak harcamadan önce biriktirme disiplinini kolayca oturtun.',
      kategoriIkonu: Icons.lightbulb_outline,
    ),
  ];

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${yazi.baslik}" özet metni paylaşıma hazırlandı.'),
        duration: const Duration(seconds: 1),
      ),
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
          const Text(
            'Sade Bülten',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F1F24),
              letterSpacing: -0.5,
            ),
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
                  if (kat == 'Tasarruf İpucu') {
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
          ...filtrelenmisYazilar.map((yazi) {
            final kaydedildi = kaydedilenIdler.contains(yazi.id);
            return Container(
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
                    ],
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
