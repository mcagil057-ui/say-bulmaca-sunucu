"""SideStore / AltStore kaynak dosyası (kaynak.json) üretir.

Telefondaki SideStore bu dosyayı okur: yeni derleme çıktıysa uygulamayı
kendisi günceller, 7 günlük imzayı da kendisi yeniler.

    python3 ios/kaynak.py <ipa yolu> <derleme no>  > kaynak.json
"""
import datetime
import json
import os
import sys

DEPO = os.environ.get("GITHUB_REPOSITORY", "mcagil057-ui/say-bulmaca-sunucu")
SITE = "https://sayi-bulmaca-u4e8.onrender.com"
IPA_ADRESI = "https://github.com/%s/releases/download/ios/SayiBulmaca.ipa" % DEPO
IKON = SITE + "/ikon-512.png"


def main():
    ipa, derleme = sys.argv[1], sys.argv[2]
    tarih = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    aciklama = "Sayıyı tut, rakibinkini bul. Arkadaşlarınla, botlarla ya da günün bulmacasıyla oyna."
    kaynak = {
        "name": "Sayı Bulmaca",
        "identifier": "com.sayibulmaca.kaynak",
        "subtitle": "Sayı Bulmaca'nın iPhone uygulaması",
        "iconURL": IKON,
        "website": SITE,
        "tintColor": "1f4fb5",
        "apps": [{
            "name": "Sayı Bulmaca",
            "bundleIdentifier": "com.sayibulmaca.oyun",
            "developerName": "Hemcan",
            "subtitle": "Çok oyunculu sayı tahmin oyunu",
            "localizedDescription": aciklama,
            "iconURL": IKON,
            "tintColor": "1f4fb5",
            "category": "games",
            "screenshotURLs": [],
            "versions": [{
                "version": "1.0",
                "buildVersion": str(derleme),
                "date": tarih,
                "localizedDescription": "Derleme %s" % derleme,
                "downloadURL": IPA_ADRESI,
                "size": os.path.getsize(ipa),
                "minOSVersion": "15.0",
            }],
            "appPermissions": {"entitlements": [], "privacy": {}},
        }],
        "news": [],
    }
    json.dump(kaynak, sys.stdout, ensure_ascii=False, indent=2)
    sys.stdout.write("\n")


if __name__ == "__main__":
    main()
