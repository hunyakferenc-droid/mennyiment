import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/io_client.dart';
import 'package:mennyiment/data_restore.dart';
import 'package:mennyiment/menti_companion_backend.dart';
import 'package:mennyiment/menti_life_complete.dart';
import 'package:mennyiment/menti_life_dialogue.dart';
import 'package:mennyiment/savings_goals.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LoopbackHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Room progress survives reopen and each event can unlock an item once',
    () async {
      SharedPreferences.setMockInitialValues({'mennyiment_drinks_v1': '[]'});
      final start = DateTime(2026, 11, 30, 12);
      final first = await RoomProgress.change(
        (old) => old.toggle(RoomDecor.starLamp),
      );
      expect(first.decor[RoomSlot.cabinet], RoomDecor.starLamp);
      expect(first.available(RoomDecor.woodenTrain), isFalse);
      for (var day = 0; day < 8; day++) {
        final date = DateTime(start.year, start.month, start.day + day * 2);
        await RoomProgress.change((old) => old.complete(date));
        await RoomProgress.change((old) => old.complete(date));
      }
      await RoomProgress.change((old) => old.toggle(RoomDecor.woodenTrain));
      final data = await RoomProgress.read();
      expect(data.done.length, 8);
      expect(data.decor[RoomSlot.cabinet], RoomDecor.starLamp);
      expect(data.decor[RoomSlot.rug], RoomDecor.woodenTrain);
      validateRestoreValue(RoomProgress.key, data.encode());
      expect(
        (await SharedPreferences.getInstance()).getString(
          'mennyiment_drinks_v1',
        ),
        '[]',
      );
      expect(roomEvents.map((item) => item.hu).toSet(), hasLength(32));
      expect(roomEvents.map((item) => item.en).toSet(), hasLength(32));
    },
  );

  test(
    'A legacy savings goal keeps actual funds and round trips unknown fields',
    () {
      final raw = jsonEncode([
        {
          'id': 'holiday',
          'title': 'Holiday',
          'savedFt': 1750,
          'targetFt': 125000,
          'emoji': '🏖️',
          'future': {'keep': true},
        },
      ]);
      final goal = SavingsGoal.decode(raw).single;
      expect(goal.savedFt, 1750);
      expect(goal.deadline, isNull);
      final next = goal.withSavings(2000);
      final updated = jsonEncode([next.toJson()]);
      validateRestoreValue(savingsGoalsKey, updated);
      expect(SavingsGoal.decode(updated).single.toJson()['future'], {
        'keep': true,
      });
      expect(SavingsGoal.decode(updated).single.savedFt, 2000);
      expect(
        () => validateRestoreValue(
          savingsGoalsKey,
          jsonEncode([
            {...next.toJson(), 'deadline': '2026-02-30'},
          ]),
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'The companion backend honors consent and calls only the test contract',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final client = IOClient(_LoopbackHttpOverrides().createHttpClient(null));
      addTearDown(client.close);
      var calls = 0;
      server.listen((request) async {
        calls++;
        try {
          expect(request.method, 'POST');
          expect(request.uri.path, '/v1/companion/turns');
          expect(
            request.headers.value('authorization'),
            'Bearer local-test-session',
          );
          expect(jsonDecode(await utf8.decoder.bind(request).join()), {
            'v': 1,
            'language': 'en',
            'tone': 'calm',
            'text': 'An adventure',
          });
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              'v': 1,
              'text': 'Let’s visit the woods.',
              'action': 'woods',
            }),
          );
        } catch (_) {
          request.response.statusCode = 400;
        } finally {
          await request.response.close();
        }
      });
      final service = MentiCompanionBackend(
        origin: Uri.parse('http://127.0.0.1:${server.port}'),
        client: client,
        session: () async => 'local-test-session',
      );
      Future<CompanionReply?> turn(bool consent) => service.turn(
        consent: consent,
        text: ' An adventure ',
        language: 'en',
        tone: LifeTone.calm,
      );
      expect(await turn(false), isNull);
      expect(calls, 0);
      final reply = await turn(true);
      expect(reply?.action, CompanionAction.woods);
      expect(reply?.text, 'Let’s visit the woods.');
      expect(calls, 1);
      expect(
        () => MentiCompanionBackend(
          origin: Uri.parse('http://example.org'),
          client: client,
          session: () async => null,
        ),
        throwsArgumentError,
      );
    },
  );
}
