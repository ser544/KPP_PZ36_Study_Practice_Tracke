import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/config/supabase_config.dart';
import 'storage_failure.dart';

/// Where profile photos are stored.
abstract interface class AvatarStorage {
  /// Uploads the photo of the user and returns its public HTTPS link.
  /// [onProgress] receives a value from 0 to 1 while the file is sent.
  Future<String> upload({
    required String userId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    void Function(double progress)? onProgress,
  });

  /// Deletes a photo by its public link. Links that do not belong to this
  /// storage (for example ready-made avatars) are ignored.
  Future<void> delete(String publicUrl);
}

/// [AvatarStorage] on top of the REST API of Supabase Storage.
///
/// Files are sent with the `dio` package:
/// `POST {url}/storage/v1/object/{bucket}/{path}`.
class SupabaseAvatarStorage implements AvatarStorage {
  SupabaseAvatarStorage({
    Dio? dio,
    String url = SupabaseConfig.url,
    String anonKey = SupabaseConfig.anonKey,
    String bucket = SupabaseConfig.avatarsBucket,
  }) : _dio = dio ?? Dio(),
       _baseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url,
       _anonKey = anonKey,
       _bucket = bucket;

  final Dio _dio;
  final String _baseUrl;
  final String _anonKey;
  final String _bucket;

  bool get _isConfigured =>
      SupabaseConfig.isFilled(_baseUrl) && SupabaseConfig.isFilled(_anonKey);

  String get _publicPrefix => '$_baseUrl/storage/v1/object/public/$_bucket/';

  Map<String, String> get _authHeaders => {
    'apikey': _anonKey,
    // Old-style keys are JWTs and are sent as a bearer token as well.
    if (_anonKey.startsWith('eyJ')) 'Authorization': 'Bearer $_anonKey',
  };

  void _requireConfigured() {
    if (!_isConfigured) {
      throw const StorageFailure(
        'Сховище файлів не налаштоване. Вкажіть адресу й ключ Supabase '
        'у файлі supabase_config.dart.',
      );
    }
  }

  @override
  Future<String> upload({
    required String userId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    void Function(double progress)? onProgress,
  }) async {
    _requireConfigured();

    // A new name for every upload: the browser never shows an old picture
    // from its cache.
    final extension = switch (contentType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}.$extension';

    try {
      await _dio.post<dynamic>(
        '$_baseUrl/storage/v1/object/$_bucket/$path',
        data: bytes,
        options: Options(
          contentType: contentType,
          headers: {..._authHeaders, 'x-upsert': 'true'},
        ),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      );
    } on DioException catch (error) {
      throw StorageFailure(_messageFor(error));
    }

    return '$_publicPrefix$path';
  }

  @override
  Future<void> delete(String publicUrl) async {
    if (!_isConfigured || !publicUrl.startsWith(_publicPrefix)) return;

    final path = publicUrl.substring(_publicPrefix.length);
    try {
      await _dio.delete<dynamic>(
        '$_baseUrl/storage/v1/object/$_bucket/$path',
        options: Options(headers: _authHeaders),
      );
    } on DioException catch (error) {
      throw StorageFailure(_messageFor(error));
    }
  }

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Немає підключення до інтернету. Спробуйте пізніше.';
      default:
        break;
    }

    switch (error.response?.statusCode) {
      case 400:
      case 401:
      case 403:
        return 'Сховище відхилило файл. Перевірте ключ і політики доступу '
            'до bucket у Supabase.';
      case 404:
        return 'Bucket не знайдено. Перевірте його назву в Supabase.';
      case 413:
        return 'Файл завеликий для сховища.';
      default:
        return 'Не вдалося завантажити фото. Спробуйте ще раз.';
    }
  }
}
