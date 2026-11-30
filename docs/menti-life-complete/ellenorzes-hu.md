# MennyiMent 4.1.1 REVIEW ellenőrzése

A fordított alkalmazás forrása `aaf5b02858541a8806730d6648dcf6e80ce68269`. A 4.1-es összehasonlítás alapja a megadott `218e9ddf39c47d77d3f5432ed0feed3200379d3a` commit. [GitHub Actions](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46497305887)

- A Flutter elemző hibamentes. 1295 automatizált teszt ment át. A tesztcsomag része az új dekoráció és napi esemény mentése, a régi megtakarítási mezők megőrzése és a hozzájárulásos backend-szerződés valódi próbakiszolgálóval.
- A Windows 2025 futtató a kész ZIP gyökérmappájából indította az `INDITAS.cmd` fájlt. A Chrome 158 három karaktercsaláddal, 320, 390 és 420 pixeles nézetben ellenőrizte a helyi működést, a napló megőrzését és az eredeti üdvözlőklipet. A médiaimport a helyi képet betöltötte, majd visszaállította a beépített környezetet.
- A felvétel 127,40 másodperc. A videó és a hang egyetlen alkalmazásmenetben készült. Hallható a rögzített magyar hangminta és a játékhang. A csomag tartalmazza a 4.1 előtti állapotot, a 4.1.1 képernyőképeket és a nyers méréseket. [Windows-bizonyíték és bemutató](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46497305887/artifacts/15414594964)
- Külön helyi Chrome-próba saját képpel mentett megtakarítási célt. A felső sávból megnyitható az italrögzítés. A Napló és Én fülekről külön próbán elérhető volt a statisztika, a pénzügy, az elemzés, a heti jelentés, a személyes cél, a ruhatár, a személyes központ, a kihívások, a beállítások és a mentés.
- A karakter- és média-integritási vizsgálat 18 eredeti PNG-t és a változatlan bázisfájlokat ellenőrizte. Mind a nyolc REVIEW-klip teljes dekódolása átment. [Klipjelentés](klip-jelentes-hu.md)

## Képkocka-mérés

Azonos Windows 2025 futtatón, Chrome 158-ban, 480 × 900-as nézetben, 3-3 Csillagfutam-menetet mintáztunk képernyőfelvétel nélkül. A mérés a böngésző `requestAnimationFrame` visszahívásainak időközéből számolt. Az adat böngészős renderelési ritmust jelez.

| Változat | Összesített mintavétel | Átlagos visszahívás másodpercenként | Menetenkénti p95 képkockaköz |
| --- | ---: | ---: | --- |
| 4.1.0 | 76,25 mp | 58,49 | 16,8 ms |
| 4.1.1 | 75,75 mp | 59,16 | 16,7–16,8 ms |

A képernyőfelvétellel párhuzamos próba külön szerepel a bizonyítékban. A fizikai telefonon várható értékhez készülékes profilozás szükséges.

## Android

A REVIEW APK fordítása, aláírása és 16 KB-os illesztése ellenőrzött. Az API 35 emulátor a megadott 4.1 forrásból fordított csomagról ugyanazzal a tesztkulccsal frissített. Újraindítás után 12 ellenőrzött mező értéke egyezett, köztük a karakter, a napló, a megtakarítás, a helyi társ, az XP, a kalandállapot és a játékrekord. A kibővített natív teszt kikapcsolt Wi-Fi-vel és mobiladattal ellenőrizte a beszélgetést, a dekorációt, a napi eseményt, az új cél mentését, a világot, mindhárom játékot és a napló megőrzését. A futás 59 másodperc alatt átment. A saját képes célmentés külön Chrome-próbában is átment. [Android frissítési bizonyíték](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46497305887/artifacts/15415109079)
