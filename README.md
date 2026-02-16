# NovaStore Mini Katalog (Flutter)

NovaStore icin gelistirilmis Flutter tabanli mini katalog uygulamasi. Uygulama; kimlik dogrulama, urun katalog yonetimi, arama/filtreleme/siralama, dil ve tema secimi gibi ekranlari tek bir akis icinde sunar.

## Ozellikler
- Login / Signup akisi (admin + viewer rolleri)
- Home ekrani: hero panel, arama, kategori filtresi, siralama
- Urun kartlari: detay, sepete ekle, admin icin duzenle/sil
- Urun ekleme/duzenleme dialogu + dinamik kategori ekleme
- Urun detay ekrani (Navigator push/pop + route arguments)
- Basit sepet state simulasyonu
- Ayarlar ekrani:
  - Tema: Sistem / Aydinlik / Karanlik
  - Dil: Turkce / Ingilizce
  - Profil bilgisi guncelleme
- Yerel JSON veri kaynagi: `assets/products.json`

## Klasor Yapisi

```text
lib/
  app/
    app_controller.dart
    app_scope.dart
  localization/
    app_strings.dart
  models/
    app_preferences.dart
    app_user.dart
    product.dart
  screens/
    auth_gate_screen.dart
    login_screen.dart
    signup_screen.dart
    home_screen.dart
    detail_screen.dart
    settings_screen.dart
  services/
    product_repository.dart
  theme/
    app_theme.dart
  widgets/
    product_card.dart
  main.dart
assets/
  products.json
```

## Gereksinimler
- Flutter SDK: `>=3.3.0 <4.0.0`
- Dart SDK: Flutter ile gelen surum

## Kurulum ve Calistirma

```bash
flutter pub get
flutter run
```

## Emulator / Fiziksel Cihaz

### Android Emulator
1. Android Studio > Device Manager uzerinden emulator baslatin.
2. `flutter devices` ile cihaz gorunurlugunu kontrol edin.
3. `flutter run` komutunu calistirin.

### Fiziksel Android Cihaz
1. USB debugging acin.
2. Cihazi USB ile baglayin.
3. `flutter devices` ile cihazin gorundugunu dogrulayin.
4. `flutter run` calistirin.

## Rapor Icin Ekran Goruntuleri

```text
report_screenshots/
  login_screen.png
  home_screen.png
  product_detail_screen.png
  settings_screen.png
  add_product_dialog.png
```

## Quality Checks

```bash
dart format .
flutter analyze
```

## Sorun Giderme

### Flutter ortami hazir degilse
```bash
flutter doctor
```

### Emulator algilanmiyorsa
- Emulatorun acik oldugundan emin olun.
- `flutter devices` ciktisini kontrol edin.
- Gerekirse emulatoru yeniden baslatin.

### Asset yukleme hatasi aliniyorsa
- `pubspec.yaml` icindeki `assets/products.json` tanimini kontrol edin.
- Dosyanin fiziksel olarak var oldugunu dogrulayin.
- Ardindan:
  ```bash
  flutter pub get
  flutter clean
  flutter run
  ```
