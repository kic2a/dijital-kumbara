import 'dart:convert';

import 'package:http/http.dart' as http;

// 1 ons = 31,1034768 gram
const double _onsGram = 31.1034768;

// Çeyrek altın yaklaşık 1,754 gram ve 22 ayar (0,916).
const double _ceyrekHasGram = 1.754 * 0.916;

/// Tüm değerler TL cinsindendir.
class Kurlar {
  const Kurlar({
    required this.usd,
    required this.eur,
    required this.gramAltin,
    required this.dovizTarihi,
    required this.altinZamani,
  });

  final double usd;
  final double eur;
  final double gramAltin; // uluslararası spot fiyattan hesaplanır
  final String dovizTarihi;
  final String altinZamani;

  // Yalnızca içindeki altının değeri; işçilik ve piyasa farkı yok.
  double get ceyrek => gramAltin * _ceyrekHasGram;
}

Future<Map<String, dynamic>> _getir(String adres) async {
  final cevap =
      await http.get(Uri.parse(adres)).timeout(const Duration(seconds: 10));
  if (cevap.statusCode != 200) {
    throw Exception('Sunucu hatası: ${cevap.statusCode}');
  }
  return jsonDecode(cevap.body) as Map<String, dynamic>;
}

Future<Kurlar> kurlariGetir() async {
  // Döviz: Frankfurter (günlük referans kur)
  final doviz = await _getir(
    'https://api.frankfurter.dev/v1/latest?base=USD&symbols=TRY,EUR',
  );
  // Altın: gold-api.com (ons başına dolar)
  final altin = await _getir('https://api.gold-api.com/price/XAU');

  final oranlar = doviz['rates'] as Map<String, dynamic>;
  final usdTry = (oranlar['TRY'] as num).toDouble();
  final usdEur = (oranlar['EUR'] as num).toDouble();
  final onsUsd = (altin['price'] as num).toDouble();

  if (usdTry <= 0 || usdEur <= 0 || onsUsd <= 0) {
    throw Exception('Geçersiz kur verisi');
  }

  return Kurlar(
    usd: usdTry,
    eur: usdTry / usdEur,
    gramAltin: onsUsd / _onsGram * usdTry,
    dovizTarihi: '${doviz['date']}',
    altinZamani: '${altin['updatedAt'] ?? 'bilinmiyor'}',
  );
}
