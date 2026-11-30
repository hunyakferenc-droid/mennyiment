# Tulajdonosi Play AAB-fordítás Windows alatt

A REVIEW csomag verziója `4.1.1+56`. A Play Console alkalmazáscsomag-kezelőjében ellenőrizd az 56-os verziókódot minden sávban a Play-fordítás előtt. Ha foglalt, a `pubspec.yaml` fájlban állítsd a kódot a legmagasabb korábban feltöltött kód fölé.

A projekt Flutter 3.47.7-et, a Gradle Java 17-et, 3 GB heapet és két workert használ. A Play-csomagazonosító `hu.mennyiment.app`. Nyiss PowerShellt a jóváhagyott forrás gyökerében. Az útvonal a meglévő külső konfigurációdra mutasson.

```powershell
flutter doctor -v
flutter pub get
$env:MENNYIMENT_PLAY_BUILD = '1'
$env:MENNYIMENT_RELEASE_PROPERTIES = 'D:\alairas\mennyiment-upload.properties'
flutter build appbundle --release
```

A külső fájl mezői `storeFile`, `storePassword`, `keyAlias`, `keyPassword` és szükség esetén `storeType`. Relatív `storeFile` esetén a tulajdonságfájl mappája a kiindulópont. A Gradle ellenőrzi az aláírási beállításokat és visszautasítja a debug-aláírást.

A csomag helye `build/app/outputs/bundle/release/app-release.aab`. Hasonlítsd össze a `keytool -printcert -jarfile` SHA-256 ujjlenyomatát a Play Console feltöltési tanúsítványával. A `bundletool dump manifest --bundle=…` kimenetben ellenőrizd a csomagnevet, a verziót és a cél-API-t. A `bundletool dump config --bundle=…` kimenetben keresd a `PAGE_ALIGNMENT_16K` értéket. Az Android hivatalos útmutatója szerint ellenőrizd az ARM64 ELF-szegmensigazítást és a bundle-ből készült APK-t a `zipalign -v -c -P 16 4 app.apk` paranccsal. [Android Developers](https://developer.android.com/guide/practices/page-sizes)

A tulajdonos dönt a feltöltésről. A kiinduló feltöltőkulcs- és csomagellenőrzés részletei a 3.8-as összeállítás útmutatójában találhatók. [Play belső teszt](../play-internal-3.8-hu.md)
