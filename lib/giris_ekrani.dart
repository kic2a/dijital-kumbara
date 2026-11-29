import 'package:material_ui/material_ui.dart';

import 'services/auth_servisi.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({
    super.key,
    required this.servis,
    required this.onBasariliGiris,
  });

  final AuthServisi servis;
  final ValueChanged<KullaniciModeli> onBasariliGiris;

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  static const Color _pembe = Color(0xFFD81B60);
  static const Color _acikPembe = Color(0xFFFCE4EC);
  static const Color _koyu = Color(0xFF1F1F24);
  static const Color _gri = Color(0xFF6B7280);
  static const Color _cerceve = Color(0xFFE5E7EB);

  final _adController = TextEditingController();
  final _epostaController = TextEditingController();
  final _sifreController = TextEditingController();
  final _sifreTekrarController = TextEditingController();

  bool _kayitModu = false;
  bool _sifreGizli = true;
  bool _yukleniyor = false;
  String? _hataMesaji;

  @override
  void dispose() {
    _adController.dispose();
    _epostaController.dispose();
    _sifreController.dispose();
    _sifreTekrarController.dispose();
    super.dispose();
  }

  void _modDegistir(bool kayitMi) {
    if (_kayitModu == kayitMi) return;
    setState(() {
      _kayitModu = kayitMi;
      _hataMesaji = null;
    });
  }

  void _demoDoldur() {
    setState(() {
      _kayitModu = false;
      _hataMesaji = null;
      _epostaController.text = 'demo@zarfbirikim.com';
      _sifreController.text = '123456';
    });
  }

  Future<void> _gonder() async {
    final eposta = _epostaController.text.trim();
    final sifre = _sifreController.text;

    if (eposta.isEmpty || sifre.isEmpty) {
      setState(() => _hataMesaji = 'Lütfen e-posta ve şifre alanlarını doldurun.');
      return;
    }

    if (_kayitModu) {
      if (_adController.text.trim().length < 2) {
        setState(() => _hataMesaji = 'Lütfen adınızı ve soyadınızı girin.');
        return;
      }
      if (sifre.length < 6) {
        setState(() => _hataMesaji = 'Şifre en az 6 karakter olmalıdır.');
        return;
      }
      if (sifre != _sifreTekrarController.text) {
        setState(() => _hataMesaji = 'Şifreler birbiriyle eşleşmiyor.');
        return;
      }
    }

    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    final AuthSonucu sonuc = _kayitModu
        ? await widget.servis.kayitOl(
            adSoyad: _adController.text,
            eposta: eposta,
            sifre: sifre,
          )
        : await widget.servis.girisYap(eposta: eposta, sifre: sifre);

    if (!mounted) return;

    setState(() => _yukleniyor = false);

    if (sonuc.basariliMi && sonuc.kullanici != null) {
      widget.onBasariliGiris(sonuc.kullanici!);
    } else {
      setState(() {
        _hataMesaji = sonuc.hataMesaji ?? 'İşlem tamamlanamadı.';
      });
    }
  }

  InputDecoration _alanStili({
    required String etiket,
    required IconData ikon,
    Widget? sonIkon,
  }) {
    OutlineInputBorder kenar(Color renk) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: renk),
    );

    return InputDecoration(
      hintText: etiket,
      hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
      prefixIcon: Icon(ikon, size: 20, color: _gri),
      suffixIcon: sonIkon,
      filled: true,
      fillColor: const Color(0xFFFAFAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: kenar(_cerceve),
      focusedBorder: kenar(_pembe),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    color: _acikPembe,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.savings_outlined,
                    color: _pembe,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Zarf Birikim',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: _koyu,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _kayitModu
                    ? 'Birikim zarflarını oluşturmak için hesabını aç'
                    : 'Fiziksel birikimlerini takip etmek için giriş yap',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: _gri, height: 1.4),
              ),
              const SizedBox(height: 22),

              // Giriş Yap / Kayıt Ol seçici
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBEAEF),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    _ModButonu(
                      yazi: 'Giriş Yap',
                      aktif: !_kayitModu,
                      onTap: () => _modDegistir(false),
                    ),
                    _ModButonu(
                      yazi: 'Kayıt Ol',
                      aktif: _kayitModu,
                      onTap: () => _modDegistir(true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Form kartı
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_kayitModu) ...[
                      TextField(
                        controller: _adController,
                        textInputAction: TextInputAction.next,
                        decoration: _alanStili(
                          etiket: 'Ad Soyad',
                          ikon: Icons.person_outline,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _epostaController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: _alanStili(
                        etiket: 'E-posta adresi',
                        ikon: Icons.mail_outline,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _sifreController,
                      obscureText: _sifreGizli,
                      textInputAction: _kayitModu
                          ? TextInputAction.next
                          : TextInputAction.done,
                      onSubmitted: (_) {
                        if (!_kayitModu && !_yukleniyor) _gonder();
                      },
                      decoration: _alanStili(
                        etiket: 'Şifre',
                        ikon: Icons.lock_outline,
                        sonIkon: IconButton(
                          onPressed: () =>
                              setState(() => _sifreGizli = !_sifreGizli),
                          icon: Icon(
                            _sifreGizli
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                            color: _gri,
                          ),
                        ),
                      ),
                    ),
                    if (_kayitModu) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _sifreTekrarController,
                        obscureText: _sifreGizli,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          if (!_yukleniyor) _gonder();
                        },
                        decoration: _alanStili(
                          etiket: 'Şifre tekrar',
                          ikon: Icons.lock_reset_outlined,
                        ),
                      ),
                    ],
                    if (_hataMesaji != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _acikPembe,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 18,
                              color: _pembe,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _hataMesaji!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _pembe,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: _yukleniyor ? null : _gonder,
                        style: FilledButton.styleFrom(
                          backgroundColor: _pembe,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _yukleniyor
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _kayitModu ? 'Hesap Oluştur' : 'Giriş Yap',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Demo giriş kolaylığı
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Demo Hesap (Supabase Hazır)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _koyu,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'demo@zarfbirikim.com • 123456',
                            style: TextStyle(fontSize: 11, color: _gri),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _yukleniyor ? null : _demoDoldur,
                      child: const Text(
                        'Doldur',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _pembe,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModButonu extends StatelessWidget {
  const _ModButonu({
    required this.yazi,
    required this.aktif,
    required this.onTap,
  });

  final String yazi;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            yazi,
            style: TextStyle(
              fontSize: 14,
              fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
              color: aktif ? const Color(0xFF1F1F24) : const Color(0xFF6B7280),
            ),
          ),
        ),
      ),
    );
  }
}
