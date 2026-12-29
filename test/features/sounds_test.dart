import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yapwheel/core/audio/pcm.dart';
import 'package:yapwheel/core/audio/wav.dart';
import 'package:yapwheel/core/ports/permission_gate.dart';
import 'package:yapwheel/core/ports/stores.dart';
import 'package:yapwheel/core/protocol/protocol_constants.dart';
import 'package:yapwheel/data/app_settings.dart';
import 'package:yapwheel/features/sounds/sounds_screen.dart';

import '../support/app_rig.dart';

void main() {
  Uint8List tone(double seconds) =>
      encodePcm16(List.filled((seconds * 11025).round(), 9000));

  Future<AppRig> open(
    WidgetTester tester, {
    bool connected = true,
    bool filled = true,
  }) async {
    final rig = AppRig(tester);
    if (filled) await fillSounds(rig);
    if (connected) await rig.connect();
    await rig.show(
      SoundsScreen(session: rig.session),
      size: const Size(390, 844),
    );
    return rig;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('N-05 empty: one sentence and both buttons', (tester) async {
    final rig = await open(tester, filled: false);
    expect(find.textContaining('Noch keine Sounds'), findsOneWidget);
    expect(find.text('Datei importieren'), findsOneWidget);
    expect(find.text('Neu aufnehmen'), findsOneWidget);
    await rig.close();
  });

  testWidgets('N-05 plays, counts down, ends by tapping again', (tester) async {
    final rig = await open(tester);
    await tap(tester, find.bySemanticsLabel('Hallo zusammen abspielen'));
    expect(find.text('Läuft, noch 2 s'), findsOneWidget);
    final count = rig.robot.audioPackets.length;
    expect(count, greaterThan(4));
    // Starting another one replaces it.
    await tap(tester, find.bySemanticsLabel('Fanfare abspielen'));
    expect(find.bySemanticsLabel('Hallo zusammen anhalten'), findsNothing);
    await tap(tester, find.bySemanticsLabel('Fanfare anhalten'));
    expect(find.text('3,2 s'), findsOneWidget);
    expect(rig.session.audio.controller.playing, isNull);
    await rig.close();
  });

  testWidgets('N-05 without the robot playing is off', (tester) async {
    final rig = await open(tester, connected: false);
    expect(find.textContaining('muss der Roboter verbunden'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Fanfare abspielen'));
    expect(rig.session.audio.controller.playing, isNull);
    await rig.close();
  });

  testWidgets('N-05 imports a file and names it nicely', (tester) async {
    final rig = await open(tester, filled: false);
    rig.gateways.offer('Guten_Morgen  du.WAV', writeWav(tone(1)));
    await tap(tester, find.text('Datei importieren'));
    expect(find.text('Guten Morgen du'), findsOneWidget);
    expect(find.text('1,0 s'), findsOneWidget);
    expect(rig.soundStore.files, hasLength(1));
    await rig.close();
  });

  testWidgets('N-05 import: cancelled, wrong, too big, no space', (
    tester,
  ) async {
    final rig = await open(tester, filled: false);
    final import = find.text('Datei importieren');
    await tap(tester, import);
    expect(rig.session.sounds.problem, isNull);

    rig.gateways.offer('song.wav', Uint8List.fromList('ID3xxxx'.codeUnits));
    await tap(tester, import);
    expect(find.textContaining('keine WAV-Datei'), findsOneWidget);

    rig.gateways.offer(
      'x.wav',
      Uint8List(0),
      size: SoundLimits.maxImportBytes + 1,
    );
    await tap(tester, import);
    expect(find.textContaining('Höchstens 50 MB'), findsOneWidget);

    rig.gateways.offer('x.wav', writeWav(tone(61)));
    await tap(tester, import);
    expect(find.textContaining('Höchstens 60 Sekunden'), findsOneWidget);

    rig.gateways.offer('x.wav', writeWav(tone(1)));
    rig.soundStore.failure = const StorageException(full: true);
    await tap(tester, import);
    expect(find.textContaining('Kein Speicherplatz'), findsOneWidget);
    expect(rig.session.sounds.sounds, isEmpty);

    rig.soundStore.failure = null;
    await tap(tester, import);
    expect(rig.session.sounds.sounds, hasLength(1));
    expect(rig.session.sounds.problem, isNull);
    await rig.close();
  });

  testWidgets('N-05 records, also without the robot', (tester) async {
    final rig = await open(tester, connected: false, filled: false);
    await tap(tester, find.text('Neu aufnehmen'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Aufnahme läuft, 2 s'), findsOneWidget);
    await tap(tester, find.text('Aufnahme beenden'));
    expect(find.text('Aufnahme 1'), findsOneWidget);
    final wav = rig.soundStore.files.values.single;
    expect(decodePcm16(readOwnWav(wav)).length, closeTo(2.3 * 11025, 400));

    await tester.tap(find.text('Neu aufnehmen'));
    await tester.pump(const Duration(milliseconds: 100));
    await tap(tester, find.text('Aufnahme beenden'));
    expect(find.textContaining('zu kurz'), findsOneWidget);
    await rig.close();
  });

  testWidgets('N-05 recording needs the microphone, the rest works', (
    tester,
  ) async {
    final rig = await open(tester);
    rig.gate
      ..state = PermissionResult.denied
      ..answer = PermissionResult.denied;
    await tap(tester, find.text('Neu aufnehmen'));
    expect(find.textContaining('bleibt auf diesem Gerät'), findsOneWidget);
    await tap(tester, find.text('Weiter'));
    expect(rig.session.sounds.recorder.isRecording, isFalse);
    await tap(tester, find.bySemanticsLabel('Fanfare abspielen'));
    expect(rig.session.sounds.playingId, isNotNull);
    await rig.close();
  });

  testWidgets('N-05 the background ends and keeps a recording', (tester) async {
    final rig = await open(tester, filled: false);
    await tap(tester, find.text('Neu aufnehmen'));
    await tester.pump(const Duration(seconds: 1));
    rig.session.appStateChanged(resumed: false, hidden: false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(rig.mic.isOpen, isFalse);
    expect(rig.session.sounds.sounds, hasLength(1));
    await rig.close();
  });

  testWidgets('N-05 renames and deletes after asking', (tester) async {
    final rig = await open(tester);
    await tap(tester, find.bySemanticsLabel('Fanfare bearbeiten'));
    await tester.enterText(find.byType(EditableText), '  ');
    await tap(tester, find.text('Speichern'));
    expect(find.text('Gib einen Namen ein.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), ' Tusch ');
    await tap(tester, find.text('Speichern'));
    expect(find.text('Tusch'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Tusch bearbeiten'));
    await tap(tester, find.text('Löschen'));
    expect(find.text('„Tusch“ löschen?'), findsOneWidget);
    await tap(tester, find.text('Abbrechen'));
    expect(find.text('Tusch'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Tusch bearbeiten'));
    await tap(tester, find.text('Löschen'));
    await tap(tester, find.text('Löschen'));
    expect(find.text('Tusch'), findsNothing);
    expect(rig.soundStore.files, hasLength(3));
    await rig.close();
  });

  testWidgets('the volume is saved in steps of 10', (tester) async {
    final rig = await open(tester);
    tester.semantics.increase(find.semantics.byLabel('Lautstärke'));
    await tester.pump();
    expect(rig.store.values['clipLevel'], 50);
    expect(find.text('50 %'), findsOneWidget);
    await rig.close();
  });

  testWidgets('damaged files and lists do no harm', (tester) async {
    final rig = await open(tester);
    rig.soundStore.files.clear();
    await tap(tester, find.bySemanticsLabel('Fanfare abspielen'));
    expect(find.textContaining('lässt sich nicht lesen'), findsOneWidget);
    for (final (index, count) in [
      ('{broken', 0),
      ('{"a": 1}', 0),
      (
        jsonEncode([
          {'id': '../../x', 'name': 'evil', 'ms': 5},
          {'id': '7', 'name': '', 'ms': 5},
          {'id': '8', 'name': 'good', 'ms': 1400},
          3,
        ]),
        1,
      ),
    ]) {
      rig.soundStore.index = index;
      await rig.session.sounds.load();
      expect(rig.session.sounds.sounds, hasLength(count), reason: index);
    }
    await rig.close();
  });

  for (final look in LookChoice.values) {
    testWidgets('fits everywhere at 200 %, ${look.name}', (tester) async {
      final rig = await open(tester);
      await rig.settings.update(rig.settings.value.copyWith(look: look));
      for (final locale in ['de', 'en']) {
        for (final size in const [
          Size(320, 568),
          Size(568, 320),
          Size(844, 390),
          Size(820, 1180),
        ]) {
          await rig.show(
            SoundsScreen(session: rig.session),
            size: size,
            textScale: 2,
            locale: Locale(locale),
          );
          if (hasRoomForWords(size)) {
            expect(brokenWords(tester), isEmpty, reason: '$locale $size');
          }
          expect(tester.takeException(), isNull, reason: '$locale $size');
        }
      }
      await rig.close();
    });
  }
}
