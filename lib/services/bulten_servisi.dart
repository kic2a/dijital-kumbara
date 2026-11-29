import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

class CanliBultenHaber {
  const CanliBultenHaber({
    required this.id,
    required this.kategori,
    required this.tarih,
    required this.baslik,
    required this.ozet,
    required this.kategoriIkonu,
    required this.kaynak,
    this.link,
  });

  final String id;
  final String kategori;
  final String tarih;
  final String baslik;
  final String ozet;
  final IconData kategoriIkonu;
  final String kaynak;
  final String? link;
}

class BultenServisi {
  static List<CanliBultenHaber>? _onbellek;
  static DateTime? _sonCekim;
  static const Duration _onbellekSuresi = Duration(minutes: 5);

  static const List<({String ad, String url})> _kaynaklar = [
    (
      ad: 'Bloomberg HT',
      url:
          'https://api.rss2json.com/v1/api.json?rss_url=https://www.bloomberght.com/rss',
    ),
    (
      ad: 'TRT Haber Ekonomi',
      url:
          'https://api.rss2json.com/v1/api.json?rss_url=https://www.trthaber.com/ekonomi_articles.rss',
    ),
  ];

  static Future<List<CanliBultenHaber>> haberleriGetir({
    bool zorlaYenile = false,
  }) async {
    if (!zorlaYenile &&
        _onbellek != null &&
        _sonCekim != null &&
        DateTime.now().difference(_sonCekim!) < _onbellekSuresi) {
      return _onbellek!;
    }

    for (final kaynak in _kaynaklar) {
      final liste = await _rssCek(kaynak.ad, kaynak.url);
      if (liste.isNotEmpty) {
        _onbellek = liste;
        _sonCekim = DateTime.now();
        return liste;
      }
    }

    return _onbellek ?? const [];
  }

  static Future<List<CanliBultenHaber>> _rssCek(
    String kaynakAdi,
    String url,
  ) async {
    try {
      final yanit = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      if (yanit.statusCode != 200) return const [];

      final veri =
          jsonDecode(utf8.decode(yanit.bodyBytes)) as Map<String, dynamic>;
      if (veri['status'] != 'ok') return const [];

      final items = veri['items'] as List<dynamic>? ?? const [];
      final List<CanliBultenHaber> sonuc = [];

      for (int i = 0; i < items.length; i++) {
        final item = items[i] as Map<String, dynamic>;
        final baslik = _temizle(item['title']?.toString() ?? '');
        if (baslik.isEmpty) continue;

        final hamOzet = _temizle(item['description']?.toString() ?? '');
        final ozet = hamOzet.isEmpty
            ? 'Güncel finans ve piyasa gelişmesinin detaylarını inceleyin.'
            : (hamOzet.length > 220
                  ? '${hamOzet.substring(0, 217)}...'
                  : hamOzet);

        final kategoriBilgi = _kategoriBelirle('$baslik $ozet');
        final tarih = _tarihFormatla(item['pubDate']?.toString() ?? '');
        final link = item['link']?.toString();

        sonuc.add(
          CanliBultenHaber(
            id: '${kaynakAdi}_$i',
            kategori: kategoriBilgi.kategori,
            tarih: tarih,
            baslik: baslik,
            ozet: ozet,
            kategoriIkonu: kategoriBilgi.ikon,
            kaynak: kaynakAdi,
            link: link,
          ),
        );
      }

      return sonuc;
    } catch (_) {
      return const [];
    }
  }

  static ({String kategori, IconData ikon}) _kategoriBelirle(String metin) {
    final kucuk = metin.toLowerCase();

    const altinKelimeleri = [
      'altın',
      'ons',
      'gümüş',
      'emtia',
      'çeyrek',
      'gram',
      'maden',
      'petrol',
    ];
    for (final k in altinKelimeleri) {
      if (kucuk.contains(k)) {
        return (kategori: 'Altın & Değerli', ikon: Icons.toll_outlined);
      }
    }

    const piyasaKelimeleri = [
      'faiz',
      'tcmb',
      'merkez bankası',
      'enflasyon',
      'dolar',
      'euro',
      'avro',
      'borsa',
      'bist',
      'kur',
      'piyasa',
      'fed',
      'ecb',
      'kredi',
      'mevduat',
      'hisse',
      'tahvil',
      'yatırım',
      'banka',
    ];
    for (final k in piyasaKelimeleri) {
      if (kucuk.contains(k)) {
        return (kategori: 'Piyasa & Faiz', ikon: Icons.trending_up);
      }
    }

    return (kategori: 'Ekonomi & Finans', ikon: Icons.lightbulb_outline);
  }

  static String _temizle(String ham) {
    var s = ham.replaceAll(RegExp(r'<[^>]*>'), ' ');
    s = s
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return s;
  }

  static String _tarihFormatla(String hamTarih) {
    const aylar = [
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    // rss2json pubDate alanını UTC döndürür; Türkiye saatine (yerel saate) çeviriyoruz.
    final iso = hamTarih.trim().replaceFirst(' ', 'T');
    final dt = DateTime.tryParse(iso.endsWith('Z') ? iso : '${iso}Z')?.toLocal();
    if (dt == null) return 'Güncel';
    final saat = dt.hour.toString().padLeft(2, '0');
    final dakika = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${aylar[dt.month - 1]} • $saat:$dakika';
  }
}
