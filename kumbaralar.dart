import 'package:flutter/material.dart';

class KumbaraItem {
  final String id;
  final String baslik;
  final double mevcutTutar;
  final double hedefTutar;
  final List<String> etiketler;
  final IconData ikon;

  const KumbaraItem({
    required this.id,
    required this.baslik,
    required this.mevcutTutar,
    required this.hedefTutar,
    required this.etiketler,
    required this.ikon,
  });

  double get oran =>
      hedefTutar <= 0 ? 0.0 : (mevcutTutar / hedefTutar).clamp(0.0, 1.0);
  int get yuzde => (oran * 100).round();
  bool get bosZarfMi => mevcutTutar == 0;

  List<String> get gorunenEtiketler =>
      bosZarfMi ? const ['Boş Zarf'] : etiketler;
}

const List<KumbaraItem> varsayilanKumbaralar = [
  KumbaraItem(
    id: 'egitim',
    baslik: 'Eğitim & Kurslar',
    mevcutTutar: 12000,
    hedefTutar: 15000,
    etiketler: ['TL', 'EUR', 'ALTIN'],
    ikon: Icons.school_outlined,
  ),
  KumbaraItem(
    id: 'acil_durum',
    baslik: 'Acil Durum Zarfı',
    mevcutTutar: 12500,
    hedefTutar: 20000,
    etiketler: ['TL', 'USD', 'ALTIN'],
    ikon: Icons.shield_outlined,
  ),
  KumbaraItem(
    id: 'yaz_tatili',
    baslik: 'Yaz Tatili & Gezi',
    mevcutTutar: 10350,
    hedefTutar: 25000,
    etiketler: ['TL', 'EUR', 'ALTIN'],
    ikon: Icons.flight_takeoff_outlined,
  ),
  KumbaraItem(
    id: 'bilgisayar',
    baslik: 'Yeni Bilgisayar & Ekipman',
    mevcutTutar: 10500,
    hedefTutar: 30000,
    etiketler: ['TL', 'USD'],
    ikon: Icons.inventory_2_outlined,
  ),
  KumbaraItem(
    id: 'ehliyet',
    baslik: 'Ehliyet & Sürüş Kursu',
    mevcutTutar: 4900,
    hedefTutar: 18000,
    etiketler: ['TL', 'ALTIN'],
    ikon: Icons.school_outlined,
  ),
  KumbaraItem(
    id: 'festival',
    baslik: 'Müzik Festivali Bileti',
    mevcutTutar: 1500,
    hedefTutar: 8000,
    etiketler: ['TL'],
    ikon: Icons.flight_takeoff_outlined,
  ),
  KumbaraItem(
    id: 'deprem_cantasi',
    baslik: 'Ev & Deprem Çantası Hazırlığı',
    mevcutTutar: 0,
    hedefTutar: 6000,
    etiketler: [],
    ikon: Icons.shield_outlined,
  ),
  KumbaraItem(
    id: 'ispanyolca',
    baslik: 'İspanyolca Sertifika Sınavı',
    mevcutTutar: 0,
    hedefTutar: 9000,
    etiketler: [],
    ikon: Icons.school_outlined,
  ),
  KumbaraItem(
    id: 'bisiklet',
    baslik: 'Şehir Bisikleti & Kask',
    mevcutTutar: 0,
    hedefTutar: 12000,
    etiketler: [],
    ikon: Icons.inventory_2_outlined,
  ),
  KumbaraItem(
    id: 'yil_donumu',
    baslik: 'Yıl Dönümü & Hediyeler',
    mevcutTutar: 0,
    hedefTutar: 5000,
    etiketler: [],
    ikon: Icons.inventory_2_outlined,
  ),
  KumbaraItem(
    id: 'akademik_kitap',
    baslik: 'Akademik Kitap & Kaynaklar',
    mevcutTutar: 0,
    hedefTutar: 4000,
    etiketler: [],
    ikon: Icons.school_outlined,
  ),
  KumbaraItem(
    id: 'kamp_malzemeleri',
    baslik: 'Sonbahar Kamp Malzemeleri',
    mevcutTutar: 0,
    hedefTutar: 11000,
    etiketler: [],
    ikon: Icons.flight_takeoff_outlined,
  ),
];
