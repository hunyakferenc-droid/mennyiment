# MennyiMent 4.1.1 megfelelőségi táblázat

| Követelmény | Státusz | Konkrét megvalósítás vagy függőség |
| --- | --- | --- |
| 1. Ritmus és Emlékminta | Elkészült | A Ritmusban lejátszható és kiemelt minta, három tempó, időkorlát nélküli gyakorlás és növekvő sorozat. Az Emlékmintában három hossz és tempó, eltérő hangok és vizuális előrehaladás. Mindkét játék eredményénél a kiválasztott eredeti Menti reagál. |
| 2. Megtakarítási célok | Elkészült | Szerkeszthető név, kép, célösszeg, határidő és tényleges összeg. A meglévő célok az eredeti tárolóból nyílnak meg. Az időarányos becslés külön lenyitható részben jelenik meg. |
| 3. Otthondekoráció | Elkészült | 12 önálló képfájl négy szobahelyre. Négy kezdő és nyolc eseménnyel elérhető tárgy. A beszerzett lehetőség és az elhelyezés helyben mentődik. |
| 4. Napi események | Elkészült | 32 magyar–angol esemény a szobához, játékhoz, beszélgetéshez, dekorációhoz és a két felfedezhető helyhez. A részvétel választható. A haladásnak nincs folytonossági feltétele. |
| 5. Első 60 másodperc | Elkészült | Az új felhasználó a kezdőlapon találja a rövid bemutatót. Kipróbálható a saját Menti reakciója, a szobalámpa és a háromjeles feladat. A bemutató átugorható és újranyitható. |
| 6. Használhatóság | Részleges | Az öt fő útvonal, a tárgylista, a célok és a teljes alkalmazás regressziós csomagja ellenőrzött. A fő menü kevesebb ismétlődő elemet, a fő útvonalak kevesebb kártyát kaptak. Az italrögzítés közvetlenül a felső sávból is indítható. Az összes örökölt képernyőre külön, kézi használhatósági vizsgálat még nyitott. |
| 7. Médiagyártási csomag | Elkészült | Hat helyszín-, térkép- és pályaprompt, 12 tárgyprompt, reakciónkénti animációs utasítás, leadási és rétegkompozíciós leírás. [Gyártás](media-brief-hu.md) |
| 8. Médiaimportáló és előnézet | Elkészült | REVIEW helyi képválasztó a valódi helyszínhez, továbbá méretet, formátumot és ujjlenyomatot ellenőrző helyi beépítő eszköz. [Beépítés](media-brief-hu.md#beépítés) |
| 9. Karakter- és médiaazonosság | Elkészült | A bázishoz mért karakterképek, megjelenéskatalógus, renderelő és forrásvideók egyeznek. Az új képek környezeti tárgyak. |
| 10. Helyi társ és backend | Elkészült | Helyi beszélgetés, rendszerhangteszt és külön rögzített hangminta. A backend szerződését egy valódi helyi HTTP-teszt ellenőrzi. A futó REVIEW helyi konfigurációval indul. [Szerződés](backend-hu.md) |
| 11. Nyolc REVIEW-klip | Tulajdonosi közreműködés | A technikai és képkockás vizsgálat elkészült. A tulajdonosi jogi, vizuális és alkalmazási helyre szóló döntés klipenként szükséges. [Klipjelentés](klip-jelentes-hu.md) |
| 12. Regresszió, eszközök és képkockák | Az Actions bizonyítékában ellenőrizhető | Flutter, Android-emulátor, Windows Chrome, bázishoz kötött adat- és médiaegyezés, valamint legalább 60 másodperces Csillagfutam-minta böngészőben. A fej nélküli böngészőmérés módszere a bizonyíték JSON-ban szerepel. |
| 13. Legalább két perc vágatlan felvétel | Az Actions bizonyítékában ellenőrizhető | Egyetlen valós alkalmazásmenet, eredeti videóképekkel és a lejátszott alkalmazáshanggal. Az otthon, reakciók, hang, dekoráció, napi esemény, cél és három játék látható. |
| 14. ZIP, APK és dokumentáció | Az Actions bizonyítékában ellenőrizhető | Külön Windows- és Android-csomag, útmutatók és a 4.1/4.1.1 összehasonlító képernyőképek. |
| 15. Közvetlen Windows ZIP | Elkészült | Az Actions a kész mappát archiválja. Az `INDITAS.cmd` a gyökérben van. A munkafolyamat ellenőrzi a gyökérfájlt és a belső ZIP-fájlok hiányát. |
| 16. Tételes táblázat | Elkészült | A jelen dokumentum követi mind a 16 pontot és jelzi a nyitott feladatokat. |

A 56-os Play-verziókód szabad állapotát a Play Console tulajdonosa tudja ellenőrizni. A draft PR a 4.1.1 REVIEW forrása. [Átadás](atadas-hu.md)
