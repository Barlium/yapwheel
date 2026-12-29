import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/audio/wav.dart';
import '../core/ports/stores.dart';
import '../core/protocol/protocol_constants.dart';

@immutable
class Sound {
  const Sound({required this.id, required this.name, required this.length});

  final String id;
  final String name;
  final Duration length;

  Sound renamed(String name) => Sound(id: id, name: name, length: length);

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'ms': length.inMilliseconds,
  };

  /// Null when the entry is damaged.
  static Sound? fromJson(Object? json) => switch (json) {
    {'id': final String id, 'name': final String name, 'ms': final int ms}
        when _validId.hasMatch(id) && name.isNotEmpty && ms > 0 =>
      Sound(
        id: id,
        name: name,
        length: Duration(milliseconds: ms),
      ),
    _ => null,
  };

  static final _validId = RegExp(r'^\d+$');
}

/// The user's own sounds. Changing them throws a [StorageException] when the
/// device refuses, and then leaves the list as it was.
class SoundRepository extends ValueNotifier<List<Sound>> {
  SoundRepository(this._store) : super(const []);

  final SoundStore _store;

  /// Damaged entries are left out, the others stay usable.
  Future<void> load() async {
    final text = await _store.readIndex();
    if (text == null) return;
    try {
      final json = jsonDecode(text);
      value = [
        if (json is List<Object?>)
          for (final entry in json) ?Sound.fromJson(entry),
      ];
    } on FormatException {
      value = const [];
    }
  }

  Future<Sound> add(String name, Uint8List pcm) async {
    final used = value.map((sound) => int.parse(sound.id));
    final id = used.fold(0, (max, id) => id > max ? id : max) + 1;
    final sound = Sound(
      id: '$id',
      name: name,
      length: Duration(
        milliseconds: pcm.length * 500 ~/ AudioFormat.sampleRate,
      ),
    );
    await _store.write(sound.id, writeWav(pcm));
    await _save([...value, sound]);
    return sound;
  }

  Future<void> rename(Sound sound, String name) => _save([
    for (final other in value)
      other.id == sound.id ? other.renamed(name) : other,
  ]);

  Future<void> delete(Sound sound) async {
    await _save([
      for (final other in value)
        if (other.id != sound.id) other,
    ]);
    await _store.delete(sound.id);
  }

  /// The samples to play. Throws a [WavException] when the file is damaged.
  Future<Uint8List> samples(Sound sound) async =>
      readOwnWav(await _store.read(sound.id));

  Future<void> _save(List<Sound> next) async {
    await _store.writeIndex(
      jsonEncode([for (final sound in next) sound.toJson()]),
    );
    value = next;
  }
}
