/// Explicit user-selected prompts. This contract does not take journal data.
enum CompanionPrompt { greet, touch, pause, discover, encourage, celebrate }

abstract interface class MentiCompanion {
  String reply(
    CompanionPrompt prompt, {
    required String language,
    int turn = 0,
  });
}

class LocalMentiCompanion implements MentiCompanion {
  const LocalMentiCompanion();

  @override
  String reply(
    CompanionPrompt prompt, {
    required String language,
    int turn = 0,
  }) {
    final hu = language == 'hu';
    return switch (prompt) {
      CompanionPrompt.greet =>
        hu
            ? 'Szia! Ma az erdő és a csillagok is várnak. Merre induljunk?'
            : 'Hi! The woods and the stars are waiting. Where shall we go?',
      CompanionPrompt.touch =>
        turn.isEven
            ? (hu
                  ? 'Jelen! A papucsom is készen áll.'
                  : 'Present! My slippers are ready too.')
            : (hu
                  ? 'Hopp! Azt hittem, a csengő volt.'
                  : 'Oh! I thought that was the doorbell.'),
      CompanionPrompt.pause =>
        hu
            ? 'Üljünk le egy percre. A csillagok se sietnek.'
            : 'Let’s sit a moment. The stars aren’t in a hurry either.',
      CompanionPrompt.discover =>
        hu
            ? 'Találtam egy nyomot! A térképen folytathatjuk.'
            : 'I found a trail! We can follow it on the map.',
      CompanionPrompt.encourage =>
        hu
            ? 'Egyetlen kis lépés is számít. Te választod a tempót.'
            : 'One small step counts. You set the pace.',
      CompanionPrompt.celebrate =>
        hu
            ? 'Megcsináltad! Ünnepi papucstánc következik.'
            : 'You did it! Time for my celebratory slipper dance.',
    };
  }
}
