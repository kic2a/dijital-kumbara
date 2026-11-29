import 'package:material_ui/material_ui.dart';

import 'kumbaralar.dart';
import 'kur_servisi.dart';

const Color _pembe = Color(0xFFC83B63);
const Color _gri = Color(0xFF6B6B6B);
const Color _acikGri = Color(0xFFF0F0F0);

const List<String> _varliklar = [
  'Nakit TL',
  'Dolar',
  'Avro',
  'Gram Altın',
  'Çeyrek Altın',
];

// Girilen miktarlar sekme değişince korunur,
// uygulama kapanınca silinir.
final Map<String, double> _miktarlar = {for (final v in _varliklar) v: 0};

String _tl(double sayi) {
  final s = sayi.round().toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '₺$b';
}

// "1500", "1.500" ve "2,5" yazımlarını okur.
double? _sayiOku(String metin) {
  var t = metin.trim();
  if (t.isEmpty) return 0;
  if (t.contains(',')) {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^[1-9]\d{0,2}(\.\d{3})+$').hasMatch(t)) {
    t = t.replaceAll('.', '');
  }
  final sayi = double.tryParse(t);
  if (sayi == null || !sayi.isFinite || sayi < 0) return null;
  return sayi;
}

class ToplamBirikimEkrani extends StatefulWidget {
  const ToplamBirikimEkrani({super.key, required this.kumbaralar});

  final List<KumbaraItem> kumbaralar;

  @override
  State<ToplamBirikimEkrani> createState() => _ToplamBirikimEkraniState();
}

class _ToplamBirikimEkraniState extends State<ToplamBirikimEkrani> {
  late Future<Kurlar> _kurlar = kurlariGetir();

  void _yenile() {
    setState(() {
      _kurlar = kurlariGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Kurlar>(
      future: _kurlar,
      builder: (context, sonuc) {
        if (sonuc.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final kurlar = sonuc.data;
        if (sonuc.hasError || kurlar == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Kurlar alınamadı. İnternetini kontrol et.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _yenile,
                  child: const Text('Tekrar dene'),
                ),
              ],
            ),
          );
        }
        return _icerik(kurlar);
      },
    );
  }

  Widget _icerik(Kurlar k) {
    final birimFiyat = <String, double>{
      'Nakit TL': 1,
      'Dolar': k.usd,
      'Avro': k.eur,
      'Gram Altın': k.gramAltin,
      'Çeyrek Altın': k.ceyrek,
    };
    final degerler = {
      for (final v in _varliklar) v: _miktarlar[v]! * birimFiyat[v]!,
    };
    final toplam = degerler.values.fold(0.0, (t, d) => t + d);
    final hedef = widget.kumbaralar.fold(0.0, (t, e) => t + e.hedefTutar);
    final oran =
        hedef <= 0 ? 0.0 : (toplam / hedef).clamp(0.0, 1.0).toDouble();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Toplam Birikim',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              tooltip: 'Kurları yenile',
              onPressed: _yenile,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        _kart([
          Text(
            _tl(toplam),
            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800),
          ),
          const Text('Varlıklarının tahmini TL değeri'),
          const SizedBox(height: 14),
          _cubuk(oran),
          const SizedBox(height: 6),
          Text('Toplam hedef ${_tl(hedef)}  •  %${(oran * 100).round()}'),
        ]),
        _kart([
          _baslik('Varlıklarım'),
          const Text(
            'Miktarı değiştirmek için satıra dokun.',
            style: TextStyle(color: _gri),
          ),
          for (final v in _varliklar)
            _varlikSatiri(v, degerler[v]!, toplam),
        ]),
        _kart([
          _baslik('Hesaplamada kullanılan kurlar'),
          for (final v in _varliklar.skip(1))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: Text(v)),
                  Text('₺${birimFiyat[v]!.toStringAsFixed(2)}'),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Döviz: günlük referans kur (${k.dovizTarihi}), '
            'kaynak Frankfurter.\n'
            'Altın: spot fiyattan hesap (${k.altinZamani}), '
            'kaynak gold-api.com.\n'
            'Kuyumcu ve banka fiyatları farklı olabilir.',
            style: const TextStyle(fontSize: 12, color: _gri),
          ),
        ]),
        _kart([
          _baslik('Hedeflere yakınlık'),
          const Text(
            'Kumbaralara kayıtlı TL tutarlarına göre.',
            style: TextStyle(color: _gri),
          ),
          for (final item in widget.kumbaralar) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(item.baslik, overflow: TextOverflow.ellipsis),
                ),
                Text('%${item.yuzde}'),
              ],
            ),
            const SizedBox(height: 4),
            _cubuk(item.oran),
          ],
        ]),
      ],
    );
  }

  Widget _kart(List<Widget> icerik) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: icerik,
      ),
    );
  }

  Widget _baslik(String yazi) {
    return Text(
      yazi,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
    );
  }

  Widget _cubuk(double oran) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: oran,
        minHeight: 7,
        color: _pembe,
        backgroundColor: _acikGri,
      ),
    );
  }

  Widget _varlikSatiri(String ad, double deger, double toplam) {
    final pay = toplam <= 0 ? 0.0 : deger / toplam;

    return InkWell(
      onTap: () => _duzenle(ad),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text('$ad: ${_miktarlar[ad]}')),
                Text(
                  '${_tl(deger)}  (%${(pay * 100).round()})',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.edit_outlined, size: 16, color: _gri),
              ],
            ),
            const SizedBox(height: 6),
            _cubuk(pay),
          ],
        ),
      ),
    );
  }

  Future<void> _duzenle(String ad) async {
    var metin = '';
    final yeni = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        String? hata;
        return StatefulBuilder(
          builder: (dialogContext, dialogYenile) => AlertDialog(
            title: Text('$ad miktarı'),
            content: TextField(
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (deger) => metin = deger,
              decoration: InputDecoration(
                hintText: 'Yeni toplam miktar',
                errorText: hata,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Vazgeç'),
              ),
              FilledButton(
                onPressed: () {
                  final sayi = metin.trim().isEmpty ? null : _sayiOku(metin);
                  if (sayi == null) {
                    dialogYenile(() => hata = 'Geçerli bir sayı gir.');
                    return;
                  }
                  Navigator.pop(dialogContext, sayi);
                },
                child: const Text('Kaydet'),
              ),
            ],
          ),
        );
      },
    );
    if (yeni == null || !mounted) return;
    setState(() => _miktarlar[ad] = yeni);
  }
}
