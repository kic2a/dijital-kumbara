import 'package:material_ui/material_ui.dart';

class KumbaraItem {
  const KumbaraItem({
    required this.baslik,
    required this.mevcutTutar,
    required this.hedefTutar,
    required this.etiketler,
    required this.ikon,
  });

  final String baslik;
  final double mevcutTutar;
  final double hedefTutar;
  final List<String> etiketler;
  final IconData ikon;

  double get oran => hedefTutar <= 0
      ? 0.0
      : (mevcutTutar / hedefTutar).clamp(0.0, 1.0).toDouble();

  int get yuzde => (oran * 100).round();

  List<String> get gorunenEtiketler =>
      mevcutTutar == 0 ? const ['Boş Zarf'] : etiketler;
}

const IconData _egitim = Icons.school_outlined;
const IconData _kalkan = Icons.gpp_maybe_outlined;
const IconData _ucak = Icons.flight_outlined;
const IconData _kutu = Icons.inventory_2_outlined;

const List<KumbaraItem> varsayilanKumbaralar = [
  KumbaraItem(
    baslik: 'Eğitim & Kurslar',
    mevcutTutar: 12000,
    hedefTutar: 15000,
    etiketler: ['TL', 'EUR', 'ALTIN'],
    ikon: _egitim,
  ),
  KumbaraItem(
    baslik: 'Acil Durum Zarfı',
    mevcutTutar: 12500,
    hedefTutar: 20000,
    etiketler: ['TL', 'USD', 'ALTIN'],
    ikon: _kalkan,
  ),
  KumbaraItem(
    baslik: 'Yaz Tatili & Gezi',
    mevcutTutar: 10350,
    hedefTutar: 25000,
    etiketler: ['TL', 'EUR', 'ALTIN'],
    ikon: _ucak,
  ),
  KumbaraItem(
    baslik: 'Yeni Bilgisayar & Ekipman',
    mevcutTutar: 10500,
    hedefTutar: 30000,
    etiketler: ['TL', 'USD'],
    ikon: _kutu,
  ),
  KumbaraItem(
    baslik: 'Ehliyet & Sürüş Kursu',
    mevcutTutar: 4900,
    hedefTutar: 18000,
    etiketler: ['ALTIN'],
    ikon: _egitim,
  ),
  KumbaraItem(
    baslik: 'Müzik Festivali Bileti',
    mevcutTutar: 1500,
    hedefTutar: 8000,
    etiketler: ['TL'],
    ikon: _ucak,
  ),
  KumbaraItem(
    baslik: 'Ev & Deprem Çantası Hazırlığı',
    mevcutTutar: 0,
    hedefTutar: 6000,
    etiketler: [],
    ikon: _kalkan,
  ),
  KumbaraItem(
    baslik: 'İspanyolca Sertifika Sınavı',
    mevcutTutar: 0,
    hedefTutar: 9000,
    etiketler: [],
    ikon: _egitim,
  ),
  KumbaraItem(
    baslik: 'Şehir Bisikleti & Kask',
    mevcutTutar: 0,
    hedefTutar: 12000,
    etiketler: [],
    ikon: _kutu,
  ),
  KumbaraItem(
    baslik: 'Yıl Dönümü & Hediyeler',
    mevcutTutar: 0,
    hedefTutar: 5000,
    etiketler: [],
    ikon: _kutu,
  ),
  KumbaraItem(
    baslik: 'Akademik Kitap & Kaynaklar',
    mevcutTutar: 0,
    hedefTutar: 4000,
    etiketler: [],
    ikon: _egitim,
  ),
  KumbaraItem(
    baslik: 'Sonbahar Kamp Malzemeleri',
    mevcutTutar: 0,
    hedefTutar: 11000,
    etiketler: [],
    ikon: _ucak,
  ),
];
