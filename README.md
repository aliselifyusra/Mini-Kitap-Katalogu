# Mini Kitap Kataloğu

## Proje Hakkında

Mini Kitap Kataloğu, Flutter ve Dart kullanılarak geliştirilmiş
eğitim amaçlı bir mobil katalog uygulamasıdır.

Uygulama sayesinde kullanıcılar kitapları listeleyebilir,
kitap detaylarını görüntüleyebilir, kitap arayabilir,
kategorilere göre filtreleme yapabilir ve kitapları
favorilerine veya sepetlerine ekleyebilir.

Bu proje Flutter'ın temel widget yapısını, sayfa geçişlerini,
JSON veri modellemeyi ve state yönetimini öğrenmek amacıyla
geliştirilmiştir.

## Kullanılan Teknolojiler

- Flutter 3.50.1 (Stable)
- Dart 3.14.0
- Visual Studio Code
- Android Studio
- Android Emulator
- Material Design

## Uygulama Özellikleri

- Kitap listeleme
- GridView ile kitap kartları
- Kitap detay sayfası
- Kitap arama
- Kategori filtreleme
- Favorilere kitap ekleme ve çıkarma
- Sepete kitap ekleme ve çıkarma
- Sepet adet ve toplam fiyat hesaplama
- Kitap ekleme, düzenleme ve silme
- JSON dosyasından kitap verilerini okuma
- Yerel görsel kullanımı
- Navigator ile sayfa geçişleri
- setState ile temel durum yönetimi

## Proje Klasör Yapısı

```text
lib/
  main.dart

assets/
  data/
    book.json
  images/
    book1.png
    book2.png
    book3.png
    book4.png
```

## Kurulum ve Çalıştırma

### Gereksinimler

- Flutter SDK
- Dart SDK
- Visual Studio Code veya Android Studio
- Android Emulator veya fiziksel Android cihaz

### Kurulum Adımları

1. Projeyi bilgisayarınıza indirin.
2. Projenin pubspec.yaml dosyasının bulunduğu klasörü açın.
3. Terminalde bağımlılıkları yükleyin:

```bash
flutter pub get
```

4. Android Emulator'ü başlatın veya fiziksel Android cihaz bağlayın.
5. Uygulamayı çalıştırın:

```bash
flutter run
```

## Veri Yapısı

Kitap bilgileri assets/data/book.json dosyasında tutulmaktadır.

Her kitap için:

- id
- title
- author
- category
- description
- imageAsset
- price

alanları bulunmaktadır.

JSON verileri Book modeli ile Dart nesnelerine dönüştürülmektedir.

## Sayfa Geçişleri

Uygulamada Navigator.push ve Navigator.pop kullanılarak
sayfalar arasında geçiş yapılmaktadır.

Kitap detay sayfasına seçilen kitabın bilgileri aktarılmaktadır.

## Sepet Simülasyonu

Uygulamada gerçek ödeme sistemi bulunmamaktadır.

Kullanıcılar kitapları sepete ekleyebilir,
adetlerini değiştirebilir ve toplam fiyatı görebilir.

Sepet işlemleri eğitim amaçlı simülasyondur.

## Veri Saklama

Uygulama kitapları JSON dosyasından yükler.

Kitap ekleme, favoriler ve sepet işlemleri
uygulama açıkken setState ile yönetilir.

Uygulama yeniden başlatıldığında başlangıç verileri
JSON dosyasından tekrar yüklenir.

## Ekran Görüntüleri

Uygulamanın ekran görüntüleri screenshots klasöründe
paylaşılacaktır.

- Ana sayfa
- Kitap detay sayfası
- Arama ve filtreleme
- Favoriler
- Sepet
- Kitap ekleme

## Proje Sonucu

Mini Kitap Kataloğu projesi ile Flutter widget yapısı,
Dart veri modelleri, JSON kullanımı, sayfa geçişleri,
GridView ve temel state yönetimi uygulanmıştır.

Proje eğitim amaçlı geliştirilmiştir.