# MennyiMent 4.1 – Menti Life REVIEW

A Windows-csomagban az `INDITAS.cmd` indítja az alkalmazást a Chrome-ban. Androidon a REVIEW az elkülönített `com.example.mennyiment.review` tesztcsomag. A Play-belső teszt és a kiadási aláírás konfigurációja változatlan.

A szobában a bútorokra helyezett jelölőkkel nyithatod meg a ruhatárat, a játéktermet, a napi kalandot, az eredményeket és a megtakarításokat. A kanapéról indul a helyi beszélgetés. A Világ fülön a térképről választhatsz helyszínt. A Csillagpark távcsöve három csillagképet mutat. A Csillagfutamnál három nehézség, húzás, szünet és újrakezdés érhető el.

A beszédhang alapból kikapcsolt. A beszélgetés beállításaiban bekapcsolhatod a helyi rendszerhangot és állíthatod a hangerőt. Ezután az aktuális üzenet melletti gomb olvassa fel Menti válaszát. Magyar és angol helyi hang választható, ha a rendszer telepített hangot jelez. A hang természetessége a platformtól függ.

Az 55-ös buildszám a REVIEW csomagé. A Play-verziókód foglaltságát a tulajdonos tudja ellenőrizni a Play Console-ban. A Play AAB a meglévő feltöltőkulccsal készül. [Tulajdonosi AAB útmutató](play-aab-hu.md)

- [4.0.0+54 Windows REVIEW](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937/artifacts/15398521617)
- [4.0.0+54 Android REVIEW](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46460397937/artifacts/15399696238)
- [Média-jóváhagyás és előnézetek](media-hu.md)
- [Társ és emlékezet](tars-hu.md)
- [Vizuális és műszaki döntések](latvany-hu.md)

Az Android csomagkezelő régebbi verzióra váltáskor vagy eltérő CI-tesztaláírás esetén visszautasíthatja a felültelepítést. A 4.0 visszaállításához készíts előbb JSON-mentést, mert a tesztcsomag eltávolítása törli helyi adatait. A Windows 4.0 külön mappában megőrizhető. Egy Chrome-profilban a két verzió ugyanazt a helyi címet és böngészőtárat használja. Váltás előtt állítsd le az előző kiszolgálót, és készíts JSON-mentést.
