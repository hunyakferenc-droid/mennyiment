import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_life_stage.dart';

class LifeConstellations extends StatefulWidget {
  const LifeConstellations({super.key});

  @override
  State<LifeConstellations> createState() => _LifeConstellationsState();
}

class _LifeConstellationsState extends State<LifeConstellations> {
  final _seen = <int>{};
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final names = hu ? ['Hattyú', 'Lant', 'Sas'] : ['Cygnus', 'Lyra', 'Aquila'];
    final notes = hu
        ? [
            'A Hattyú szárnyait a Deneb vezeti. Keresd a kereszt alakú fénysort.',
            'A Vega a Lant legfényesebb csillaga. Sötétedés után könnyű észrevenni.',
            'A Sas legfényesebb csillaga az Altair. A Vegával és a Denebbel együtt a Nyári Háromszöget adja.',
          ]
        : [
            'Deneb lights up the swan. Look for its cross-shaped group of stars.',
            'Vega is Lyra’s brightest star. It is easy to spot after dark.',
            'Altair is the brightest star in the eagle. With Vega and Deneb it forms the Summer Triangle.',
          ];
    return Scaffold(
      appBar: AppBar(title: Text(hu ? 'A távcsőnél' : 'At the telescope')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: SizedBox(
                    height: 310,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const LifeArt(
                          'observatory',
                          alignment: Alignment.topCenter,
                        ),
                        const ColoredBox(color: Color(0x58111a47)),
                        for (final (i, point) in const [
                          Alignment(-.75, -.57),
                          Alignment(.08, -.78),
                          Alignment(.72, -.23),
                        ].indexed)
                          Align(
                            alignment: point,
                            child: IconButton.filledTonal(
                              tooltip: names[i],
                              icon: Icon(
                                _seen.contains(i)
                                    ? Icons.star
                                    : Icons.star_outline,
                              ),
                              onPressed: () => setState(() {
                                _selected = i;
                                _seen.add(i);
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _selected == null
                        ? (hu
                              ? 'Válassz egy csillagjelölőt.'
                              : 'Choose a star marker.')
                        : notes[_selected!],
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                Text(
                  hu
                      ? 'Felfedezve: ${_seen.length}/3'
                      : 'Discovered: ${_seen.length}/3',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
