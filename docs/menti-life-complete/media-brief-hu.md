# Menti Life környezeti gyártási csomag

Az alábbi promptokat a tulajdonos egyenként használhatja. A meglévő Menti-képek a karakter és a perspektíva ellenőrzésére szolgálnak. A környezeti fájlok külön rétegek, a kezelőszervek és az akadályok az alkalmazásban kerülnek föléjük.

## Helyszínek, térkép és pálya

Minden prompt végére kerüljön a következő kiegészítés.

> Painterly stylized 3D storybook game environment for Menti Life, rich but readable shapes, warm brass and oak, muted aubergine and cool teal accents, soft shadows. Modern mobile game art with a clear foreground, middle ground and background. No character, person, watermark, typography, symbol that looks like a button, or built-in UI. Keep the center foreground clear for the separately composited original character.

| Hely és név | Leadás | Helyszíni prompt és elhelyezés |
| --- | --- | --- |
| Otthon, `home.webp` | 1050 × 1400, egyrétegű kép | “A lived-in oak sitting room with an arched window at x .42 y .22, shelves and brass lamp on the left, sofa below, calendar near the window, wardrobe and exit on the right, television and controller lower right, woven rug in the foreground. Third-person frontal interior, horizon at 40%. Leave the foreground center unobstructed.” Az új kép tartsa meg a bútorok helyét a tárgyjelölők alatt. |
| Kalanderdő, `forest.webp` | 1600 × 900 | “Deep woodland clearing with luminous shaft of soft afternoon light, layered old trees, mossy stone and a readable winding trail leading from bottom center to top right, small wooden sign at left. Dense detail at edges, open center path.” A törzs, ösvény és tábla kerüljön az egyrétegű háttérbe. |
| Csillagpark, `observatory.webp` | 1600 × 900 | “Quiet blue-hour garden observatory on far left, three softly glowing stars in a wide clean sky, lavender flower borders, brass telescope terrace and rising path, warm small windows and delicate ground mist.” A csillagkép pontjai kattintható felületi elemek. |
| Játékterem, `arcade.webp` | 1600 × 900 | “Cozy little amusement room with amber and magenta cabinet silhouettes, circular light pools, deep purple stage floor, arcade cabinets on left and right, empty central competition space, softly lit side curtain, no labels.” A játékpad és az időjelző külön kezelőelemek. |
| Világtérkép, `map.webp` | 1050 × 1312 | “Portrait aerial illustrated island. Woodland upper left, domed observatory upper right, small cottage lower left, violet arcade lower right. Dirt paths and carved bridges clearly connect the four substantial silhouettes. Waterfall below, soft mist only at outer borders.” Az állomások és a haladásszám külön maradnak. |
| Csillagfutam, `star-run.webp` | 1080 × 1600 | “Portrait runner track with a clear stone path turning slightly towards a starlit horizon, grass at edges, distant dim lanterns, violet night and blue haze. Flat open floor in lower 65 percent, strong depth near horizon, no airborne foreground objects or collectible stars.” A fénycsíkok, csillagok, akadályok és karakter külön mozognak. |

## Tizenkét önálló dekoráció

512 × 512 PNG vagy WebP valódi átlátszósággal, majd a validáló átalakítja WebP-re. Kép közepe 256, alsó érintkezési pontja 450 pixel. A tárgy és rá festett árnyéka maradjon 32 pixelen belüli biztonsági margóval. Ne legyen szoba, emelvény, felirat vagy karakter. Mindegyik sor kiegészítése a fenti színvilággal és enyhén elölnézeti izometrikus kamerával generálható.

| Fájlnév | Önálló tárgyprompt | Elhelyezés |
| --- | --- | --- |
| `star-lamp.webp` | “A compact brass five-point star table lamp with amber glass and short oak pedestal, warm practical glow within the star.” | Szekrény |
| `trailing-plant.webp` | “A pale glazed ceramic hanging pot with richly layered green ivy trailing down, three fine woven strings visible.” | Ablak |
| `mountain-picture.webp` | “A standing purple-and-gold tabletop frame, painting inside showing a lilac mountain and narrow river under dawn clouds.” | Polc |
| `purple-ottoman.webp` | “A deeply tufted plum round ottoman with gold piping, four short oak legs and velvet highlights.” | Szőnyeg |
| `ceramic-owl.webp` | “A three-dimensional glossy cobalt ceramic owl sculpture with brass inlays on a small flat base, clearly an inanimate figurine.” | Polc |
| `table-radio.webp` | “A small vintage half-round oak radio with woven brass grille and round knobs, power light only, no print.” | Szekrény |
| `mini-observatory.webp` | “A tiny turquoise observatory dome with a small brass lens peeking out and warmly lit plinth.” | Ablak |
| `short-telescope.webp` | “A short plum telescope on a three-legged oak stand, brass adjustment joints and purple lens, angled slightly upward.” | Szőnyeg |
| `paper-lantern.webp` | “A cube-shaped ivory paper lantern in a wooden frame, subtle amber stars behind the glass.” | Ablak |
| `gold-trophy.webp` | “A short broad golden trophy cup with small laurel engraving and a deep violet ribbon, unlettered.” | Polc |
| `mushroom-terrarium.webp` | “A small lidded hexagonal glass terrarium with brass edges, moss and three luminous amber mushrooms.” | Szekrény |
| `wooden-train.webp` | “A decorative miniature oak locomotive with short violet boiler, teal roof and brass wheels, angled to the left.” | Szőnyeg |

## Animációs gyártás az eredeti megjelenésből

Egyetlen közös, megjelenéshez kötött prompt használható. A `{lookId}` az [eredeti PNG-jegyzék](../menti-life/png-audit.json) pontos azonosítója. A referencia képet az eredeti fájlból töltsd be. Vitás arc- vagy ruharész esetén a klip kerüljön vissza ellenőrzésre.

> Animate the exact supplied Menti character image for {lookId}, preserving face geometry, eye positions, body proportions, skin, clothing, headwear and all accessories in every frame. Lock camera and crop from the supplied pose, full figure centered with margins on all sides. One gentle clearly visible action only. Keep the pose and lighting compatible with the original still at frame one and last frame. No morph, no new look, no character recreation, no added props, no camera move, no cut and no sound. Action: {action}.

Leadás H.264 MP4, hangtalan, 540 × 720 vagy 720 × 960, 24–30 fps, 3–5 másodperc, legfeljebb 6 MB és 8 másodperc. A lejátszó először az eredeti PNG-t mutatja. A kompozícióhoz stabil, egységes hátteret kell ellenőrizni. Gyártási fájlnév `menti-{lookId}-{reaction}-v1.mp4`. A nyolc meglévő REVIEW-fájlnál a fájlnév és a pontos hozzárendelés az eredeti jegyzék szerinti.

| Reakció | Pontos mozgás a közös prompt végére |
| --- | --- |
| `welcome` | “A brief welcoming hand raise, a soft smile, then return to the original pose.” |
| `wink` | “One short wink, eyes open again, a tiny held smile, no head turn.” |
| `thinking` | “A subtle thinking pause with a slight upward glance, then eyes back to the original direction.” |
| `congratulation` | “One brief congratulatory lift of both hands, then relax back to the original pose.” |
| `joy` | “A small joyful straight-up bounce, feet land in the exact original positions, one warm smile.” |
| `surprise` | “A tiny startled lean back lasting under half a second, then a calm return to the starting posture.” |
| `encouragement` | “One small supportive nod and brief open palm in front of the chest, then original pose.” |
| `rest` | “One slow breathing motion in the shoulders and a gentle blink, holding the same stance.” |
| `focus` | “Brief concentration shown by a slight focus of the eyes and steady posture.” Későbbi interakciós jelölt. |
| `return` | “A quiet look up and friendly nod as if greeting someone returning to the room.” A normál üdvözlés eseményének későbbi változata. |

A `focus` és a `return` gyártási javaslatok. A jelenlegi séma csak az alkalmazás ismert reakciókódjait fogadja. [Nyolc meglévő jelölt és forrásazonosító](../menti-life-41/media-hu.md)

## Beépítés

A REVIEW túlcsorduló menüjében nyisd meg a **Környezeti média előnézete** képernyőt. Válassz helyszínt vagy tárgyat és adj meg helyi képfájlt. Az előnézet a kiválasztott helyen is megjelenik az alkalmazás újraindításáig. A **Beépített kép visszaállítása** az adott helyi próbát törli.

Tartós beépítéshez futtasd a `python tool/life_environment_import.py home uj-szoba.png --preview szoba.html` parancsot. A méret, a formátum és a fájlméret ellenőrzése után a HTML-előnézet megadja az ujjlenyomatot. A jóváhagyott képet a `--install UJJLENYOMAT` kapcsolóval lehet az adott környezeti helyre másolni. A diff ellenőrzése és az új REVIEW-build készítése a tulajdonosi lépés. A karakterklip külön folyamatban kerülhet a normál katalógusba, a névvel, dátummal, pontos megjelenéssel és joghivatkozással ellátott jóváhagyás után. [Klipjóváhagyás](../menti-life-41/media-hu.md)
