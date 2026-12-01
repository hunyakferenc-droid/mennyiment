# Menti Identity & Universe – koncepció- és funkcióaudit

A jelenlegi fejlesztési alap a 4.1.1 Complete REVIEW. A Git-előzményben a 3.8-as Play-belső ág, a 4.0 Universe (#61) és a 4.1/4.1.1 Life (#62) külön ellenőrzési pont. A 2.2-es arculati és eszközkatalógus a narancssárga figurát, lila koronás sapkát, barna szemeket és fekete–arany ruházatot rögzíti. A teljes TikTok-montázs és a jóváhagyott Korsó-média az előző leltár szerint hiányzik. A nyolc Higgsfield-jelölt csak REVIEW-módban érhető el. [Médiaelőzmények](../menti-universe/audit-hu.md)

| Terület | Meglévő forrás és felépítés | 5.0-s döntés |
| --- | --- | --- |
| App és navigáció | `lib/main.dart`, öt meglévő fő fül, `MentiStartGate`, közös Material téma | A navigációs útvonalak és a napló gyorsgombja megmarad. A használati sorrend a saját karakter, az összefoglaló és a közvetlen műveletek köré rendeződik. |
| Arculat | `MentiDesign`, sötét felületek, arany elsődleges és lila másodlagos színek, helyi Roboto | A meglévő tokeneket bővítjük helyszín- és állapotjelzésekkel. A jelenetek és az eredeti képanyag külön rétegek maradnak. |
| Karakter és Studio | `MentiIdentityController`, `MentiStudioPage`, `MentiAvatarRenderer`, 18 teljes kinézet és szerkeszthető rétegek | A működő Studio, előnézet, levétel, összeállítások, szintfeloldások és aktuális karakter megjelenítése közvetlen útvonalat kapnak. A teljes kinézet és a réteges összeállítás két külön meglévő módszer. |
| Napló és pénzügy | `Drink`, `JournalWatch`, több időszakos statisztika, `FinanceCenterPage`, tényleges pénz és becslés a `SavingsGoalsPage` felületén | Elkülönített egyéb kiadás, helyi hétvégi költési terv és a naplóval összevethető összesítés. Meglévő italrekord, ár, valuta és céladat megőrzése. |
| Fejlődés | `MentiXpStore` egységes 50 XP/szint, napi bejelentkezés és heti események, meglévő ruhafeloldások | A meglévő pontforrás kompatibilisen bővül önkéntes, egyszer jóváírt tevékenységekkel. A jelvény és küszöb támogató visszajelzés. |
| Világ és játék | `LifeStage`, `LifeWorldMap`, `LifeTrail`, négy helyszín, 28 állomás, három játék, helyi dekoráció és napi esemény | A működő funkciókhoz közvetlen világkapcsolat. A játékok meglévő rekordjait és offline futását ellenőrizni kell. |
| Helyi társ és hang | `LifeDialogue`, 200 meglévő magyar–angol pár, opcionális emlékezet, `MentiCompanionBackend`, telepített TTS | Új élethelyzetekből választott eredeti párok. Az online közösségi és társ-backend terv külön marad a futó helyi szolgáltatástól. |
| Tárolás, export és nyelv | Típusozott `BackupDocument` és tranzakciós `BackupRestorer`, `SharedPreferences`, HU/EN ARB és helyi jelenetszöveg | Új adatok saját verziózott mezőben, a bázis kulcsainak átírása nélkül. Mindkét nyelven, kis és nagy nézetben ellenőrizhető. |
