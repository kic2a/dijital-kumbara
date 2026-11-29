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
    required this.tamMetin,
    required this.kategoriIkonu,
    required this.kaynak,
    required this.yayinZamani,
    this.link,
  });

  final String id;
  final String kategori;
  final String tarih;
  final String baslik;
  final String ozet;
  final String tamMetin;
  final IconData kategoriIkonu;
  final String kaynak;
  final DateTime yayinZamani;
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
      ad: 'AA Ekonomi',
      url:
          'https://api.rss2json.com/v1/api.json?rss_url=https://www.aa.com.tr/tr/rss/default?cat=ekonomi',
    ),
    (
      ad: 'TRT Ekonomi',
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

    // Birincil olarak Bloomberg HT ve AA Ekonomi akışlarını paralel çekip filtreliyoruz.
    final sonuclar = await Future.wait([
      _rssCek(_kaynaklar[0].ad, _kaynaklar[0].url),
      _rssCek(_kaynaklar[1].ad, _kaynaklar[1].url),
    ]);

    final List<CanliBultenHaber> birlesik = [...sonuclar[0], ...sonuclar[1]];

    // Yeterli haber gelmezse TRT Ekonomi yedeğine başvur.
    if (birlesik.length < 4) {
      birlesik.addAll(await _rssCek(_kaynaklar[2].ad, _kaynaklar[2].url));
    }

    // Başlığa göre tekrarları temizle ve en yeniden eskiye sırala.
    final Set<String> gorulenBasliklar = {};
    final List<CanliBultenHaber> tekil = [];
    for (final h in birlesik) {
      final anahtar = h.baslik.toLowerCase().trim();
      if (gorulenBasliklar.add(anahtar)) {
        tekil.add(h);
      }
    }
    tekil.sort((a, b) => b.yayinZamani.compareTo(a.yayinZamani));

    if (tekil.isNotEmpty) {
      _onbellek = tekil;
      _sonCekim = DateTime.now();
      return tekil;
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

        final aciklama = _temizle(item['description']?.toString() ?? '');
        final icerik = _temizle(item['content']?.toString() ?? '');
        final tamMetinHam = icerik.length > aciklama.length ? icerik : aciklama;
        final tamMetin = tamMetinHam.isEmpty
            ? 'Bu finans ve ekonomi gelişmesinin özeti kaynak tarafından henüz paylaşılmadı.'
            : tamMetinHam;

        if (!_ekonomiFinansMi('$baslik $tamMetin')) {
          continue;
        }

        final ozet = tamMetin.length > 165
            ? '${tamMetin.substring(0, 162)}...'
            : tamMetin;

        final kategoriBilgi = _kategoriBelirle('$baslik $tamMetin');
        final dt = _tarihOku(item['pubDate']?.toString() ?? '');
        final tarih = _tarihFormatla(dt);
        final link = item['link']?.toString();

        sonuc.add(
          CanliBultenHaber(
            id: '${kaynakAdi}_${i}_${dt.millisecondsSinceEpoch}',
            kategori: kategoriBilgi.kategori,
            tarih: tarih,
            baslik: baslik,
            ozet: ozet,
            tamMetin: tamMetin,
            kategoriIkonu: kategoriBilgi.ikon,
            kaynak: kaynakAdi,
            yayinZamani: dt,
            link: link,
          ),
        );
      }

      return sonuc;
    } catch (_) {
      return const [];
    }
  }

  /// Yalnızca ekonomi, finans, piyasa, yatırım ve tasarruf haberlerini geçirir.
  static bool _ekonomiFinansMi(String metin) {
    final kucuk = metin.toLowerCase();

    const dislananlar = [
      'asker',
      'ordu',
      'silahlı',
      'çatışma',
      'terör',
      'futbol',
      'basketbol',
      'voleybol',
      'şampiyon',
      'transfer',
      'stadyum',
      'dizi',
      'sinema',
      'magazin',
      'cinayet',
      'kaza',
      'deprem oldu',
    ];
    for (final d in dislananlar) {
      if (kucuk.contains(d)) return false;
    }

    const ekonomiKelimeleri = [
      'ekonomi',
      'finans',
      'piyasa',
      'faiz',
      'enflasyon',
      'dezenflasyon',
      'tcmb',
      'merkez bankası',
      'dolar',
      'euro',
      'avro',
      'tl',
      'kur',
      'döviz',
      'altın',
      'ons',
      'gümüş',
      'emtia',
      'petrol',
      'borsa',
      'bist',
      'hisse',
      'yatırım',
      'yatırımcı',
      'banka',
      'kredi',
      'mevduat',
      'bütçe',
      'vergi',
      'ihracat',
      'ithalat',
      'ticaret',
      'gelir',
      'büyüme',
      'gsyh',
      'imf',
      'fed',
      'ecb',
      'tahvil',
      'fon',
      'tasarruf',
      'ödeme',
      'milyar',
      'milyon',
      'fiyat',
      'getiri',
      'borç',
      'hazine',
      'maliye',
      'şirket',
      'sanayi',
      'üretim',
      'enerji',
      'tümen',
      'kripto',
      'bitcoin',
    ];
    for (final k in ekonomiKelimeleri) {
      if (kucuk.contains(k)) return true;
    }
    return false;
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
      'dezenflasyon',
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

  static DateTime _tarihOku(String hamTarih) {
    // rss2json pubDate alanını UTC döndürür; yerel saate (Türkiye) çeviriyoruz.
    final iso = hamTarih.trim().replaceFirst(' ', 'T');
    return DateTime.tryParse(iso.endsWith('Z') ? iso : '${iso}Z')?.toLocal() ??
        DateTime.now();
  }

  static String _tarihFormatla(DateTime dt) {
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
    final saat = dt.hour.toString().padLeft(2, '0');
    final dakika = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${aylar[dt.month - 1]} • $saat:$dakika';
  }
}
