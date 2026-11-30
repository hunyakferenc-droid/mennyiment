# Hiányzó grafika és animáció

A jelenetekhez használd a meglévő tulajdonosi Menti referenciafájlt. Őrizd meg a narancssárga testet, az eredeti szemet és textúrát, a lila koronás sapkát, a cipő alakját, a körvonalat és a testarányt. A teljes megjelenés és a réteges szerkesztő külön forrásból dolgozik. Jelenet hátterébe ne süsd bele a karaktert, kelléket vagy szöveget. A név, felirat, mozgás és tapintható hotspot az alkalmazásban kerül rá.

**Közös Higgsfield beállítás**
“Preserve the exact attached Menti reference identity, orange body, original violet crown cap, original eye shapes and signature shoes, natural adult neon lounge art direction, soft dark violet key light and warm gold rim light, consistent perspective and clean silhouette. Keep fixed camera and framing unless specified. No new character, action text, logos, alcohol, face morphing, costume changes or extra limbs. Leave clean margins. Neutral hold at both ends.”
Kelléknél ezt használd kiegészítésként: “Isolated wearable asset aligned to the original front full-body reference, transparent background, no cast background shadow, matching edges and color grade.”

| Prioritás, állapot | Jelenetspecifikus prompt | Fájl és kimenet |
|---|---|---|
| P0, üdvözlés | “Camera fixed, eye contact, small head nod, relaxed wave, settle back to neutral.” | `identity-welcome.mp4`, 720×720, 24 fps, 4 s |
| P0, gondolkodás | “Brief glance up and off camera, hand beneath chin, one eyebrow rises then release.” | `identity-think.mp4`, 720×720, 24 fps, 4 s |
| P0, támogatás | “Slow breath, small open-hand invitation at waist height, relaxed shoulders.” | `identity-support.mp4`, 720×720, 24 fps, 4 s |
| P0, játék | “Three crisp neutral finger taps on invisible control, tiny accurate nod on last beat, front-facing body.” | `identity-play.mp4`, 720×720, 24 fps, 3 s |
| P0, ruhapróba | “Small 20-degree quarter-turn and return, feet fixed, original cap and proportions stay identical.” | `identity-fitting.mp4`, 720×720, 24 fps, 4 s |
| P1, öröm | “One small smile, lift eyebrows then relax, balanced heel-to-toe weight shift.” | `identity-joy.mp4`, 720×720, 24 fps, 3 s |
| P1, nevetés | “Short restrained chuckle, shoulders move twice, calm closed-mouth smile at end.” | `identity-laugh.mp4`, 720×720, 24 fps, 3 s |
| P1, fáradtság | “Slow single blink, subtly lowered shoulders, look towards the sofa, keep outline stable.” | `identity-tired.mp4`, 720×720, 24 fps, 4 s |
| P1, meglepetés | “Eyes open naturally, slight step back within fixed frame, look settles in two beats.” | `identity-surprise.mp4`, 720×720, 24 fps, 3 s |
| P1, ünneplés | “Small raised fist and proud step, gold rim pulse once, no confetti crossing eyes.” | `identity-congrats.mp4`, 720×720, 24 fps, 4 s |
| P1, sport | “Controlled shoulder mobility exercise, two slow reaches, neutral posture at end.” | `identity-sport.mp4`, 720×720, 24 fps, 5 s |
| P1, pihenés | “Seated posture with a slow breath, shaded lounge, camera does not move.” | `identity-rest.mp4`, 720×720, 24 fps, 5 s |
| P0, nadrág és cipő | “Separate lower garment and separate footwear pairs, align to original waist and shoe anchors, exact front-plane stance, hidden overlaps under outfit.” | `pants-street-v01.png`, `pants-lounge-v01.png`, `shoes-neon-v01.png`, `shoes-gold-v01.png`, 1024×1024, PNG RGBA |
| P1, klub és stúdió háttér | “Adult lounge with violet crown-shaped practical light and gold tracks, open wall and clear center stage. Studio variant has a mirror behind and an empty dressing stage.” | `club.webp`, `studio.webp`, 1440×1920, sRGB, külön előtér és háttér réteg |

Minden videóhoz adj át azonos nevű, 720×720 WebP nyitóképet, kivágatlan mastert és a ruhához használt jóváhagyott referencia azonosítóját. Mobilra a H.264, yuv420p, fast-start MP4 egy könnyen ellenőrizhető szállítási formátum. Ne égess zenét a klipbe. A teljes karakter-, környezet- és kellékcsomag méretei a [4.1.1 média útmutatójában](../menti-life-complete/media-brief-hu.md) vannak.

Beépítési sorrend: futtasd a technikai auditot, nézd meg az állókép és animáció közti vágást, ellenőrizd az első/utolsó képkockát, a magyar/angol felirat terét és a csökkentett mozgás útvonalát. Környezetet az Én menü Média előnézetében helyben lehet kipróbálni. A végleges csomagoláshoz használd a 4.1.1 médiaimportálót, pontos slot-azonosítóval és SHA-256-tal. Animációnál rögzítsd az állapotkódot, a szükséges képkivágást, a jogi referenciát és a tulajdonosi döntést a katalógus mellett. A nyolc meglévő REVIEW-klipre a [4.1.1 klipjelentés](../menti-life-complete/klip-jelentes-hu.md) vonatkozik. A fenti forrásgrafikák gyártási briefek.
