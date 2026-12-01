# MennyiMent 5.0 REVIEW ellenőrzése

Az 5.0.0+57 tesztelt revíziója `14feb70d5377133e9f3185e2680fa50c7484e58a`. Az összehasonlításhoz a 4.1.1+56 REVIEW `aaf5b02858541a8806730d6648dcf6e80ce68269` revízióját használtuk. [GitHub Actions](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46612701924)

- A Flutter elemző hibamentes. 1300 automatizált teszt ment át. Az öt új teszt ellenőrzi a réteges ruhapróbát felszerelt teljes megjelenés mellett, a 210 reakciópár elérését, a 12 történet választásait, a pénzügyi időszakokat és az XP-jóváírás ismétlés elleni védelmét.
- Windows alatt a gyökérmappában levő `INDITAS.cmd` indította a helyi alkalmazást. Magyar és angol nyelven, 320, 390 és 420 pixeles nézetben ellenőriztük a költésképernyőt, a térképet, az offline játékot és a napló megőrzését. Az archívum közvetlenül a telepítési mappát tartalmazza. [Windows REVIEW](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46612701924/artifacts/15469158125)
- A vágatlan, hangos futás a lakást, a reakciót, a hangpróbát, a költés rögzítését, a hétvégi tervet, a ruhapróbát, a történetválasztást és mindhárom játékot mutatja. Időtartama 189,04 másodperc. A magyar és angol, előtte–utána képek és a nyers mérések ugyanitt érhetők el. [Windows-bizonyíték](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46612701924/artifacts/15469940612)
- Az API 35 Android-emulátor ugyanabban a futásban, egyező REVIEW-kulccsal frissített a 4.1.1-ről 5.0-ra. Újraindítás után mind a 13 vizsgált tárolt érték egyezett. A mezők között szerepel a napló és az ismeretlen mezője, a lakásdekor, a félretett pénz, a teljes öltözék, a nyelv, az XP, a kalandhaladás és a játékrekord. A külön natív próba kikapcsolt Wi-Fi-vel és mobiladattal végigment a dekoráció levételén és visszahelyezésén, a napi eseményen, a cél és kiadás mentésén, a történetválasztáson, a helyi beszélgetésen, mindhárom játékon és a naplón. A natív próba 1 perc 13 másodperc alatt ment át. [Emulátoros nyers bizonyíték](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46612701924/artifacts/15469688025)
- Az Android APK aláírása és 16 KB-os ZIP- és ELF-illesztése ellenőrzött. Az önálló 4.1.1 és 5.0 letöltött csomag eltérő REVIEW-aláírással készült. Közöttük a [mentési és visszaállítási útmutató](atadas-hu.md#adatmegőrzés-és-visszaállítás) szerinti JSON-átvitel használható. [Android REVIEW](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46612701924/artifacts/15468034478)
- Külön Chrome-próbában egy üres angol profillal végigment a nyelvválasztás, a felnőtt mód, a karakterválasztás és az opcionális cél mentése. Újratöltéskor közvetlenül az Otthon nyílt meg. A 490 pixeles magyar és az 1280 pixeles angol nézetben a Studio-választás és az újratöltés utáni megjelenés egyezett.

## Képkocka-mérés

Azonos Windows futtatón, ugyanazzal a Chrome-mal és 480 × 900-as nézetben három-három tényleges Csillagfutam-menetet mintáztunk képernyőfelvétel nélkül. A táblázat a böngésző `requestAnimationFrame` visszahívásainak sűrűségét és a képkockaközök menetenkénti 95. percentilisét mutatja.

| Változat | Mintavételi idő | Visszahívás másodpercenként | Menetenkénti p95 képkockaköz |
| --- | ---: | ---: | --- |
| 4.1.1 | 77,56 mp | 44,57 | 33,4 ms |
| 5.0 | 77,05 mp | 42,83 | 33,4 ms |

A végső Windows-mérésben az 5.0 átlaga 3,9%-kal alacsonyabb, a p95 azonos volt. Egy másik Windows-futásban 41,71-ről 44,09-re nőtt a mért átlag. A helyi szoftveres Chromium egyik próbája 29,65 és 21,90 visszahívást adott, fordított futási sorrendben mindkettő 30,9 körül volt. A futásokból tartós javulás vagy tartós lassulás nem igazolható. [Második Windows-mérés](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46608946735/artifacts/15467756659)

## Mentés és kiadási határok

Az italnapló, környezet, célok, állapotok, rekordok és ruhák a korábbi tárolójukban maradnak. Az egyéb költések, történetválasztások és az első személyes cél külön helyi kulcsot kaptak. A mentés az új dokumentumokat is tartalmazza, importnál ellenőrzi a formátumukat. A korábbi mentésből hiányzó helyi kulcsok megmaradnak. Külön próbában egy 5.0 JSON exportja és visszaolvasása után az egyéb kiadás, a hétvégi keret, a történetválasztás és az első cél is egyezett. A 4.1.1 formátumú mentés utólagos visszaolvasása az új adatokat érintetlenül hagyta.

Fizikai készüléken, valamint a Google Play kiadási aláírásával végzett próba még nyitott. Az eredeti karakter- és videóállományok változatlanok, a meglévő nyolc REVIEW-klip normál kiadása klipenkénti tulajdonosi és jogi jóváhagyáshoz kötött. [Mérföldkövek](merfoldkovek-hu.md)
