/// Largest profile photo that is accepted.
const int maxPhotoBytes = 5 * 1024 * 1024;

const Map<String, String> _contentTypeByExtension = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'webp': 'image/webp',
};

const Set<String> _allowedContentTypes = {
  'image/jpeg',
  'image/png',
  'image/webp',
};

/// Content type of an allowed image, or `null` for any other file.
///
/// The browser's [mimeType] is used when it is an allowed image type,
/// otherwise the type is taken from the extension of [fileName].
String? photoContentType(String fileName, {String? mimeType}) {
  if (mimeType != null && _allowedContentTypes.contains(mimeType)) {
    return mimeType;
  }
  final dot = fileName.lastIndexOf('.');
  if (dot == -1) return null;
  return _contentTypeByExtension[fileName.substring(dot + 1).toLowerCase()];
}

/// Message about a wrong file, or `null` when the photo can be uploaded.
String? validatePhoto({
  required String fileName,
  required int sizeBytes,
  String? mimeType,
}) {
  if (photoContentType(fileName, mimeType: mimeType) == null) {
    return 'Непідтримуваний формат файлу. Оберіть зображення JPG, PNG або WebP.';
  }
  if (sizeBytes <= 0) return 'Файл порожній. Оберіть інше зображення.';
  if (sizeBytes > maxPhotoBytes) {
    return 'Файл завеликий. Максимальний розмір фото — 5 МБ.';
  }
  return null;
}
