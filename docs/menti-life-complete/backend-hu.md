# Menti helyi társ és backend-szerződés

A REVIEW a helyi párbeszédkatalógust használja. A szabad szöveg témát választ, a beszélgetés összefoglalója a megnyitott munkamenetből készül. A telepített rendszerhangot és a rögzített hangmintát külön vezérlő indítja.

A `MentiCompanionBackend` példányát az alkalmazás összeszerelő kódja adhatja a beszélgetőképernyőnek. A REVIEW és a normál indítás jelenleg helyi konfigurációt kap. A protokollt valódi loopback HTTP-kiszolgálóval ellenőrzi a tesztcsomag. A külön küldőgomb minden üzenetnél megkérdezi a felhasználót, hogy hozzájárul-e az elküldéshez.

A kliens `POST /v1/companion/turns` kérést küld saját HTTPS-kiszolgálóra. Teszteléshez a loopback-cím HTTP-vel használható. A JSON mezői `v`, `text`, `language` és `tone`. Az alkalmazásszintű munkamenet-token futásidőben kerül az Authorization fejlécbe. A szolgáltató API-kulcsát a backend kezeli. A kérés kiürített jogosultsággal, időkorlát, átirányítás vagy hibás válasz esetén helyi válaszon folytatódik. A napló, a teljes beszélgetés és a mentett emlékek a kliensen maradnak.

A válasz `v: 1` és `text` mezőt tartalmaz, opcionálisan `action: "arcade"` vagy `action: "woods"` értékkel. A felhasználó választással nyithatja meg a javasolt helyet. A kliens a válasz méretét korlátozza. Online engedélyezéshez szerverszintű rate limit, rövid élettartamú session, tartalmi szabályok, törlés és megőrzési feltételek szükségesek. [Költségmodell és adatkezelés](../menti-life-41/tars-hu.md)
