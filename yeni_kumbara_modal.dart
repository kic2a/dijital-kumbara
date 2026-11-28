import 'package:flutter/material.dart';

class YeniKumbaraSonucu {
  final String baslik;
  final double hedefTutar;
  final String kategori;
  final String vade;

  const YeniKumbaraSonucu({
    required this.baslik,
    required this.hedefTutar,
    required this.kategori,
    required this.vade,
  });
}

class YeniKumbaraModal extends StatefulWidget {
  const YeniKumbaraModal({super.key});

  @override
  State<YeniKumbaraModal> createState() => _YeniKumbaraModalState();
}

class _YeniKumbaraModalState extends State<YeniKumbaraModal> {
  final TextEditingController _adController = TextEditingController();
  final TextEditingController _tutarController = TextEditingController();

  String seciliKategori = 'Genel';
  int vadeIndex = 1; // 0: 3 Ay Vade, 1: 6 Ay Vade, 2: 12 Ay Vade

  final List<({String ad, IconData ikon})> kategoriler = const [
    (ad: 'Acil Durum', ikon: Icons.shield_outlined),
    (ad: 'Eğitim', ikon: Icons.school_outlined),
    (ad: 'Tatil & Gezi', ikon: Icons.flight_takeoff_outlined),
    (ad: 'Genel', ikon: Icons.savings_outlined),
  ];

  final List<String> vadeler = const [
    '3 Ay Vade',
    '6 Ay Vade',
    '12 Ay Vade',
  ];

  @override
  void dispose() {
    _adController.dispose();
    _tutarController.dispose();
    super.dispose();
  }

  void _kaydet() {
    final ad = _adController.text.trim();
    final temizTutar = _tutarController.text
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();
    final tutar = double.tryParse(temizTutar) ?? 0;

    if (ad.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir kumbara adı girin.')),
      );
      return;
    }

    if (tutar <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen geçerli bir hedef tutar girin.')),
      );
      return;
    }

    Navigator.of(context).pop(
      YeniKumbaraSonucu(
        baslik: ad,
        hedefTutar: tutar,
        kategori: seciliKategori,
        vade: vadeler[vadeIndex],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color accentPink = Color(0xFFD81B60);
    const Color softPinkBg = Color(0xFFFCE4EC);
    final String aktifVade = vadeler[vadeIndex];
    final String aySayisi = aktifVade.split(' ').first;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Üst Bar: Cancel | Yeni Kumbara Aç
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Text(
                  'Yeni Kumbara Aç',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F1F24),
                  ),
                ),
                const SizedBox(width: 60),
              ],
            ),

            const SizedBox(height: 12),

            // Başlık ve Alt Açıklama
            const Text(
              'Hedef Zarfını Belirle',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1F1F24),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Fiziksel nakit ve altın birikimlerini organize edecek yeni bir kumbara oluştur.',
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Color(0xFF6B7280),
              ),
            ),

            const SizedBox(height: 20),

            // Kumbara Adı Alanı
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: softPinkBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.savings_outlined,
                    color: accentPink,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _adController,
                    decoration: InputDecoration(
                      hintText: 'Kumbara Adı (örn: Dil Kursu)',
                      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                      filled: true,
                      fillColor: const Color(0xFFFCFAFB),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color:
