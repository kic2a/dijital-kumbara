import 'package:flutter/material.dart';

class KurKiyasEkrani extends StatefulWidget {
  const KurKiyasEkrani({super.key});

  @override
  State<KurKiyasEkrani> createState() => _KurKiyasEkraniState();
}

class _KurKiyasEkraniState extends State<KurKiyasEkrani> {
  final TextEditingController _tutarController =
      TextEditingController(text: '2500');

  bool piyasaKurlariModu = false;
  double tutar = 2500;

  static const double gramAltinFiyat = 2450; // 1 gr = ₺2.450
  static const double usdFiyat = 32.50; // 1 $ = ₺32.50
  static const double ceyrekAltinFiyat = 4032; // 1 çeyrek ≈ ₺4.032
  static const double eurFiyat = 35.00; // 1 € = ₺35.00

  final List<double> hizliTutarlar = const [500, 1000, 2500, 5000, 10000];

  @override
  void initState() {
    super.initState();
    _tutarController.addListener(_tutarDegisti);
  }

  void _tutarDegisti() {
    final temiz = _tutarController.text.replaceAll(',', '.').trim();
    final parsed = double.tryParse(temiz);
    setState(() {
      tutar = parsed ?? 0;
    });
  }

  void _hizliSec(double deger) {
    final metin = deger.round().toString();
    _tutarController.text = metin;
    _tutarController.selection = TextSelection.fromPosition(
      TextPosition(offset: metin.length),
    );
  }

  String _formatTl(double deger) {
    final tam = deger.round();
    final str = tam.toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buf.write('.');
      }
      buf.write(str[i]);
    }
    return '₺${buf.toString()}';
  }

  String _formatBaslikTutar(double deger) {
    final ham = deger.toStringAsFixed(2);
    final parcalar = ham.split('.');
    final tamStr = parcalar[0];
    final buf = StringBuffer();
    for (int i = 0; i < tamStr.length; i++) {
      if (i > 0 && (tamStr.length - i) % 3 == 0) {
        buf.write(',');
      }
      buf.write(tamStr[i]);
    }
    return '\$${buf.toString()}.${parcalar[1]}';
  }

  @override
  void dispose() {
    _tutarController.removeListener(_tutarDegisti);
    _tutarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color accentPink = Color(0xFFD81B60);
    const Color softPinkBg = Color(0xFFFCE4EC);

    final gramAltinMiktar = tutar / gramAltinFiyat;
    final usdMiktar = tutar / usdFiyat;
    final ceyrekMiktar = tutar / ceyrekAltinFiyat;
    final eurMiktar = tutar / eurFiyat;

    const double onGramHedefTl = gramAltinFiyat * 10;
    final double hedefOrani = (tutar / onGramHedefTl).clamp(0.0, 1.0);
    final int hedefYuzde = (hedefOrani * 100).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Column(
              children: [
                Text(
                  'Kur & Kıyas',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F1F24),
                  ),
                ),
                Text(
                  'Fiziksel Birikim Ölçümleri',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF757580),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Tutar Giriş Kutusu
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color:
