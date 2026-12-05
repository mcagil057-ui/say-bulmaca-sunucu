# Sayı Bulmaca'yı iPhone'a kurmak (ücretsiz)

Uygulama GitHub'da derleniyor. İmzayı telefondaki **SideStore** senin ücretsiz
Apple hesabınla atıyor ve her 7 günde bir kendisi yeniliyor. Bilgisayar yalnızca
ilk kurulumda bir kez gerekiyor.

Kaynak adresi (SideStore'a eklenecek):

    https://github.com/mcagil057-ui/say-bulmaca-sunucu/releases/download/ios/kaynak.json

## Bir kez yapılacaklar

**Bilgisayarda**
1. iTunes'u kur ve bir kez aç (telefonu tanıması için). Apple'ın sitesindeki sürüm önerilir.
2. iloader'ı indir ve kur: https://github.com/nab138/iloader/releases → `iloader-windows-x64.msi`
3. iPhone'u USB kabloyla bağla. Telefonda "Bu bilgisayara güvenilsin mi?" çıkarsa **Güven** de.
4. iloader'da Apple hesabınla giriş yap, telefonunu seç, **SideStore (Stable)**'ı kur.

**iPhone'da**
5. App Store'dan **LocalDevVPN**'i kur.
6. Ayarlar → Gizlilik ve Güvenlik → **Geliştirici Modu**'nu aç. Telefon yeniden başlar, açılınca "Aç" de.
7. Ayarlar → Genel → VPN ve Cihaz Yönetimi → Apple hesabın → **Güven**.
8. LocalDevVPN'i aç, **Connect**'e bas.
9. SideStore'u aç, Ayarlar'dan Apple hesabınla giriş yap.
10. SideStore → **Sources** → **+** → yukarıdaki kaynak adresini yapıştır.
11. Kaynakta **Sayı Bulmaca**'yı bul, **Free / Get**'e bas. Ana ekrana gelir.

## Otomatik yenileme

- LocalDevVPN **açık kalsın**. Kapalıyken SideStore yenileyemez.
- Telefon gece Wi-Fi'da şarjdayken SideStore uygulamaları kendisi yeniler.
- Garanti olsun dersen: Kestirmeler → Otomasyon → Günün Saati (ör. 03:00) →
  SideStore'un **Refresh All Apps** eylemi → "Hemen çalıştır".
- GitHub'da yeni derleme çıkınca SideStore → Updates'te görünür.

## Bilmen gerekenler

- Ücretsiz hesapta aynı anda **3** uygulama olabilir. SideStore da bunlardan biri sayılır,
  yani Sayı Bulmaca'dan sonra 1 yer kalır.
- 7 gün içinde yenilenmezse uygulama açılmaz ama silinmez. SideStore'dan yenileyince
  geri gelir, ayarlar ve adın kaybolmaz.
- Oyun sunucudaki siteyi açıyor. Oyun güncellemeleri için uygulamayı yeniden kurmak gerekmez.
- SideStore da süresi dolarsa: bilgisayarda iloader'ı açıp SideStore'u yeniden kur.

## Yedek yol

SideStore uğraştırırsa: Sideloadly (https://sideloadly.io) ile `SayiBulmaca.ipa`'yı
USB'den kur. Bu durumda yenilemeyi 7 günde bir bilgisayardan elle yaparsın.
IPA: https://github.com/mcagil057-ui/say-bulmaca-sunucu/releases/download/ios/SayiBulmaca.ipa
