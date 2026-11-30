# Menti otthona és világa

Az otthon, az erdő, a csillagpark, a játékterem és a térkép öt, ehhez a kiadáshoz készült, karakter nélküli környezetillusztrációt kapott. Színek, fények és térmélység kötik össze őket. Az eredeti Menti-állókép és a már meglévő mozgásréteg külön kerül a háttér elé. A szobában a bútorokhoz kötött műveletek a tárgylistából is megnyithatók. Az éjszakai ablakfény és a nappali színváltozás a helyi órát követi. Új évszakos illusztráció azonos szobakivágással és tárgypozíciókkal vehető fel, a jelenlegi kiadásban a négy napszak van bekötve.

| Megvizsgált megoldás | Menti Life döntés |
| --- | --- |
| A Finch a társas élményt mindennapi, kicsi lépésekhez kapcsolja. | A társ témát kezdeményez, a felhasználó választ tevékenységet és szabályozza az emlékezetet. [Finch](https://finchcare.com/about-finch) |
| A My Talking Tom 2 otthona volt a viszonyítási pont a rövid interakciókhoz és játékhoz. | Az otthon tárgyai meglévő funkciókhoz vezetnek. Az emlékpolc a megszerzett eredményekhez, a tévé a jelenetekhez visz. [Outfit7](https://play.google.com/store/apps/details?id=com.outfit7.mytalkingtom2) |
| Az Animal Crossing a környezetet valós időhöz igazítja. | A szobahangulat és az üdvözlés a helyi napszakot követi, minden helyszín egész nap elérhető. [Nintendo](https://animalcrossing.nintendo.com/new-horizons/explore/) |
| A Township eltérő rendeltetésű épületekbe rendezi a település teendőit. | Az otthon, az erdő, a csillagpark és a játékterem saját sziluettet és tevékenységet kapott. [Playrix](https://play.google.com/store/apps/details?id=com.playrix.township) |
| A Pokémon GO térképe felismerhető helyszíneket és interakciós pontokat jelöl. | A világtérkép az eredeti 28 állomásos ösvényhez vezet. Az útvonal helyben követi a mentett haladást. [Pokémon GO súgó](https://niantic.helpshift.com/hc/en/6-pokemon-go/faq/84-map-view/) |

## Csillagfutam és renderelés

A Flutter `Ticker` és a játéktérhez kötött frissítés elegendő az egyetlen pálya és kevés egyidejű objektum kezelésére. A felület csak a pontszám vagy a kijelzett másodperc változásakor épül újra teljesen. A kép dekódolása az adott helyszín megnyitásakor történik. A Flame saját játékhurkot, komponensfát és kamerát kínál. Összetettebb pályák esetén adna többletet, a jelenlegi változat a meglévő Flutter-rétegeket használja. A kiadás alkalmasságát középkategóriás készüléken profil módban mért képkockaidők mutatják meg. [Flutter teljesítmény](https://docs.flutter.dev/perf/best-practices) · [FlameGame](https://docs.flame-engine.org/latest/flame/game.html)
