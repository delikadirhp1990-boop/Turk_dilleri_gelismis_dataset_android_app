import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hakkında'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Icon(Icons.language, size: 80, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Türk Dilleri Sistemi',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Sürüm 1.0.0'),
                ],
              ),
            ),
            const SizedBox(height: 32),

            _buildSection(
              context,
              title: 'Proje Hakkında',
              content: 'Bu uygulama; Türkçe, Kazakça, Özbekçe, Türkmence gibi çağdaş Türk dillerine ait '
                  'dil bilgisi, etimoloji, sözdizimi ve söz varlığı verilerini yapay zekâ destekli olarak '
                  'yönetmek için geliştirilmiştir. Android ve masaüstü platformlarda eşzamanlı çalışır; '
                  'Firebase bulut senkronizasyonu ile tüm verileriniz güvendedir.',
            ),

            _buildSection(
              context,
              title: 'Detaylı Kullanım Kılavuzu',
              content:
              '1. Giriş Yapma\n'
                  '   • E‑posta ve şifre ile giriş yapın veya yeni hesap oluşturun.\n'
                  '   • Alternatif olarak Google hesabınızla tek dokunuşla giriş yapın; ilk kullanımda otomatik kayıt oluşur.\n\n'
                  '2. Ana Sayfa\n'
                  '   • Üstteki arama çubuğu ile anlık arama yapın.\n'
                  '   • Sağ üst simgelerle filtreleme, kamera, ayarlar, loglar ve çıkış işlemlerine ulaşın.\n\n'
                  '3. Yeni Kayıt Ekleme\n'
                  '   • + butonuna basın.\n'
                  '   • Başlık (zorunlu), dil, kategori, tanım ve etiketleri doldurun.\n'
                  '   • Kaydet butonu ile kaydı oluşturun.\n\n'
                  '4. Kayıt Detayı ve Düzenleme\n'
                  '   • Listeden bir kayda dokunarak detaylarını görün.\n'
                  '   • Kalem simgesiyle düzenleyin, çöp kutusu simgesiyle silin.\n'
                  '   • JSON verisini inceleyip kopyalayabilirsiniz.\n\n'
                  '5. Arama ve Filtreleme\n'
                  '   • Arama çubuğuna metin girerek anında filtreleyin.\n'
                  '   • Filtre butonuyla dil ve kategori seçerek sonuçları daraltın.\n\n'
                  '6. Kamera & OCR (Fotoğraftan Metin Tanıma)\n'
                  '   • Kamera butonuna basın, izin verin.\n'
                  '   • Fotoğraf çekin; görüntü otomatik işlenir, metin çıkarılır ve .txt dosyasına kaydedilir.\n'
                  '   • Dosyanın kaydedildiği yol mesajla bildirilir.\n\n'
                  '7. OCR Kayıt Dizini Değiştirme\n'
                  '   • Ayarlar > OCR Kayıt Dizini bölümünden istediğiniz klasörü seçin.\n'
                  '   • Sonraki tüm OCR çıktıları bu klasöre kaydedilir.\n\n'
                  '8. Tema Seçimi\n'
                  '   • Ayarlar > Tema bölümünden Açık, Koyu veya Sistem temasını seçin.\n'
                  '   • Tercihiniz otomatik kaydedilir.\n\n'
                  '9. Firebase Senkronizasyonu\n'
                  '   • Gönder: Telefondaki kayıtları buluta yükler.\n'
                  '   • Çek: Buluttaki kayıtları telefona indirir.\n'
                  '   • Firebase\'den Sil: Seçili kaydı buluttan ve isteğe bağlı olarak telefondan siler.\n\n'
                  '10. Logları İnceleme\n'
                  '    • Loglar butonundan uygulama olaylarını görün.\n'
                  '    • Hataları geliştiriciye iletmek için kullanabilirsiniz.',
            ),

            _buildSection(
              context,
              title: 'Özellikler',
              content:
              '• Yapay Zekâ Destekli Dil Bilgisi Analizi\n'
                  '• Firebase Bulut Senkronizasyonu\n'
                  '• Çoklu Dil Desteği (TR, KZ, UZ, TM, AZ, KY)\n'
                  '• Fotoğraftan Metin Tanıma (OCR)\n'
                  '• Kapsamlı Kayıt Yönetimi (CRUD)\n'
                  '• Koyu / Açık Tema Seçimi\n'
                  '• Uygulama İçi Log Takibi',
            ),

            _buildSection(
              context,
              title: 'Geliştirici',
              content: 'Bu proje açık kaynaklıdır. Katkıda bulunmak veya önerilerinizi iletmek için '
                  'GitHub sayfamızı ziyaret edebilirsiniz.',
            ),

            const SizedBox(height: 24),
            Center(
              child: Text(
                '© 2026 Türk Dilleri Sistemi. Tüm hakları saklıdır.',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required String content}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(content),
          ],
        ),
      ),
    );
  }
}