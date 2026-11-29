import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'services/piyasa_servisi.dart';

const Color _pembe = Color(0xFFC83B63);
const Color _koyu = Color(0xFF262626);
const Color _gri = Color(0xFF6B6B6B);
const Color _acikGri = Color(0xFFF0F0F0);
const Color _cerceve = Color(0xFFE8E8E8);
const Color _yesil = Color(0xFF4A9A63);

// 2500 -> 2.500
String _binlik(double sayi) {
  final s = sayi.round().toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

// 5964.82 -> 5.964,82
String _paraFormat(double sayi) {
  final parcalar = sayi.toStringAsFixed(2).split('.');
  final tam = _binlik(double.parse(parcalar[0]));
  return '$tam,${parcalar[1]}';
}

// "2500", "2.500", "2.500,50" ve "12,5" yazımlarını okur.
double _tutarOku(String metin) {
  var t = metin.trim();
  if (t.contains(',')) {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(t)) {
    t = t.replaceAll('.', '');
  }
  final sayi = double.tryParse(t);
  if (sayi == null || !sayi.isFinite || sayi < 0) return 0;
  return sayi;
}

BoxDecoration _kart(double kose) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(kose),
    border: Border.all(color: _cerceve),
    boxShadow: const [
      BoxShadow(
        color: Color(0x0F000000),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );
}

class KurKiyasEkrani extends StatefulWidget {
  const KurKiyasEkrani({super.key});

  @override
  State<KurKiyasEkrani> createState() => _KurKiyasEkraniState();
}

class _KurKiyasEkraniState extends State<KurKiyasEkrani> {
  final _kutu = TextEditingController(text: '2500');
  bool piyasaModu = false;
  PiyasaVerisi _veri = PiyasaVerisi.varsayilan;
  bool _yukleniyor = true;
  String? _hataMesaji;
  Timer? _otomatikYenilemeTimer;

  static const hizliTutarlar = [500, 1000, 2500, 5000, 10000];

  double get _gramAltin => _veri.gramAltin;
  double get _dolar => _veri.dolarOrta;
  double get _ceyrek => _veri.ceyrekAltin;
  double get _avro => _veri.avroOrta;

  @override
  void initState() {
    super.initState();
    _kurlariYukle();
    _otomatikYenilemeTimer = Timer.periodic(
      const Duration(minutes: 2),
      (_) => _kurlariYukle(zorlaYenile: true),
    );
  }

  Future<void> _kurlariYukle({bool zorlaYenile = false}) async {
    debugPrint('[KurKiyas] Kurlar yükleniyor (zorlaYenile=$zorlaYenile)');
    if (mounted) {
      setState(() {
        _yukleniyor = true;
        _hataMesaji = null;
      });
    }
    final yeniVeri = await PiyasaServisi.kurlariGetir(
      zorlaYenile: zorlaYenile,
    );
    if (!mounted) return;
    setState(() {
      _veri = yeniVeri;
      _yukleniyor = false;
      _hataMesaji = yeniVeri.canliMi
          ? null
          : 'Canlı kurlar alınamadı, örnek kurlar gösteriliyor.';
    });
    debugPrint(
      '[KurKiyas] Güncellendi: canli=${yeniVeri.canliMi}, '
      'saat=${yeniVeri.guncellemeZamani}, '
      'USD=${yeniVeri.dolarOrta.toStringAsFixed(2)}, '
      'EUR=${yeniVeri.avroOrta.toStringAsFixed(2)}, '
      'Gram=${yeniVeri.gramAltin.toStringAsFixed(2)}',
    );
  }

  @override
  void dispose() {
    _otomatikYenilemeTimer?.cancel();
    _kutu.dispose();
    super.dispose();
  }

  void _hizliSec(int deger) {
    final metin = '$deger';
    setState(() {
      _kutu.value = TextEditingValue(
        text: metin,
        selection: TextSelection.collapsed(offset: metin.length),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final tutar = _tutarOku(_kutu.text);

    return Column(
      children: [
        _baslik(),
        const Divider(height: 1, color: _cerceve),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _tutarKutusu(),
                const SizedBox(height: 16),
                _hizliButonlar(tutar),
                const SizedBox(height: 24),
                _modSecici(),
                const SizedBox(height: 24),
                piyasaModu ? _piyasaKarti() : _kiyasKarti(tutar),
                const SizedBox(height: 28),
                const Text(
                  'Fiziksel Birikim İpucu',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _koyu,
                  ),
                ),
                const SizedBox(height: 14),
                _ipucuKarti(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _baslik() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              'Kur & Kıyas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _koyu,
              ),
            ),
            Text(
              'Fiziksel Birikim Ölçümleri',
              style: TextStyle(fontSize: 13, color: _gri),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tutarKutusu() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _cerceve),
      ),
      child: Row(
        children: [
          const Icon(Icons.swap_horiz, color: _pembe),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _kutu,
              onChanged: (_) => setState(() {}),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 18, color: _koyu),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Tutar girin',
              ),
            ),
          ),
          if (_kutu.text.isNotEmpty)
            IconButton(
              tooltip: 'Temizle',
              onPressed: () => setState(_kutu.clear),
              icon: const Icon(Icons.close, color: Color(0xFF9E9E9E)),
            ),
        ],
      ),
    );
  }

  Widget _hizliButonlar(double tutar) {
    return Row(
      children: [
        for (final deger in hizliTutarlar)
          Expanded(
            child: GestureDetector(
              onTap: () => _hizliSec(deger),
              child: Container(
                height: 42,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tutar == deger ? _koyu : _acikGri,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '₺$deger',
                    style: TextStyle(
                      fontSize: 14,
                      color: tutar == deger ? Colors.white : _gri,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _modSecici() {
    Widget secenek(String yazi, bool piyasa) {
      final aktif = piyasaModu == piyasa;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => piyasaModu = piyasa),
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: aktif ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              yazi,
              style: TextStyle(
                fontSize: 14,
                fontWeight: aktif ? FontWeight.w600 : FontWeight.w400,
                color: aktif ? _koyu : _gri,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFEBEBEB),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          secenek('Varlık Kıyaslayıcı', false),
          secenek('Piyasa Kurları', true),
        ],
      ),
    );
  }

  Widget _kiyasKarti(double tutar) {
    final oran = (tutar / (_gramAltin * 10)).clamp(0.0, 1.0).toDouble();
    final kurus = tutar % 1 == 0
        ? ''
        : ',${tutar.toStringAsFixed(2).split('.')[1]}';
    final tamKisim = _binlik(tutar.truncateToDouble());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _kart(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Elimdeki ₺$tamKisim$kurus Ne Eder?',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _koyu,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _etiket(),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _varlik(
                'Gram Altın',
                Icons.toll_outlined,
                '${(tutar / _gramAltin).toStringAsFixed(2)} gr',
                '1 gr = ₺${_binlik(_gramAltin)}',
              ),
              const SizedBox(width: 12),
              _varlik(
                'Amerikan Doları',
                Icons.attach_money,
                '\$${(tutar / _dolar).toStringAsFixed(1)}',
                '1 \$ = ₺${_dolar.toStringAsFixed(2)}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _varlik(
                'Çeyrek Altın',
                Icons.auto_awesome_outlined,
                '${(tutar / _ceyrek).toStringAsFixed(2)} adet',
                '1 çeyrek = ₺${_binlik(_ceyrek)}',
              ),
              const SizedBox(width: 12),
              _varlik(
                'Avro (EUR)',
                Icons.radio_button_checked,
                '€${(tutar / _avro).toStringAsFixed(1)}',
                '1 € = ₺${_avro.toStringAsFixed(2)}',
              ),
            ],
          ),
          const SizedBox(height: 22),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: oran,
              minHeight: 7,
              backgroundColor: _acikGri,
              valueColor: const AlwaysStoppedAnimation<Color>(_pembe),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '10 gram altın hedefi: %${(oran * 100).round()}',
            style: const TextStyle(fontSize: 13, color: _gri),
          ),
        ],
      ),
    );
  }

  Widget _etiket() {
    final bool canli = _veri.canliMi;
    final String metin = _yukleniyor
        ? 'Yenileniyor...'
        : (canli
              ? 'Canlı • ${_veri.guncellemeZamani}'
              : (_hataMesaji != null ? 'Hata • Yenile' : 'Örnek Kur'));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _yukleniyor
            ? null
            : () {
                debugPrint('[KurKiyas] Canlı yenile butonuna tıklandı');
                _kurlariYukle(zorlaYenile: true);
              },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _acikGri,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_yukleniyor)
                const SizedBox(
                  width: 11,
                  height: 11,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: _pembe,
                  ),
                )
              else
                CircleAvatar(
                  radius: 3.5,
                  backgroundColor: canli ? _yesil : _pembe,
                ),
              const SizedBox(width: 6),
              Text(metin, style: const TextStyle(fontSize: 12, color: _koyu)),
              const SizedBox(width: 4),
              Icon(
                Icons.refresh,
                size: 13,
                color: _yukleniyor ? const Color(0xFF9E9E9E) : _gri,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _varlik(String ad, IconData ikon, String deger, String kur) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: _kart(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ad,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: _gri),
                  ),
                ),
                Icon(ikon, size: 20, color: const Color(0xFF9E9E9E)),
              ],
            ),
            const SizedBox(height: 14),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                deger,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _koyu,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.trending_up, size: 15, color: _yesil),
                const SizedBox(width: 4),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      kur,
                      style: const TextStyle(fontSize: 13, color: _yesil),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _piyasaKarti() {
    final satirlar = [
      ('Gram Altın', '₺${_paraFormat(_gramAltin)}', _veri.gramDegisim),
      ('Çeyrek Altın', '₺${_paraFormat(_ceyrek)}', _veri.ceyrekDegisim),
      ('Amerikan Doları', '₺${_paraFormat(_dolar)}', _veri.dolarDegisim),
      ('Avro (EUR)', '₺${_paraFormat(_avro)}', _veri.avroDegisim),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _kart(28),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Piyasa Kurları',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _koyu,
                  ),
                ),
              ),
              _etiket(),
            ],
          ),
          const SizedBox(height: 8),
          for (final satir in satirlar)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(satir.$1, style: const TextStyle(color: _gri)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (satir.$3 != null && satir.$3!.isNotEmpty) ...[
                        Text(
                          satir.$3!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: satir.$3!.contains('-') ? _pembe : _yesil,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        satir.$2,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _koyu,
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

  Widget _ipucuKarti() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _kart(28),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Color(0xFFB08327)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Küçük Paralar Büyük Altınlara',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _koyu,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14),
          Text(
            'Haftalık bozuk ve küçük kağıt paralarınızı zarfta biriktirin. '
            'Birikiminizin kaç gram altına karşılık geldiğini takip ederek '
            'hedefinize ne kadar yaklaştığınızı görebilirsiniz.',
            style: TextStyle(fontSize: 14, height: 1.5, color: _gri),
          ),
        ],
      ),
    );
  }
}
