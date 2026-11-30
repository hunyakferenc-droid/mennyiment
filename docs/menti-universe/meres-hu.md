# Teljesítmény-összehasonlítás

A Windows összehasonlításban mindkét build Flutter 3.47.7-tel készült. A 3.8 forrása `5882c1e9d3ed5187c8cb967892b2111501831a69`, a végső 4.0 alkalmazásforrás `46c0e5a588486dac174ef1e6b1ca0e4a7c4c8c3c`. A böngészőteszt azonos előre feltöltött, szintetikus profilt használ mindkét változatban.

| Csomag | A letölthető CI-archívum mérete |
| --- | ---: |
| 3.8 webes összehasonlítás | 122 227 493 bájt |
| 4.0 Windows REVIEW | 125 456 458 bájt |
| Eltérés | +3 228 965 bájt, +2,64% |

A 4.0 ZIP Windows indítót, útmutatókat és nyolc REVIEW-klipet is tartalmaz. A forrásellenőrzés a meglévő médiafájlokat bájtra azonosnak találta. A böngészős csomag a helyi betűket és megjelenítőt használja.

## Windows 2025 és Chrome 158.0.8127.89

| Párosított profil | Élő JS-heap, 3.8 | Élő JS-heap, 4.0 |
| --- | ---: | ---: |
| HU, fiú, 420 px | 23,77 MiB | 23,65 MiB |
| EN, lány, 390 px | 23,77 MiB | 23,72 MiB |
| HU, semleges, 320 px | 23,59 MiB | 23,74 MiB |

A három pillanatfelvételben a két változat élő JS-heapje egyaránt körülbelül 24 MiB. A teljes folyamat- és GPU-memóriához külön mérés szükséges. A 4.0 indítási időt rögzítő felvételi útvonal az első klip lejátszását is megvárta, ezért az indítási idők a két felvételi útvonalat jellemzik. A nyers adatok, a három párosított képernyőkép és a 38 másodperces bemutató a bizonyítékcsomagban található. [Windows és Chrome bizonyíték](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937/artifacts/15397843285)

## Android API 35 emulátor

| Nyitóképernyő pillanatfelvétele | 3.8 REVIEW | 4.0 REVIEW |
| --- | ---: | ---: |
| Összes folyamat-PSS | 339,5 MiB | 327,3 MiB |
| Összes folyamat-RSS | 430,1 MiB | 418,1 MiB |

A mérések ugyanazon az x86_64 emulátoron készültek, a megőrzési forgatókönyv részeként. Mindkét `gfxinfo` pillanatfelvételben három képkocka szerepel. A felületi folyamatosság összehasonlításához hosszabb képkockafelvétel szükséges. [Android emulátoros memória- és képkockaadatok](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937/artifacts/15400405326)

A Windows-forrásfordítás Gradle heapje 3 GB és legfeljebb két workerrel fut. A 8 GB-os tulajdonosi gép és a középkategóriás fizikai telefon külön mérési környezet.
