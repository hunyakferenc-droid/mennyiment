# Ellenőrzés és adatmegőrzés

Az ellenőrzés bázisa a 4.1.1 REVIEW `6ae39a5e51513ecd1469fe951bf1c6d70164da7a` revíziója. Az Android összevetés ugyanazzal a REVIEW kulccsal telepíti a két csomagot. Az ellenőrzés kiterjed az italnaplóra és ismeretlen mezőire, a kedvencekre, a rekordokra, a célokra, a profilra, a nyelvre, a csökkentett mozgásra, a teljes öltözékre, a szerzett XP-re és a lakásdekorra. A Windows összevetés mindkét verziót ugyanazzal a Flutterrel és Chrome-mal futtatja, egy futógép azonos méretezésén.

Az italnapló, környezet, célok, állapotok, rekordok és ruhák a korábbi tárolójukban maradnak. Az egyéb költések, történetválasztások és első személyes cél külön helyi kulcsot kaptak. A készülő mentés az új dokumentumokat is tartalmazza, és importnál ellenőrzi a formátumukat. A korábbi mentésből hiányzó kulcs érintetlen marad. A visszaállítás pontos lépései az [átadási útmutatóban](atadas-hu.md) szerepelnek.

Az 5.0 futtatásainak és a kiadási csomagoknak az állapota a draft PR-ben követhető. A termékkód csak a REVIEW csomag elkészítését kezdeményezi. Fizikai készüléken és Play-aláírással végzett kiadási próbát a későbbi éles kiadás előtt kell elvégezni.
