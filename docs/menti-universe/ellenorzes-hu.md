# Ellenőrzési napló

A tesztelt 4.0 alkalmazásforrás `46c0e5a588486dac174ef1e6b1ca0e4a7c4c8c3c`. A kiindulási pont a #60 PR `5882c1e9d3ed5187c8cb967892b2111501831a69` commitja. A csomagok forrását a mellettük található `build-info.txt` rögzíti. [Futtatás](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937)

| Ellenőrzés | Eredmény |
| --- | --- |
| Flutter 3.47.7 statikus elemzés | 0 probléma |
| Teljes Flutter-tesztkészlet, Europe/Budapest | 1 289 teszt sikeres, beleértve a visszaállítást és az óraátállítást |
| Új 320 px-es, 200%-os widgetteszt | Magyar és angol otthon, világ, jelenettárgyak, napló |
| Windows indító, valódi Chrome | Sikeres kibontás és indítás. Magyar és angol útvonal, három karaktercsalád, kliplejátszás, offline Csillagfutam, változatlan napló |
| Android REVIEW APK | 4.0.0+54, `com.example.mennyiment.review`, ellenőrzött APK-aláírás, 16 KB-os ZIP- és 64 bites ELF-igazítás |
| Android API 35 emulátor, x86_64 | Sikeres, azonos kulcsos 3.8 → 4.0 REVIEW csere. Nyolc adatkulcs változatlan maradt az új folyamat indulása után. |
| Android offline integráció | Az otthon és a Csillagpark érintése, a három játékmenet végigjátszása és a napló megnyitása sikeres kikapcsolt Wi-Fi és mobiladat mellett. |
| Eredeti média | Az eredeti médiafájlokon nincs Git-diff. Az ellenőrzőeszköz 18 eredeti PNG hashét igazolta. A külön REVIEW nyolc meglévő klipet csomagol |
| Play aláírási konfiguráció | Az `android/app/build.gradle.kts` fájl Git-objektumazonosítója egyezik a #60 bázisával |

- [Windows REVIEW ZIP](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937/artifacts/15398521617)
- [Windows és Chrome bizonyíték, előtte–utána képek és webm bemutató](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937/artifacts/15397843285)
- [Android APK, SHA-256 és igazítási jelentés](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937/artifacts/15399696238)
- [Android emulátoros bizonyíték, frissítés, képek és naplók](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937/artifacts/15400405326)
- [Teljesítmény-összehasonlítás](meres-hu.md)

Az emulátor a korábbi REVIEW csomaggal és szintetikus 3.8-as adatokkal futott. A karakterválasztás, a napló, az XP, a 28 állomásos út, a Ritmus-rekord, a nyelv, a mozgásbeállítás és a hozzáférési állapot megmaradt.

A fizikai Android készülék és a tulajdonos 8 GB-os PC-je külön mérési környezet. A Play AAB a tulajdonos meglévő feltöltőkulcsával készül. Az 54-es Play-verziókód használhatóságát a Play Console-ban kell ellenőrizni. [Play-fordítási útmutató](play-aab-hu.md)
