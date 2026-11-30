# MennyiMent? 3.8 – Google Play belső teszt

Alap a [3.8.0+53 REVIEW, #59](https://github.com/hunyakferenc-droid/mennyiment/pull/59), forrása `b2c97c3232c132cda5f223f85b17c19b37843707`. A Windows- és az Android-emulátoros REVIEW-ellenőrzés mindkét nyelven lefedte a 28 állomást. A Play-ről telepített változat fizikai készülékes próbája hátravan.

## Első feltöltés előtt

- Az első Play-kiadás megerősített csomagazonosítója `hu.mennyiment.app`. A lent megadott környezeti változó kapcsolja be ezt az azonosítót a kiadási buildhez.
- Ellenőrizd a Play Console Alkalmazásintegritás oldalát. Ha már regisztráltak feltöltőkulcsot, a hozzá tartozó helyi kulccsal kell aláírni. Első kiadásnál tulajdonosi gépen hozd létre és mentsd biztonságos helyre a feltöltőkulcsot. A Play App Signing alkalmazás-aláíró kulcsa külön szerepet tölt be. A kulcs és jelszavai maradjanak a tulajdonosnál.
- A buildszám alapértéke 53. Ha ezt vagy magasabb kódot már feltöltöttek, a következő, szabad és magasabb kódot használd a `--build-number` kapcsolóval.

## Release AAB fordítása és ellenőrzése

A `feature/play-internal-38` ágon, a Flutter 3.47.7 környezetben futtasd:

```powershell
$env:MENNYIMENT_PLAY_BUILD = '1'
try {
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'A függőségek letöltése sikertelen.' }
    flutter build appbundle --release
    if ($LASTEXITCODE -ne 0) { throw 'Az AAB fordítása sikertelen.' }
} finally {
    Remove-Item Env:MENNYIMENT_PLAY_BUILD
}
```

A Gradle az `android/key.properties` fájlból vagy a `MENNYIMENT_RELEASE_PROPERTIES` változóval megadott külső fájlból olvassa a `storeFile`, `storePassword`, `keyAlias` és `keyPassword` mezőket. Külső fájl esetén javasolt abszolút útvonalat használni a kulcstárhoz. Hibás vagy debug aláírásnál a build megáll. Az elkészült `.aab` fájl a `build/app/outputs/bundle/release/` mappában található.

- Futtasd a `jarsigner -verify` ellenőrzést és a `keytool -printcert -jarfile` paranccsal hasonlítsd össze az SHA-256 tanúsítvány-ujjlenyomatot a jóváhagyott feltöltőkulcséval.
- A `bundletool validate`, illetve a `bundletool dump manifest` adatai alapján ellenőrizd a csomagot, a verziót és a cél-API-t. Az új appokhoz a jelenlegi Google Play követelmény Android 16, API 36 vagy újabb.
- A `bundletool dump config` kimenetében ellenőrizd a `PAGE_ALIGNMENT_16K` beállítást, továbbá ellenőrizd a natív könyvtárak ELF-szegmenseinek 16 KB-os igazítását. Futtass indítási próbát 16 KB-os Android-környezetben. A korábbi debug vagy REVIEW APK vizsgálata erre a release AAB-ra nem ad igazolást.

## Belső teszt a Console-ban

1. Tesztelés és kiadás → Tesztelés → Belső tesztelés. A Tesztelők lapon add hozzá a saját, telefonon használt Google-fiókodat és a jóváhagyott tesztelőket.
2. Hozz létre kiadást, töltsd fel az ellenőrzött AAB-t, és illeszd be a kiadási megjegyzéseket. Nézd át a Console visszajelzését. A belső kiadás elindítása után a belépési linkkel lehet telepíteni.
3. Saját telefonon a Play Áruházból telepített példánnyal ellenőrizd az első indítást, a HU/EN váltást, az ital rögzítését próbaadattal, az első kalandot, az Emlékmintát, majd a JSON-mentést és visszaállítást. Újraindítás után ellenőrizd a próbanaplót és a haladást.
4. Ha korábbi REVIEW példány van a telefonon, az új csomagazonosító külön alkalmazást és külön helyi adatokat jelent. Egyező azonosító mellett eltérő tanúsítvány esetén a közvetlen frissítés elakadhat. Ilyenkor a meglévő napló megőrzéséhez először exportálj ellenőrzött JSON-mentést, és a Play-telepítést külön készüléken próbáld ki.

A belső teszt legfeljebb 100 tesztelőt támogat. A kizárólag belső teszten futó alkalmazás mentes a Data safety szakasz kitöltése alól. A későbbi áruházi felkészítés meglévő anyagai a [Play-dossziéban](play-2.3.1/README-hu.md) vannak.

## Kiadási megjegyzések

```text
<hu-HU>
Menti útja négy fejezetben és 28 állomással. Próbáld ki a Menti Emlékmintát három nehézségi szinten, és nézd meg a heti haladásodat a kalandtérképen.
</hu-HU>
<en-US>
Explore Menti’s Journey across four chapters and 28 stops. Try Menti’s memory game on three difficulty levels and see your weekly progress on the adventure map.
</en-US>
```

Források [Belső tesztelés](https://support.google.com/googleplay/android-developer/answer/9845334) · [Cél-API](https://support.google.com/googleplay/android-developer/answer/11926878) · [16 KB](https://developer.android.com/guide/practices/page-sizes) · [Flutter release AAB](https://docs.flutter.dev/deployment/android).
