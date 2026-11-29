class KullaniciModeli {
  const KullaniciModeli({
    required this.id,
    required this.adSoyad,
    required this.eposta,
    required this.olusturulmaTarihi,
  });

  final String id;
  final String adSoyad;
  final String eposta;
  final DateTime olusturulmaTarihi;
}

class AuthSonucu {
  const AuthSonucu.basarili(this.kullanici) : hataMesaji = null;
  const AuthSonucu.hata(this.hataMesaji) : kullanici = null;

  final KullaniciModeli? kullanici;
  final String? hataMesaji;

  bool get basariliMi => kullanici != null && hataMesaji == null;
}

/// İleride Supabase entegrasyonu için hazır soyut kimlik doğrulama arayüzü.
/// Supabase eklendiğinde sadece `SupabaseAuthServisi implements AuthServisi`
/// yazılıp `authServisi` örneğini değiştirmek yeterli olacaktır.
abstract class AuthServisi {
  KullaniciModeli? get aktifKullanici;

  Future<AuthSonucu> girisYap({
    required String eposta,
    required String sifre,
  });

  Future<AuthSonucu> kayitOl({
    required String adSoyad,
    required String eposta,
    required String sifre,
  });

  Future<void> cikisYap();
}

class _DemoKayit {
  const _DemoKayit({required this.kullanici, required this.sifre});

  final KullaniciModeli kullanici;
  final String sifre;
}

/// Şimdilik bellek içi çalışan demo kimlik doğrulama servisi.
/// Uygulama kapanınca kayıtlar sıfırlanır.
class DemoAuthServisi implements AuthServisi {
  final Map<String, _DemoKayit> _kayitlar = {
    'demo@zarfbirikim.com': _DemoKayit(
      kullanici: KullaniciModeli(
        id: 'demo-1',
        adSoyad: 'Demo Kullanıcı',
        eposta: 'demo@zarfbirikim.com',
        olusturulmaTarihi: DateTime(2026, 1, 1),
      ),
      sifre: '123456',
    ),
  };

  KullaniciModeli? _aktifKullanici;

  @override
  KullaniciModeli? get aktifKullanici => _aktifKullanici;

  @override
  Future<AuthSonucu> girisYap({
    required String eposta,
    required String sifre,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final temizEposta = eposta.trim().toLowerCase();
    final kayit = _kayitlar[temizEposta];

    if (kayit == null || kayit.sifre != sifre) {
      return const AuthSonucu.hata('E-posta veya şifre hatalı.');
    }

    _aktifKullanici = kayit.kullanici;
    return AuthSonucu.basarili(kayit.kullanici);
  }

  @override
  Future<AuthSonucu> kayitOl({
    required String adSoyad,
    required String eposta,
    required String sifre,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final temizAd = adSoyad.trim();
    final temizEposta = eposta.trim().toLowerCase();

    if (temizAd.length < 2) {
      return const AuthSonucu.hata('Lütfen geçerli bir ad soyad girin.');
    }
    if (!temizEposta.contains('@') || !temizEposta.contains('.')) {
      return const AuthSonucu.hata('Lütfen geçerli bir e-posta adresi girin.');
    }
    if (sifre.length < 6) {
      return const AuthSonucu.hata('Şifre en az 6 karakter olmalıdır.');
    }
    if (_kayitlar.containsKey(temizEposta)) {
      return const AuthSonucu.hata(
        'Bu e-posta adresiyle zaten bir hesap var.',
      );
    }

    final yeniKullanici = KullaniciModeli(
      id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
      adSoyad: temizAd,
      eposta: temizEposta,
      olusturulmaTarihi: DateTime.now(),
    );

    _kayitlar[temizEposta] = _DemoKayit(
      kullanici: yeniKullanici,
      sifre: sifre,
    );
    _aktifKullanici = yeniKullanici;
    return AuthSonucu.basarili(yeniKullanici);
  }

  @override
  Future<void> cikisYap() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _aktifKullanici = null;
  }
}

/// Uygulama genelinde kullanılan servis örneği.
/// Supabase bağlandığında burası `SupabaseAuthServisi()` olarak değiştirilecek.
final AuthServisi authServisi = DemoAuthServisi();
