import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PiyasaVerisi {
  const PiyasaVerisi({
    required this.gramAltin,
    required this.ceyrekAltin,
    required this.dolar,
    required this.avro,
    required this.guncellemeZamani,
    required this.kaynak,
    required this.canliMi,
    this.gramAlis,
    this.ceyrekAlis,
    this.dolarAlis,
    this.avroAlis,
    this.gramDegisim,
    this.ceyrekDegisim,
    this.dolarDegisim,
    this.avroDegisim,
    this.sonCekimZamani,
  });

  final double gramAltin;
  final double ceyrekAltin;
  final double dolar;
  final double avro;
  final double? gramAlis;
  final double? ceyrekAlis;
  final double? dolarAlis;
  final double? avroAlis;
  final String guncellemeZamani;
  final String kaynak;
  final bool canliMi;
  final String? gramDegisim;
  final String? ceyrekDegisim;
  final String? dolarDegisim;
  final String? avroDegisim;
  final DateTime? sonCekimZamani;

  double get dolarOrta => dolarAlis != null ? (dolarAlis! + dolar) / 2 : dolar;
  double get avroOrta => avroAlis != null ? (avroAlis! + avro) / 2 : avro;

  static const PiyasaVerisi varsayilan = PiyasaVerisi(
    gramAltin: 2450,
    ceyrekAltin: 4032,
    dolar: 32.50,
    avro: 35.00,
    guncellemeZamani: 'Çevrimdışı',
    kaynak: 'Örnek Kur',
    canliMi: false,
  );
}

class PiyasaServisi {
  static PiyasaVerisi? _onbellek;
  static DateTime? _sonCekim;
  static const Duration _onbellekSuresi = Duration(minutes: 2);

  static Future<PiyasaVerisi> kurlariGetir({bool zorlaYenile = false}) async {
    if (!zorlaYenile &&
        _onbellek != null &&
        _sonCekim != null &&
        DateTime.now().difference(_sonCekim!) < _onbellekSuresi) {
      debugPrint(
        '[PiyasaServisi] Bellek önbelleğinden dönüldü (son çekim: $_sonCekim)',
      );
      return _onbellek!;
    }

    debugPrint('[PiyasaServisi] Canlı veri isteniyor (zorlaYenile=$zorlaYenile)...');

    // 1. Birincil kaynak: Türkiye serbest piyasa verileri (CORS destekli)
    final truncgil = await _truncgilGetir();
    if (truncgil != null) {
      _onbellek = truncgil;
      _sonCekim = truncgil.sonCekimZamani ?? DateTime.now();
      return truncgil;
    }

    // 2. Yedek kaynak: Küresel spot altın (XAU) + jsDelivr döviz kurları
    final kuresel = await _kureselYedekGetir();
    if (kuresel != null) {
      _onbellek = kuresel;
      _sonCekim = kuresel.sonCekimZamani ?? DateTime.now();
      return kuresel;
    }

    debugPrint('[PiyasaServisi] Tüm canlı kaynaklar başarısız, yedek veriye dönülüyor.');
    return _onbellek ?? PiyasaVerisi.varsayilan;
  }

  static double? _trSayiOku(dynamic deger) {
    if (deger == null) return null;
    if (deger is num) return deger.toDouble();
    var metin = deger.toString().trim();
    metin = metin.replaceAll('\$', '').replaceAll('₺', '').trim();
    if (metin.contains(',')) {
      metin = metin.replaceAll('.', '').replaceAll(',', '.');
    }
    final sayi = double.tryParse(metin);
    if (sayi == null || !sayi.isFinite || sayi <= 0) return null;
    return sayi;
  }

  static String _saatFormatla(String? hamTarih) {
    if (hamTarih == null || hamTarih.trim().isEmpty) {
      final simdi = DateTime.now();
      final s = simdi.hour.toString().padLeft(2, '0');
      final d = simdi.minute.toString().padLeft(2, '0');
      return '$s:$d';
    }
    final parcalar = hamTarih.trim().split(' ');
    if (parcalar.length >= 2 && parcalar[1].length >= 5) {
      return parcalar[1].substring(0, 5);
    }
    return hamTarih.trim();
  }

  static Future<PiyasaVerisi?> _truncgilGetir() async {
    try {
      // Sunucu Cache-Control: max-age=315360000 döndürdüğü için Web/Chrome önbelleğini aşmak adına timestamp eklenir.
      final uri = Uri.parse(
        'https://finans.truncgil.com/today.json?_t=${DateTime.now().millisecondsSinceEpoch}',
      );
      final yanit = await http.get(uri).timeout(const Duration(seconds: 8));
      debugPrint('[PiyasaServisi] GET $uri -> HTTP ${yanit.statusCode}');

      if (yanit.statusCode != 200) return null;

      final veri =
          jsonDecode(utf8.decode(yanit.bodyBytes)) as Map<String, dynamic>;

      final usdMap = veri['USD'] as Map<String, dynamic>?;
      final eurMap = veri['EUR'] as Map<String, dynamic>?;
      final gramMap = veri['gram-altin'] as Map<String, dynamic>?;
      final ceyrekMap = veri['ceyrek-altin'] as Map<String, dynamic>?;

      final dolarAlis = _trSayiOku(usdMap?['Alış']);
      final dolar = _trSayiOku(usdMap?['Satış']) ?? dolarAlis;
      final avroAlis = _trSayiOku(eurMap?['Alış']);
      final avro = _trSayiOku(eurMap?['Satış']) ?? avroAlis;
      final gramAlis = _trSayiOku(gramMap?['Alış']);
      final gram = _trSayiOku(gramMap?['Satış']) ?? gramAlis;
      final ceyrekAlis = _trSayiOku(ceyrekMap?['Alış']);
      final ceyrek = _trSayiOku(ceyrekMap?['Satış']) ?? ceyrekAlis;

      if (dolar == null || avro == null || gram == null || ceyrek == null) {
        return null;
      }

      final simdi = DateTime.now();
      final sonuc = PiyasaVerisi(
        gramAltin: gram,
        ceyrekAltin: ceyrek,
        dolar: dolar,
        avro: avro,
        gramAlis: gramAlis,
        ceyrekAlis: ceyrekAlis,
        dolarAlis: dolarAlis,
        avroAlis: avroAlis,
        guncellemeZamani: _saatFormatla(veri['Update_Date']?.toString()),
        kaynak: 'Canlı Piyasa',
        canliMi: true,
        gramDegisim: gramMap?['Değişim']?.toString(),
        ceyrekDegisim: ceyrekMap?['Değişim']?.toString(),
        dolarDegisim: usdMap?['Değişim']?.toString(),
        avroDegisim: eurMap?['Değişim']?.toString(),
        sonCekimZamani: simdi,
      );

      debugPrint(
        '[PiyasaServisi] Update_Date=${veri['Update_Date']} | '
        'USD(Alış=$dolarAlis, Satış=$dolar, Orta=${sonuc.dolarOrta.toStringAsFixed(4)}) | '
        'EUR(Alış=$avroAlis, Satış=$avro, Orta=${sonuc.avroOrta.toStringAsFixed(4)}) | '
        'Gram(Satış=$gram) | Çeyrek(Satış=$ceyrek)',
      );
      return sonuc;
    } catch (e) {
      debugPrint('[PiyasaServisi] Truncgil hatası: $e');
      return null;
    }
  }

  static Future<PiyasaVerisi?> _kureselYedekGetir() async {
    try {
      final sonuclar = await Future.wait([
        http
            .get(Uri.parse('https://api.gold-api.com/price/XAU'))
            .timeout(const Duration(seconds: 8)),
        http
            .get(
              Uri.parse(
                'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/usd.json',
              ),
            )
            .timeout(const Duration(seconds: 8)),
      ]);

      if (sonuclar[0].statusCode != 200 || sonuclar[1].statusCode != 200) {
        return null;
      }

      final altinJson =
          jsonDecode(utf8.decode(sonuclar[0].bodyBytes))
              as Map<String, dynamic>;
      final kurJson =
          jsonDecode(utf8.decode(sonuclar[1].bodyBytes))
              as Map<String, dynamic>;

      final usdRates = kurJson['usd'] as Map<String, dynamic>?;
      final onsUsd = (altinJson['price'] as num?)?.toDouble();
      final usdTry = (usdRates?['try'] as num?)?.toDouble();
      final usdEur = (usdRates?['eur'] as num?)?.toDouble();

      if (onsUsd == null ||
          usdTry == null ||
          usdEur == null ||
          usdEur <= 0) {
        return null;
      }

      final avroTry = usdTry / usdEur;
      final gramAltinTry = (onsUsd / 31.1034768) * usdTry;
      final ceyrekAltinTry = gramAltinTry * 1.63;

      return PiyasaVerisi(
        gramAltin: gramAltinTry,
        ceyrekAltin: ceyrekAltinTry,
        dolar: usdTry,
        avro: avroTry,
        guncellemeZamani: _saatFormatla(null),
        kaynak: 'Küresel Piyasa',
        canliMi: true,
        sonCekimZamani: DateTime.now(),
      );
    } catch (e) {
      debugPrint('[PiyasaServisi] Küresel yedek hatası: $e');
      return null;
    }
  }
}
