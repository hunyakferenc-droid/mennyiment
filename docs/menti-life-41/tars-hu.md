# Menti helyi társa

A beszélgetésnek öt, választható stílusa és 200 magyar–angol mondatpárja van. A szöveges bevitel helyben témát választ. A rövid összefoglaló az adott munkamenet témáit és utolsó beírt mondatokat adja vissza. A beszélgetés szövege memóriában marad, és törölhető vagy kilépéssel eldobható. A kedvelt megszólítás, kedvenc játék, személyes cél, korábbi tevékenység és saját feljegyzés kifejezett mentés után tárolódik. A kommunikációs stílus külön beállításként marad elérhető. Az emlékezet kikapcsolása és mentése törli ezeket. Az export és visszaállítás a meglévő JSON-szerződésbe illeszkedik.

A platform felolvasószolgáltatása Androidon a telepített, hálózatot nem igénylő TTS-hangokat és Chrome-on a helyiként jelölt Web Speech-hangokat keresi. A beszéd kérésre indul, a felület elhagyásakor leáll. A hangszín és az elérhető nyelvek függnek a telepített platformhangoktól.

## Későbbi szerveres szolgáltatás

A készülék kifejezett hozzájárulás után egy hitelesített Menti-backendet hívhat. A szerver tárolja a választott szolgáltató kulcsát és korlátozza a forgalmat. A szerverhez a kérdés és a felhasználó által jóváhagyott, a válaszhoz szükséges rövid kontextus kerülhet. A napló és a mentett emlékek alapból helyben maradnak. Online előzményekhez külön megőrzést, megtekintést, törlést és visszavonható hozzájárulást kell biztosítani. Sikertelen híváskor elérhető marad a helyi témaválasztás.

Szolgáltatói jelölt lehet az OpenAI, az Azure-hostolt modell, vagy saját üzemeltetésű modell. A költségmodell a havi engedélyezett kérésekből, a kérésenkénti be- és kimeneti tokenekből, valamint az egységárból és a szerver költségéből áll. Például 10 000 beszélgetési forduló 600 be- és 120 kimeneti token mellett havi 6 millió bemeneti és 1,2 millió kimeneti tokent jelent. Hang esetén külön számolandó a beszédpercek költsége. A REVIEW-ban a kiszolgálói AI- és hangszolgáltatás költsége nulla.

Online mód előtt szükséges a korosztályi elérhetőség, a diagnózist és veszélyes tanácsot kerülő válaszszabályok, az adatfeldolgozói feltételek és a tényleges szolgáltatói egységár ellenőrzése.

A tervezett `POST /v1/companion/turns` végpont bemenete egy egyszer használható kérésazonosító, a nyelv, a kiválasztott stílus és a felhasználó által elküldött üzenet. Az opcionális kontextusmező minden adatát az adott kérés előtt jelölje ki a felhasználó. A kliens strukturált választ kap szöveggel és választható alkalmazáson belüli művelettel. Csak a kliens által ismert játék- és kalandművelet jelenhet meg, külön felhasználói koppintás után. A backend kérésenkénti méret-, idő- és tokenkorlátot alkalmaz, a naplóiba kérésazonosító, hibakód és használati számláló kerül. A felhasználói előzmények opcionális tárolásához külön törlési végpont és rövid megőrzési idő tartozik. Kapcsolati hiba esetén a kliens visszakapcsolhat a helyi párbeszédszolgáltatásra.

Ha az egységár bemeneti millió tokenenként 0,60 USD, kimeneti millió tokenenként 2,40 USD, a fenti volumen modellköltsége havi 6,48 USD. A példa feltételezett egységárakkal számol. Ehhez jön a szerver, a forgalom, az opcionális tárolás és a külön engedélyezett hang. A szolgáltatói ajánlat és a használati korlát a bekapcsolás előtt rögzítendő.
