import 'dart:io';
import 'dart:typed_data';

/// The drawn room of the practice mode.
List<Uint8List> practiceFrames({int count = 32}) => [
  for (var i = 0; i < count; i++)
    File('assets/practice/room_${'$i'.padLeft(2, '0')}.jpg').readAsBytesSync(),
];
