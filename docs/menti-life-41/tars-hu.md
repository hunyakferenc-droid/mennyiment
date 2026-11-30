# Menti helyi társa

A beszélgetésnek öt, választható stílusa és 200 magyar–angol mondatpárja van. A szöveges bevitel helyben témát választ. A rövid összefoglaló az adott munkamenet témáit és utolsó beírt mondatokat adja vissza. A beszélgetés szövege memóriában marad, és törölhető vagy kilépéssel eldobható. A kedvelt megszólítás, kedvenc játék, személyes cél, korábbi tevékenység és saját feljegyzés kifejezett mentés után tárolódik. A kommunikációs stílus külön beállításként marad elérhető. Az emlékezet kikapcsolása és mentése törli ezeket. Az export és visszaállítás a meglévő JSON-szerződésbe illeszkedik.

A platform felolvasószolgáltatása Androidon a telepített, hálózatot nem igénylő TTS-hangokat és Chrome-on a helyiként jelölt Web Speech-hangokat keresi. A beszéd kérésre indul, a felület elhagyásakor leáll. A hangszín és az elérhető nyelvek függnek a telepített platformhangoktól.

## Későbbi szerveres szolgáltatás

A készülék kifejezett hozzájárulás után egy hitelesített Menti-backendet hívhat. A szerver tárolja a választott szolgáltató kulcsát és korlátozza a forgalmat. A szerverhez a kérdés és a felhasználó által jóváhagyott, a válaszhoz szükséges rövid kontextus kerülhet. A napló és a mentett emlékek alapból helyben maradnak. Online előzményekhez külön megőrzést, megtekintést, törlést és visszavonható hozzájárulást kell biztosítani. Sikertelen híváskor elérhető marad a helyi témaválasztás.

Szolgáltatói jelölt lehet az OpenAI, az Azure-hostolt modell, vagy saját üzemeltetésű modell. A költségmodell a havi engedélyezett kérésekből, a kérésenkénti be- és kimeneti tokenekből, valamint az egységárból és a szerver költségéből áll. Például 10 000 beszélgetési forduló 600 be- és 120 kimeneti token mellett havi 6 millió bemeneti és 1,2 millió kimeneti tokent jelent. Hang esetén külön számolandó a beszédpercek költsége. A REVIEW-ban a kiszolgálói AI- és hangszolgáltatás költsége nulla.

Online mód előtt szükséges a korosztályi elérhetőség, a diagnózist és veszélyes tanácsot kerülő válaszszabályok, az adatfeldolgozói feltételek és a tényleges szolgáltatói egységár ellenőrzése.
