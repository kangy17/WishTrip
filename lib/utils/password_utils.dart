import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

String _bytesToHex(Uint8List bytes) {
  final buffer = StringBuffer();
  for (final b in bytes) {
    buffer.write(b.toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

Uint8List _hexToBytes(String hex) {
  final result = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < hex.length; i += 2) {
    result[i ~/ 2] = int.parse(hex.substring(i, i + 2), radix: 16);
  }
  return result;
}

String generateSalt([int length = 16]) {
  final rnd = Random.secure();
  final bytes = List<int>.generate(length, (_) => rnd.nextInt(256));
  return _bytesToHex(Uint8List.fromList(bytes));
}

String pbkdf2Hex(String password, String saltHex, {int iterations = 100000, int dkLen = 32}) {
  final salt = _hexToBytes(saltHex);
  final passBytes = utf8.encode(password);
  final hLen = 32; 
  final blocks = (dkLen / hLen).ceil();
  final out = BytesBuilder();

  for (var blockIndex = 1; blockIndex <= blocks; blockIndex++) {
    final block = <int>[];
    block.addAll(salt);
    block.addAll([
      (blockIndex >> 24) & 0xff,
      (blockIndex >> 16) & 0xff,
      (blockIndex >> 8) & 0xff,
      blockIndex & 0xff,
    ]);

    Uint8List u = _hmacSha256(passBytes, Uint8List.fromList(block));
    final t = List<int>.from(u);

    for (var i = 1; i < iterations; i++) {
      u = _hmacSha256(passBytes, u);
      for (var j = 0; j < t.length; j++) t[j] ^= u[j];
    }

    out.add(Uint8List.fromList(t));
  }

  final derived = out.toBytes().sublist(0, dkLen);
  return _bytesToHex(Uint8List.fromList(derived));
}

Uint8List _hmacSha256(List<int> key, List<int> message) {
  final hmac = Hmac(sha256, key);
  final digest = hmac.convert(message);
  return Uint8List.fromList(digest.bytes);
}
