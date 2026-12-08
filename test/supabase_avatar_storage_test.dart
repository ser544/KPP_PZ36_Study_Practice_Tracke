import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/features/profile/data/avatar_storage.dart';
import 'package:practice_tracker/features/profile/data/storage_failure.dart';

/// Answers every request with a fixed status and remembers the last request.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter({this.status = 200});

  final int status;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      '{"Key":"avatars/ok"}',
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _url = 'https://demo.supabase.co';
const _key = 'eyJdemo';

SupabaseAvatarStorage _storage(_FakeAdapter adapter) {
  return SupabaseAvatarStorage(
    dio: Dio()..httpClientAdapter = adapter,
    url: _url,
    anonKey: _key,
    bucket: 'avatars',
  );
}

Uint8List _bytes() => Uint8List.fromList([1, 2, 3]);

void main() {
  group('SupabaseAvatarStorage.upload', () {
    test('sends the file with POST and returns the public link', () async {
      final adapter = _FakeAdapter();

      final link = await _storage(adapter).upload(
        userId: 'u1',
        bytes: _bytes(),
        fileName: 'me.png',
        contentType: 'image/png',
      );

      final request = adapter.last!;
      expect(request.method, 'POST');
      expect(
        request.uri.toString(),
        startsWith('$_url/storage/v1/object/avatars/u1/'),
      );
      expect(request.uri.toString(), endsWith('.png'));
      expect(request.contentType, 'image/png');
      expect(request.headers['apikey'], _key);
      expect(request.headers['Authorization'], 'Bearer $_key');

      expect(link, startsWith('$_url/storage/v1/object/public/avatars/u1/'));
      expect(link, endsWith('.png'));
    });

    test('does not send a bearer token for a non-JWT key', () async {
      final adapter = _FakeAdapter();
      final storage = SupabaseAvatarStorage(
        dio: Dio()..httpClientAdapter = adapter,
        url: _url,
        anonKey: 'sb_publishable_demo',
        bucket: 'avatars',
      );

      await storage.upload(
        userId: 'u1',
        bytes: _bytes(),
        fileName: 'me.jpg',
        contentType: 'image/jpeg',
      );

      expect(adapter.last!.headers['apikey'], 'sb_publishable_demo');
      expect(adapter.last!.headers.containsKey('Authorization'), isFalse);
    });

    test('turns a rejected request into a readable error', () async {
      final storage = _storage(_FakeAdapter(status: 403));

      await expectLater(
        storage.upload(
          userId: 'u1',
          bytes: _bytes(),
          fileName: 'me.png',
          contentType: 'image/png',
        ),
        throwsA(isA<StorageFailure>()),
      );
    });

    test('says so when the settings are not filled in', () async {
      final adapter = _FakeAdapter();
      final storage = SupabaseAvatarStorage(
        dio: Dio()..httpClientAdapter = adapter,
        url: 'PASTE_PROJECT_URL_HERE',
        anonKey: 'PASTE_ANON_KEY_HERE',
      );

      await expectLater(
        storage.upload(
          userId: 'u1',
          bytes: _bytes(),
          fileName: 'me.png',
          contentType: 'image/png',
        ),
        throwsA(isA<StorageFailure>()),
      );
      expect(adapter.last, isNull);
    });
  });

  group('SupabaseAvatarStorage.delete', () {
    test('deletes a file of its own bucket', () async {
      final adapter = _FakeAdapter();

      await _storage(adapter)
          .delete('$_url/storage/v1/object/public/avatars/u1/123.png');

      expect(adapter.last!.method, 'DELETE');
      expect(
        adapter.last!.uri.toString(),
        '$_url/storage/v1/object/avatars/u1/123.png',
      );
    });

    test('ignores links that are not from the storage', () async {
      final adapter = _FakeAdapter();

      await _storage(adapter).delete('https://api.dicebear.com/x.png');

      expect(adapter.last, isNull);
    });
  });
}
