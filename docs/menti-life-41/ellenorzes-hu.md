# MennyiMent 4.1 REVIEW ellenőrzése

A kipróbált alkalmazás forrása `b79edb924572a9ec4eba0a313677ca475ea3ea9a`, verziója `4.1.0+55`. A 4.0 viszonyítási pont a 61-es PR `f82cb8dfd4116a4adc5724aa4071a4c448b30cbc` commitja. [GitHub Actions futás](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46478328116)

- A Flutter elemző hibamentes. Mind az 1292 automatizált teszt átment, köztük a 320 pixeles, 200%-os magyar és angol navigáció. Külön próba ellenőrizte, hogy a szoba tárgylistájából 320 pixeles, 200%-os felületen is megnyitható a helyi beszélgetés.
- A meglévő karakterképek és klipforrások fájljai egyeznek a 4.0-s alappal. A név és joghivatkozás nélküli jóváhagyási próba elbukott. A csomagban nyolc REVIEW-klip és nulla normál katalógusbejegyzés van.
- A Windows 2025 futtató kibontotta a ZIP-et és az `INDITAS.cmd` indítóból nyitotta meg a helyi példányt. A Chrome 158 mindhárom karaktercsaládnál lejátszotta a saját üdvözlő klipet. A magyar és angol útvonalak elérték a helyi beszélgetést, a térképet, az erdőt és a csillagparkot. A Csillagfutam hálózat nélkül is véget ért, a próbanapló megmaradt, és a kliens nulla külső kérést indított. Az archívum 44 másodperces videót és 4.0–4.1 képernyőképeket tartalmaz. [Windowsos bizonyítékcsomag](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46478328116/artifacts/15407395710)

A Chrome-ban a kezdőképernyőn mért JavaScript-heap 4.0 alatt 24,7–24,8 MB, 4.1 alatt 25,8–25,9 MB volt. Ez a böngésző JavaScript-heapje. Az időmérő 4.1-nél az első videóképet is megvárta, így a 4.0 és 4.1 indulási időszámai eltérő állapotot jelölnek. A középkategóriás fizikai Android-készüléken végzett profilozás továbbra is nyitott.

Az Android API 35 emulátoron az azonos tesztkulccsal készült 4.1 APK felültelepült a 4.0-ra. Újraindítás után a kilenc ellenőrzött beállítás és adatmező értéke egyezett, beleértve az aktív karaktert, a naplót, az XP-t, a kalandhaladást és a Ritmus-rekordot. Az APK csomagazonosítója `com.example.mennyiment.review`, az aláírás és a 16 KB-os ellenőrzés átment. Letiltott Wi-Fi és mobiladat mellett külön natív próba teljesítette a Ritmus, az Emlékminta és a Csillagfutam menetét. [Androidos bizonyítékcsomag](https://github.com/hunyakferenc-droid/mennyiment/actions/runs/46478328116/artifacts/15407391368)

A két emulátoros kezdőképernyő pillanatfelvétele 347 233 és 348 698 KiB PSS-t mutatott. Az ötkockás indulási minta játék közbeni képkockasebesség megítéléséhez kevés.
