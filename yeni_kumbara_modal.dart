import 'package:material_ui/material_ui.dart';

import 'kumbaralar.dart';

const Color _pembe = Color(0xFFC83B63);
const Color _koyu = Color(0xFF262626);
const Color _gri = Color(0xFF6B6B6B);
const Color _soluk = Color(0xFFA6A6A6);
const Color _acikGri = Color(0xFFEFEFEF);
const Color _cerceve = Color(0xFFBDBDBD);

// "15000", "15.000" ve "15.000,50" yazımlarını okur.
// Geçersiz veya sıfır/negatif değerlerde null döner.
double? _tutarOku(String metin) {
  var t = metin.trim();
  if (t.contains(',')) {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(t)) {
    t = t.replaceAll('.', '');
  }
  final sayi = double.tryParse(t);
  if (sayi == null || !sayi.isFinite || sayi <= 0) return null;
  return sayi;
}

class YeniKumbaraEkrani extends StatefulWidget {
  const YeniKumbaraEkrani({super.key});

  @override
  State<YeniKumbaraEkrani> createState() => _YeniKumbaraEkraniState();
}

class _YeniKumbaraEkraniState extends State<YeniKumbaraEkrani> {
  static const List<(String, IconData)> kategoriler = [
    ('Acil Durum', Icons.gpp_maybe_outlined),
    ('Eğitim', Icons.school_outlined),
    ('Tatil & Gezi', Icons.flight_outlined),
    ('Genel', Icons.savings_outlined),
  ];

  final _adKutusu = TextEditingController();
  final _tutarKutusu = TextEditingController();
  int seciliKategori = 3; // Genel
  String? adHatasi;
  String? tutarHatasi;

  @override
  void dispose() {
    _adKutusu.dispose();
    _tutarKutusu.dispose();
    super.dispose();
  }

  void _olustur() {
    final ad = _adKutusu.text.trim();
    final hedef = _tutarOku(_tutarKutusu.text);

    setState(() {
      adHatasi = ad.isEmpty ? 'Kumbara adı gir.' : null;
      tutarHatasi = hedef == null ? 'Geçerli bir tutar gir.' : null;
    });
    if (ad.isEmpty || hedef == null) return;

    Navigator.pop(
      context,
      KumbaraItem(
        baslik: ad,
        mevcutTutar: 0,
        hedefTutar: hedef,
        etiketler: const [],
        ikon: kategoriler[seciliKategori].$2,
      ),
    );
  }

  InputDecoration _kutuStili(String ipucu, String? hata) {
    OutlineInputBorder kenar(Color renk) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(34),
          borderSide: BorderSide(color: renk),
        );

    return InputDecoration(
      hintText: ipucu,
      hintStyle: const TextStyle(color: _soluk),
      errorText: hata,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      enabledBorder: kenar(_cerceve),
      focusedBorder: kenar(_pembe),
      errorBorder: kenar(Colors.red),
      focusedErrorBorder: kenar(Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Klavye açılınca içerik yukarı çıkar.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 56,
            height: 4,
            decoration: BoxDecoration(
              color: _cerceve,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          _ustSatir(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Hedef Zarfını Belirle',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _koyu,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Fiziksel nakit ve altın birikimlerini organize edecek '
                    'yeni bir kumbara oluştur.',
                    style: TextStyle(fontSize: 14, height: 1.4, color: _gri),
                  ),
                  const SizedBox(height: 24),
                  _adSatiri(),
                  const SizedBox(height: 20),
                  _altBaslik('Hedef Tutar (₺)'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _tutarKutusu,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: _kutuStili('Örn: 15.000', tutarHatasi),
                  ),
                  const SizedBox(height: 24),
                  _altBaslik('Kategori Seçimi'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (int i = 0; i < kategoriler.length; i++)
                        _kategoriButonu(i),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _vadeSatiri(),
                ],
              ),
            ),
          ),
          _olusturButonu(),
        ],
      ),
    );
  }

  Widget _ustSatir() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: _koyu),
              child: const Text('Vazgeç', style: TextStyle(fontSize: 16)),
            ),
          ),
          const Expanded(
            child: Text(
              'Yeni Kumbara Aç',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _koyu,
              ),
            ),
          ),
          const SizedBox(width: 80),
        ],
      ),
    );
  }

  Widget _adSatiri() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: _acikGri,
            shape: BoxShape.circle,
          ),
          child: Icon(
            kategoriler[seciliKategori].$2,
            color: _pembe,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: TextField(
            controller: _adKutusu,
            textInputAction: TextInputAction.next,
            maxLength: 40,
            decoration: _kutuStili(
              'Kumbara Adı (örn: Dil Kursu)',
              adHatasi,
            ).copyWith(counterText: ''),
          ),
        ),
      ],
    );
  }

  Widget _altBaslik(String yazi) {
    return Text(
      yazi,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: _koyu,
      ),
    );
  }

  Widget _kategoriButonu(int i) {
    final secili = seciliKategori == i;
    final renk = secili ? Colors.white : _gri;

    return GestureDetector(
      onTap: () => setState(() => seciliKategori = i),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: secili ? _koyu : _acikGri,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(kategoriler[i].$2, size: 18, color: renk),
            const SizedBox(width: 6),
            Text(
              kategoriler[i].$1,
              style: TextStyle(fontSize: 14, color: renk),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vadeSatiri() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _acikGri,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.event_outlined, color: _gri),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hedef Vade Hatırlatıcısı',
                style: TextStyle(fontSize: 15, color: _koyu),
              ),
              SizedBox(height: 2),
              Text(
                'Zarfını 6 ay içinde tamamlama hedefi',
                style: TextStyle(fontSize: 12, color: _gri),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _acikGri,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            '6 Ay Vade',
            style: TextStyle(fontSize: 12, color: _gri),
          ),
        ),
      ],
    );
  }

  Widget _olusturButonu() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(32, 18, 32, 18),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFAFA),
        border: Border(top: BorderSide(color: Color(0xFFE8E8E8))),
      ),
      child: OutlinedButton(
        onPressed: _olustur,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: _koyu,
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: _cerceve),
          shape: const StadiumBorder(),
        ),
        child: const Text(
          'Kumbara Oluştur',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
