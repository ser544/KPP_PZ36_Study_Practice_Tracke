# Налаштування Supabase Storage для фото профілю

1. Зареєструйтесь на supabase.com та створіть проєкт (New project).
2. SQL Editor → New query → вставте вміст `docs/supabase_policies.sql` → Run.
   Скрипт створить публічний bucket `avatars` і політики доступу.
3. Project Settings → API (або API Keys): скопіюйте
   * **Project URL**, наприклад `https://abcdxyz.supabase.co`;
   * ключ **anon / public** (або **publishable**).
4. Відкрийте `lib/core/config/supabase_config.dart` і вставте значення
   замість `PASTE_PROJECT_URL_HERE` та `PASTE_ANON_KEY_HERE`.
5. Перезапустіть застосунок (hot restart не завжди підхоплює константи).

## Як це працює

* Файл відправляється REST-запитом (пакет `dio`):
  `POST {Project URL}/storage/v1/object/avatars/{uid}/{час}.jpg`
  із заголовками `apikey` та `Authorization`.
* Публічне посилання на файл:
  `{Project URL}/storage/v1/object/public/avatars/{uid}/{час}.jpg`.
  Воно записується у `photoURL` користувача Firebase Authentication.
* Старий файл після заміни фото видаляється запитом `DELETE`.

## Обмеження

Користувачі входять через Firebase, тому Supabase не знає, хто саме надсилає
файл. Політики дозволяють роботу з bucket `avatars` будь-кому, хто має ключ
anon. Для навчального застосунку це допустимо; для реального варто
поєднати Firebase з Supabase (custom JWT) або використати Firebase Storage.
