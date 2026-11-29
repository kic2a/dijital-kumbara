import 'package:material_ui/material_ui.dart';

class RozetItem {
  final String id;
  final String baslik;
  final String aciklama;
  final String durumMetni;
  final bool kazanildi;
  final IconData ikon;

  const RozetItem({
    required this.id,
    required this.baslik,
    required this.aciklama,
    required this.durumMetni,
    required this.kazanildi,
    required this.ikon,
  });
}

class RozetlerEkrani extends StatefulWidget {
  const RozetlerEkrani({super.key});

  @override
  State<RozetlerEkrani> createState() => _RozetlerEkraniState();
}

class _RozetlerEkraniState extends State<RozetlerEkrani> {
  // 0: Tümü, 1: Kazanılan, 2: Kilitli
  int seciliFiltre = 0;

  bool haftalikHarclikAktif = true;
  bool kucukBirikimAktif = true;
  String hatirlatmaSikligi = 'Haftalık';

  final List<String> siklikSecenekleri = const [
    'Günlük',
    'Haftalık',
    'Aylık',
  ];

  final List<RozetItem> rozetler = const [
    RozetItem(
      id: 'r1',
      baslik: 'İlk Zarfın Temeli',
      aciklama: 'İlk dijital kumbaranı oluşturdun ve hedefini belirledin.',
      durumMetni: '12 May tarihinde açıldı',
      kazanildi: true,
      ikon: Icons.track_changes,
    ),
    RozetItem(
      id: 'r2',
      baslik: 'Altın Avcısı',
      aciklama: 'Kumbarana ilk fiziksel gram altını başarıyla ekledin.',
      durumMetni: '22 May tarihinde açıldı',
      kazanildi: true,
      ikon: Icons.auto_awesome,
    ),
    RozetItem(
      id: 'r3',
      baslik: 'Hedef Fatihi',
      aciklama: 'Bir kumbaranın hedef tutarına yüzde yüz ulaştın.',
      durumMetni: '29 May tarihinde açıldı',
      kazanildi: true,
      ikon: Icons.emoji_events_outlined,
    ),
    RozetItem(
      id: 'r4',
      baslik: 'İstikrarlı Zarfçı',
      aciklama: 'Birikim hedeflerine düzenli katkı sağlamaya devam ettin.',
      durumMetni: '29 May tarihinde açıldı',
      kazanildi: true,
      ikon: Icons.savings_outlined,
    ),
    RozetItem(
      id: 'r5',
      baslik: 'Varlık Çeşitlendirici',
      aciklama: 'Kumbaranda TL, altın ve dövizi bir arada toplayarak dengeli sepet kurdun.',
      durumMetni: '27 May tarihinde açıldı',
      kazanildi: true,
      ikon: Icons.toll_outlined,
    ),
    RozetItem(
      id: 'r6',
      baslik: '10 Bin TL Kulübü',
      aciklama: 'Toplam fiziksel varlık değerinde 10.000 TL eşiğini aştın.',
      durumMetni: '24 May tarihinde açıldı',
      kazanildi: true,
      ikon: Icons.military_tech_outlined,
    ),
    RozetItem(
      id: 'r7',
      baslik: 'İstikrar Ustası',
      aciklama: '4 hafta üst üste her hafta fiziksel kumbarana yeni birikim ekledin.',
      durumMetni: 'Kilitli • 4 haftalık seri bekleniyor',
      kazanildi: false,
      ikon: Icons.lock_outline,
    ),
  ];

  int get toplamSayisi => rozetler.length;
  int get kazanilanSayisi => rozetler.where((r) => r.kazanildi).length;
  int get kilitliSayisi => rozetler.where((r) => !r.kazanildi).length;

  List<RozetItem> get filtrelenmisRozetler {
    if (seciliFiltre == 1) {
      return rozetler.where((r) => r.kazanildi).toList();
    }
    if (seciliFiltre == 2) {
      return rozetler.where((r) => !r.kazanildi).toList();
    }
    return rozetler;
  }

  @override
  Widget build(BuildContext context) {
    const Color accentPink = Color(0xFFD81B60);
    const Color softPinkBg = Color(0xFFFCE4EC);
    const Color kazanildiYesil = Color(0xFF16A34A);

    final double oran = toplamSayisi == 0
        ? 0.0
        : (kazanilanSayisi / toplamSayisi).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Rozetler & Hatırlatma',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F1F24),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: softPinkBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.military_tech_outlined,
                        color: accentPink,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$kazanilanSayisi / $toplamSayisi Rozet Kazanıldı',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1F1F24),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tasarruf disiplinin geliştikçe yeni rozetler açılır.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: oran,
                    minHeight: 7,
                    backgroundColor: softPinkBg,
                    valueColor: const AlwaysStoppedAnimation<Color>(accentPink),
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
                _FiltreChip(
                  etiket: 'Tümü ($toplamSayisi)',
                  secili: seciliFiltre == 0,
                  onTap: () => setState(() => seciliFiltre = 0),
                ),
                const SizedBox(width: 8),
                _FiltreChip(
                  etiket: 'Kazanılan ($kazanilanSayisi)',
                  secili: seciliFiltre == 1,
                  onTap: () => setState(() => seciliFiltre = 1),
                ),
                const SizedBox(width: 8),
                _FiltreChip(
                  etiket: 'Kilitli ($kilitliSayisi)',
                  secili: seciliFiltre == 2,
                  onTap: () => setState(() => seciliFiltre = 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Başarı Rozetleri',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F1F24),
            ),
          ),
          const SizedBox(height: 12),
          ...filtrelenmisRozetler.map((rozet) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: rozet.kazanildi ? Colors.white : const Color(0xFFF9F8FA),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: rozet.kazanildi
                          ? softPinkBg
                          : const Color(0xFFECECEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      rozet.ikon,
                      color: rozet.kazanildi
                          ? accentPink
                          : const Color(0xFF9CA3AF),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                rozet.baslik,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F1F24),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 3.5,
                                  backgroundColor: rozet.kazanildi
                                      ? kazanildiYesil
                                      : const Color(0xFF9CA3AF),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  rozet.kazanildi ? 'Kazanıldı' : 'Kilitli',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: rozet.kazanildi
                                        ? kazanildiYesil
                                        : const Color(0xFF9CA3AF),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          rozet.aciklama,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          rozet.durumMetni,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 14),
          const Text(
            'Tasarruf Dürtüleri (Nudge)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F1F24),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: softPinkBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.event_available_outlined,
                        color: accentPink,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Haftalık Harçlık Hatırlatıcısı',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F1F24),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Hafta sonu kalan bozuk paraları zarfa at',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: haftalikHarclikAktif,
                      activeThumbColor: Colors.white,
                      activeTrackColor: accentPink,
                      onChanged: (val) =>
                          setState(() => haftalikHarclikAktif = val),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: softPinkBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_none_outlined,
                        color: accentPink,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Küçük Birikim Dürtüsü',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F1F24),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Gereksiz kahve/atıştırmalık yerine kumbaraya at',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: kucukBirikimAktif,
                      activeThumbColor: Colors.white,
                      activeTrackColor: accentPink,
                      onChanged: (val) =>
                          setState(() => kucukBirikimAktif = val),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Hatırlatma Sıklığı',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: siklikSecenekleri.map((siklik) {
                            final secili = hatirlatmaSikligi == siklik;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(siklik),
                                selected: secili,
                                onSelected: (_) =>
                                    setState(() => hatirlatmaSikligi = siklik),
                                selectedColor: const Color(0xFF1F1F24),
                                backgroundColor: const Color(0xFFF3F4F6),
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: secili
                                      ? Colors.white
                                      : const Color(0xFF374151),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  side: BorderSide.none,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltreChip extends StatelessWidget {
  final String etiket;
  final bool secili;
  final VoidCallback onTap;

  const _FiltreChip({
    required this.etiket,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(etiket),
      selected: secili,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFF1F1F24),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: secili ? Colors.white : const Color(0xFF4B5563),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }
}
