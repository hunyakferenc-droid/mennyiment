# UX- és médiaaudit

Báziscommit `5882c1e9d3ed5187c8cb967892b2111501831a69`, [GitHub PR #60](https://github.com/hunyakferenc-droid/mennyiment/pull/60).

| 3.8 útvonal | 4.0 helye | Megőrzött alrendszer |
| --- | --- | --- |
| Indítás, nyelv, korcsoport, karakter, név | Indítás, előnézeti reakció | Hozzáférési állapot, profil, helyreállítás |
| Kezdőlap, napi önreflexió | Otthon, Menti jelenete, napi tevékenységek | XP, napi állapot és beszélgetési események |
| Táblázatos kalandok, 28 állomás | Világ → Kalanderdő | Mai Menti Journey és AdventureStore saját, eredeti mentései |
| Közérzet, heti kihívások | Csillagpark, Napló, személyes központ | Közérzetnapló és kihívásadatok |
| Italrögzítés, kedvencek, szerkesztés | Otthon gyorsgomb és Napló | Naplóadatok, lekérdezés, kedvencek |
| Statisztika, pénzügy, célok, megtakarítás | Napló és pénzügyi útvonalak | Eredeti számítások, mentések és feltételezések |
| Ritmus, Emlékminta, Fitneszklub | Játék és Játékterem | Eredeti rekordok és kalandba ágyazott módok |
| Ruhatár, személyre szabás, jelvények | Én | Megjelenésválasztó, teljes képek, rétegelt örökölt profil |
| Beállítások, animációs előnézet, export és visszaállítás | Én és felső menü | Eredeti helyi adatrétegek és helyreállítás |
| Menti Alive, Animációs Stúdió | Elkülönített REVIEW-eszközök | Azonos médiakatalógusok és fájlok |

A Finch otthonának karakterközpontúságát a nagy, érinthető portré és a rövid napi tevékenység adja vissza. Az útvonal a Duolingo előre látható állomássorrendjéből merít. A My Talking Tom ihlette közvetlen érintésre adott reakciót, a Pokémon GO a külön környezetek felfedezését, a Headspace a nyugodt megálló hangulatát. A környezeteket a Flutter rajzolja. [Finch otthon](https://help.finchcare.com/hc/en-us/articles/37780000231309-Exploring-the-Finch-Home-Page) · [Duolingo – Learning path](https://blog.duolingo.com/new-duolingo-home-screen-design/) · [My Talking Tom](https://talkingtomandfriends.com/apps/my-talking-tom) · [Pokémon GO](https://pokemongolive.com/) · [Headspace](https://www.headspace.com/)

## Média

A [médiajegyzék](media.tsv) Git-objektumazonosítóval rögzíti a karakter- és hangforrásokat, videókat, katalógusokat. A fiú/lány/semleges, külön összeállítások, ruhák, kiegészítők, arc- és reakciórétegek a változatlan CompleteLook és MentiAvatarRenderer útvonalon jelennek meg. A normál katalógusban nulla jóváhagyott klip van. A korábbi jelöltek az izolált REVIEW-ban, a meglévő pontos karakterazonosító alapján használhatók. Az eredeti TikTok-montázs és jóváhagyott Korsó-média nem azonosítható az átadott fájlokban. A Higgsfield-jelöltekhez a repóban nincs tulajdonosi vagy felhasználásijog-jóváhagyás. [Korábbi licencellenőrzés](../menti-life/license-review.json) · [Higgsfield-forráslista](../menti-animation-studio/higgsfield-original-base-inventory-2026-11-17.md) · [Klip és karakter katalógus](../../tool/menti_animation_studio)

A kapcsolódó jelenetek a mostani klip vagy saját állókép fölött futnak. A külön reakciókat a közös animációs vezérlő és a mozgásbeállítás vezérli. Nincs másik összeállításhoz rendelt automatikus helyettesítő videó. A REVIEW webes és Android összeállítás helyi forrásból kapja a klipeket. A CanvasKit és a két betűcsalád helyben csomagolható. A Roboto és a Noto Color Emoji licencfájljai a csomagban találhatók.

| Pontos megjelenés | REVIEW-klip | Felhasználás |
| --- | --- | --- |
| `boy-festival-v1` | Üdvözlés, kacsintás, gratuláció | Otthon, érintés, szintlépés |
| `girl-base-v1` | Üdvözlés, kacsintás, gondolkodás | Otthon, érintés, erdei jelzőtábla |
| `neutral-base-v1` | Üdvözlés, kacsintás | Otthon és érintés |
| Többi pontos választás | Saját teljes PNG vagy meglévő rétegelt karakter | Minden jelenet, helyi mozgás és szöveges reakció |

## Médiaigény és promptok

A meglévő mutató minden sort a saját ruházatához és referenciájához köt. Az 5×3 állapotcsoportot elsőként fiú, lány, semleges alapváltozatra érdemes egyeztetni, majd választott teljes megjelenésekre lehet alkalmazni. A meglévő klipekhez ugyanaz a jóváhagyási folyamat tartozik. A lenti szöveg generálási brief.

| Jelenet | Változat | Mozdulat |
| --- | --- | --- |
| Otthon | Minden jelenleg választható összeállítás | Finom légzés, egy pislogás, hurokra alkalmas zárás |
| Érintés és üdvözlés | Saját ruha és alapkarakter | Apró integetés, visszatérés az alapállásba |
| Erdő | Saját ruha és alapkarakter | Rövid gondolkodás, felfelé pillantás, meglepett mosoly |
| Csillagpark | Saját ruha és alapkarakter | Nyugodt légzés, lassú pislogás, apró bólintás |
| Játék és kaland | Saját ruha és alapkarakter | Rövid ünneplő mozdulat, szélesedő mosoly, nyugalmi zárás |

**Higgsfield prompt.** Use the exact attached repository portrait for the selected look ID as the first-frame reference. Keep its original face, body proportions, hair, skin, clothes, accessories and texture unchanged. Fixed frontal framing, same footline and scale as the original, soft matching lighting. Animate only the specified action. Open and close in the same neutral pose, with no cut, camera pan, zoom, morph, new objects, captions, logos or audio. Deliver one 3–5 second 3:4 clip. Verify representative first, middle and final frames against the reference before any approval.

**Hang.** A lámpához és a csillagfelvételhez programmal szintetizált, 250 ms-os csengés került a helyi csomagba. A forrás két lecsengő szinuszjel 784 és 1174,66 Hz-en. Külső hangminta nem szükséges. A szakaszzárás külön hangja későbbi médiaigény. A hangoknak kis hangerőn is elkülönülőnek kell lenniük. Közös némítás és hangerő állítsa a felület hangerejét. Hangalapú Menti és külső AI-szolgáltató későbbi feladat.

A jövőbeli társ-implementáció az explicit felhasználói szándékot fogadó `MentiCompanion` szerződésre építhet. A jelenlegi szolgáltatás helyi és előre megírt. A karakterreakcióhoz nem kap naplóadatot. Közösségi funkcióhoz a jelenlegi helyi adatkezelés fölé lehet engedély- és moderációs réteget építeni. A felület az offline helyszíneket és funkciókat teszi elérhetővé.
