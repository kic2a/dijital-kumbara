# dijital-kumbara
import 'package:flutter/material.dart';

void main() => runApp(const KumbaraApp());

const birimler = ['TL', 'USD', 'EUR', 'gr altın'];

class Kumbara {
  Kumbara(this.ad, this.hedef, this.birim);

  final String ad;
  final double hedef;
  final String birim;
  double biriken = 0;

  double get oran => (biriken / hedef).clamp(0.0, 1.0).toDouble();
  String get ozet =>
      '${biriken.toStringAsFixed(2)} / ${hedef.toStringAsFixed(2)} $birim';
}

// "12,5" ve "12.5" kabul edilir. Geçersiz veya sıfır/negatif ise null döner.
double? sayiOku(String metin) {
  final sayi = double.tryParse(metin.trim().replaceAll(',', '.'));
  return (sayi != null && sayi.isFinite && sayi > 0) ? sayi : null;
}

class KumbaraApp extends StatelessWidget {
  const KumbaraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dijital Kumbara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const ListeEkrani(),
    );
  }
}

// 1. ekran: kumbara listesi
class ListeEkrani extends StatefulWidget {
  const ListeEkrani({super.key});

  @override
  State<ListeEkrani> createState() => _ListeEkraniState();
}

class _ListeEkraniState extends State<ListeEkrani> {
  // Şimdilik veriler hafızada: uygulama kapanınca silinir.
  final List<Kumbara> kumbaralar = [];

  Future<void> yeniKumbara() async {
    final sonuc = await Navigator.push<Kumbara>(
      context,
      MaterialPageRoute(builder: (_) => const YeniEkrani()),
    );
    if (sonuc != null) setState(() => kumbaralar.add(sonuc));
  }

  Future<void> detayAc(Kumbara k) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetayEkrani(kumbara: k)),
    );
    setState(() {}); // dönünce listeyi yenile
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kumbaralarım')),
      body: kumbaralar.isEmpty
          ? const Center(child: Text('Henüz kumbaran yok. + ile ekle.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: kumbaralar.length,
              itemBuilder: (context, i) {
                final k = kumbaralar[i];
                return Card(
                  child: ListTile(
                    title: Text(k.ad),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: k.oran),
                        const SizedBox(height: 4),
                        Text(k.ozet),
                      ],
                    ),
                    onTap: () => detayAc(k),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: yeniKumbara,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// 2. ekran: yeni kumbara
class YeniEkrani extends StatefulWidget {
  const YeniEkrani({super.key});

  @override
  State<YeniEkrani> createState() => _YeniEkraniState();
}

class _YeniEkraniState extends State<YeniEkrani> {
  final adKutusu = TextEditingController();
  final hedefKutusu = TextEditingController();
  String birim = birimler.first;
  String? hata;

  @override
  void dispose() {
    adKutusu.dispose();
    hedefKutusu.dispose();
    super.dispose();
  }

  void kaydet() {
    final ad = adKutusu.text.trim();
    final hedef = sayiOku(hedefKutusu.text);
    if (ad.isEmpty || hedef == null) {
      setState(() => hata = 'Bir ad ve sıfırdan büyük bir hedef gir.');
      return;
    }
    Navigator.pop(context, Kumbara(ad, hedef, birim));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Kumbara')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: adKutusu,
            decoration: const InputDecoration(labelText: 'Ad (ör. Tatil)'),
          ),
          TextField(
            controller: hedefKutusu,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Hedef', errorText: hata),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final b in birimler)
                ChoiceChip(
                  label: Text(b),
                  selected: birim == b,
                  onSelected: (_) => setState(() => birim = b),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: kaydet, child: const Text('Kaydet')),
        ],
      ),
    );
  }
}

// 3. ekran: detay ve birikim ekleme
class DetayEkrani extends StatefulWidget {
  const DetayEkrani({super.key, required this.kumbara});

  final Kumbara kumbara;

  @override
  State<DetayEkrani> createState() => _DetayEkraniState();
}

class _DetayEkraniState extends State<DetayEkrani> {
  final tutarKutusu = TextEditingController();
  String? hata;

  @override
  void dispose() {
    tutarKutusu.dispose();
    super.dispose();
  }

  void ekle() {
    final tutar = sayiOku(tutarKutusu.text);
    setState(() {
      if (tutar == null) {
        hata = 'Sıfırdan büyük bir sayı gir.';
        return;
      }
      widget.kumbara.biriken += tutar;
      hata = null;
      tutarKutusu.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.kumbara;
    return Scaffold(
      appBar: AppBar(title: Text(k.ad)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(value: k.oran, minHeight: 12),
          const SizedBox(height: 8),
          Text(k.ozet, style: Theme.of(context).textTheme.titleLarge),
          if (k.biriken >= k.hedef) const Text('Hedefe ulaştın! 🎉'),
          const SizedBox(height: 24),
          TextField(
            controller: tutarKutusu,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Eklenecek birikim (${k.birim})',
              errorText: hata,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: ekle, child: const Text('Ekle')),
        ],
      ),
    );
  }
}
