# 🧮 MathMaster - Flutter Math Quiz App

## 📱 Proje Özeti

MathMaster, Flutter ile geliştirilmiş kapsamlı bir matematik quiz uygulamasıdır. Kullanıcılar farklı zorluk seviyelerinde matematik sorularını çözerek puan kazanabilir, günlük meydan okumalar tamamlayabilir ve reklamlar izleyerek bonus ödüller alabilirler.

## 🚀 Özellikler

### 🎯 Oyun Modları
- **Quick Quiz**: Sınırsız soru çözme modu
- **Daily Challenge**: Günlük 10 soruluk meydan okuma
- **Time Trial**: Zamana karşı yarış modu

### 📊 Zorluk Seviyeleri
- **Easy**: Basit matematik işlemleri (1-15 arası sayılar)
- **Medium**: Orta seviye işlemler (10-50 arası sayılar)
- **Hard**: Zor matematik problemleri (20-150 arası sayılar)

### 💰 Reklam Entegrasyonu
- **Banner Ads**: Her sayfada alt kısımda sabit banner
- **Interstitial Ads**: Her 7 soruda bir geçiş reklamı
- **Rewarded Ads**: İpucu almak için ödüllü reklam
- **Rewarded Interstitial**: Bonus puan kazanmak için reklam
- **App Open Ads**: Uygulama açılışında gösterilen reklam

### 🎁 Ödül Sistemi
- **Hint System**: Yanlış cevapları kaldırma
- **Bonus Points**: +50 puan kazanma
- **Level System**: Puan biriktirerek seviye atlama
- **Leaderboard**: En yüksek skorları görme

## 🏗️ Proje Yapısı

```
lib/
├── main.dart                    # Ana uygulama giriş noktası
├── screens/                    # Ekran dosyaları
│   ├── splash_screen.dart      # Açılış ekranı
│   ├── dashboard_screen.dart   # Ana sayfa
│   ├── quick_quiz_screen.dart  # Hızlı quiz ekranı
│   ├── daily_challenge_screen.dart # Günlük meydan okuma
│   ├── game_result_screen.dart # Oyun sonuç ekranı
│   └── leaderboard_screen.dart # Lider tablosu
├── services/                   # Servis dosyaları
│   ├── ad_service.dart        # Reklam yönetimi
│   ├── game_service.dart      # Oyun mantığı
│   └── storage_service.dart   # Veri saklama
├── utils/                     # Yardımcı dosyalar
│   └── app_theme.dart        # Tema ve renkler
└── widgets/                   # Özel widget'lar
    ├── animated_counter.dart  # Animasyonlu sayaç
    ├── level_progress_bar.dart # Seviye ilerleme çubuğu
    └── stat_card.dart        # İstatistik kartı
```

## 📦 Kullanılan Paketler

### Temel Paketler
```yaml
dependencies:
  flutter: sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.1.2              # State management
  shared_preferences: ^2.2.2    # Yerel veri saklama
  intl: ^0.19.0                 # Tarih/saat formatları
  url_launcher: ^6.2.5          # URL açma (Privacy Policy)

# Reklam Paketleri
  google_mobile_ads: ^5.1.0     # Google AdMob entegrasyonu

# Animasyon Paketleri
  flutter_animate: ^4.5.0       # Gelişmiş animasyonlar
  confetti: ^0.7.0              # Konfeti animasyonu
  lottie: ^3.1.2                # Lottie animasyonları
```

## 🎨 Tasarım Sistemi

### Renkler
```dart
class AppTheme {
  static const Color primaryColor = Color(0xFF6366F1);
  static const Color secondaryColor = Color(0xFF8B5CF6);
  static const Color successColor = Color(0xFF10B981);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color warningColor = Color(0xFFF59E0B);
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryColor, secondaryColor],
  );
}
```

### Tipografi
- **Heading1**: 32px, Bold - Ana başlıklar
- **Heading2**: 24px, SemiBold - Alt başlıklar
- **Body1**: 16px, Regular - Normal metin
- **Body2**: 14px, Regular - Küçük metin
- **Caption**: 12px, Regular - Açıklama metinleri

## 🔧 Kurulum

### Gereksinimler
- Flutter SDK (3.9.2+)
- Dart SDK
- Android Studio / VS Code
- Android SDK (API 21+)
- iOS 12.0+ (iOS geliştirme için)

### Kurulum Adımları

1. **Projeyi klonlayın**
```bash
git clone <repository-url>
cd mathmaster
```

2. **Bağımlılıkları yükleyin**
```bash
flutter pub get
```

3. **Android için AdMob yapılandırması**
`android/app/src/main/AndroidManifest.xml` dosyasına ekleyin:
```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-8239080327367611~1234567890"/>
```

4. **iOS için AdMob yapılandırması**
`ios/Runner/Info.plist` dosyasına ekleyin:
```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-8239080327367611~1234567890</string>
```

5. **Uygulamayı çalıştırın**
```bash
flutter run
```

## 📱 Reklam Konfigürasyonu

### AdMob Reklam Birimleri
```dart
class AdService {
  // Production Ad Unit IDs
  static const String _bannerAdUnitId = 'ca-app-pub-8239080327367611/6507483779';
  static const String _interstitialAdUnitId = 'ca-app-pub-8239080327367611/4719759386';
  static const String _rewardedAdUnitId = 'ca-app-pub-8239080327367611/6979289270';
  static const String _rewardedInterstitialAdUnitId = 'ca-app-pub-8239080327367611/6979289270';
  static const String _appOpenAdUnitId = 'ca-app-pub-8239080327367611/8721398745';
}
```

### Reklam Gösterim Stratejisi
- **Banner**: Her sayfada sürekli gösterim
- **Interstitial**: Her 7 soruda bir gösterim
- **Rewarded**: Kullanıcı isteğine bağlı (ipucu için)
- **Rewarded Interstitial**: Kullanıcı isteğine bağlı (bonus puan için)
- **App Open**: Uygulama açılışında

## 🎮 Oyun Mekanikleri

### Soru Üretimi
```dart
// Easy Level - Kolay seviye
num1 = _random.nextInt(15) + 1;    // 1-15
num2 = _random.nextInt(15) + 1;    // 1-15

// Medium Level - Orta seviye  
num1 = _random.nextInt(30) + 10;   // 10-40
num2 = _random.nextInt(30) + 10;   // 10-40

// Hard Level - Zor seviye
num1 = _random.nextInt(80) + 20;   // 20-100
num2 = _random.nextInt(80) + 20;   // 20-100
```

### Puan Sistemi
```dart
int _calculatePoints() {
  int basePoints = 10;
  
  // Zorluk çarpanı
  switch (_currentDifficulty) {
    case DifficultyLevel.easy: basePoints *= 1; break;
    case DifficultyLevel.medium: basePoints *= 2; break;
    case DifficultyLevel.hard: basePoints *= 3; break;
  }
  
  // Zaman bonusu (Time Trial için)
  if (_currentMode == GameMode.timeTrial && _timeRemaining > 30) {
    basePoints += 5;
  }
  
  return basePoints;
}
```

## 🔄 State Management

### Provider Yapısı
```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => StorageService(prefs)),
    ChangeNotifierProvider(create: (_) => AdService()),
    ChangeNotifierProxyProvider<StorageService, GameService>(
      create: (context) => GameService(
        Provider.of<StorageService>(context, listen: false),
      ),
      update: (context, storage, previous) => 
        previous ?? GameService(storage),
    ),
  ],
  child: MaterialApp(...),
)
```

### Veri Saklama
- **SharedPreferences** kullanılarak yerel veri saklama
- Kullanıcı puanları, seviye bilgileri, istatistikler
- Günlük meydan okuma durumu
- Lider tablosu verileri

## 🎯 Performans Optimizasyonları

### Animasyon Optimizasyonları
- Cevap sonrası animasyonlar kaldırıldı
- Soru geçiş süreleri minimize edildi (100ms)
- Konfeti animasyonu süresi kısaltıldı (500ms)
- Controller animasyonları optimize edildi

### Reklam Optimizasyonları
- Reklam yükleme işlemleri arka planda
- Banner reklamları sabit konumda
- Interstitial reklamlar doğal geçişlerde
- Rewarded reklamlar kullanıcı kontrolünde

## 🔒 Gizlilik ve Güvenlik

### Privacy Policy
- Uygulama içinde Privacy Policy linki mevcut
- Link: https://math-master-2ta2f1ux2-tekbasmucahits-projects.vercel.app/privacy-policy
- GDPR ve CCPA uyumlu veri toplama

### Veri Güvenliği
- Yerel veri şifreleme
- Kişisel bilgi toplamama
- Anonim kullanım istatistikleri

## 🚀 Dağıtım

### Android APK Oluşturma
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS Build
```bash
flutter build ios --release
```

## 📊 Analitik ve Metrikler

### Takip Edilen Metrikler
- Günlük aktif kullanıcılar (DAU)
- Oturum süresi
- Soru başına geçen süre
- Reklam görüntüleme oranları
- Kullanıcı tutma oranı

### Reklam Metrikleri
- Banner ad impression rate
- Interstitial ad completion rate
- Rewarded ad completion rate
- eCPM (effective Cost Per Mille)

## 🐛 Bilinen Sorunlar ve Çözümler

### AdWidget Tree Hatası
**Sorun**: "This AdWidget is already in the Widget tree" hatası
**Çözüm**: Banner reklamlarının tek instance kullanımı sağlanmalı

### Animasyon Performansı
**Sorun**: Çok fazla animasyon ana thread'i blokluyor
**Çözüm**: Animasyon süreleri kısaltıldı ve gereksiz animasyonlar kaldırıldı

## 🔄 Güncellemeler ve Versiyon Geçmişi

### v2.0.0 (Mevcut)
- ✅ Kapsamlı reklam entegrasyonu
- ✅ Optimized animasyonlar
- ✅ Geliştirilmiş UI/UX
- ✅ Rewarded ad butonları yeniden tasarlandı
- ✅ Banner reklamları tüm sayfalarda
- ✅ Privacy Policy linki eklendi

### Gelecek Güncellemeler
- 🔄 Multiplayer mod
- 🔄 Sosyal medya paylaşımı
- 🔄 Daha fazla matematik kategorisi
- 🔄 Sesli sorular
- 🔄 Tema seçenekleri

## 👥 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/AmazingFeature`)
3. Değişikliklerinizi commit edin (`git commit -m 'Add some AmazingFeature'`)
4. Branch'inizi push edin (`git push origin feature/AmazingFeature`)
5. Pull Request oluşturun

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için `LICENSE` dosyasına bakın.

## 📞 İletişim

- **Geliştirici**: [Geliştirici Adı]
- **Email**: [email@example.com]
- **GitHub**: [github.com/username]

## 🙏 Teşekkürler

- Flutter ekibine harika framework için
- Google AdMob ekibine reklam entegrasyonu için
- Açık kaynak topluluğuna katkıları için

---

**MathMaster** - Matematik öğrenmeyi eğlenceli hale getiren quiz uygulaması! 🧮✨