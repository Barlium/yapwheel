import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

Uint8List fromHex(String hex) => Uint8List.fromList([
  for (var i = 0; i < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
]);

String toHex(List<int> bytes) =>
    bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

/// Data written by the Python original, see docs/TESTING.md.
List<T> loadFixture<T>(String name) => (jsonDecode(
  File('test/fixtures/$name.json').readAsStringSync(),
) as List<Object?>).cast<T>();
