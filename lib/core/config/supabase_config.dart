/// Settings of the Supabase project that stores the profile photos.
///
/// WHERE TO TAKE THE VALUES: Supabase → your project → Project Settings →
/// API (or "API Keys"):
///   * [url]     — "Project URL", for example https://abcdxyz.supabase.co
///   * [anonKey] — the "anon" / "public" key (or the "publishable" key)
///
/// The anon key is meant to be used in client apps, so it is safe to keep it
/// here. What a visitor may do with it is limited by the storage policies
/// (see docs/supabase_policies.sql).
abstract final class SupabaseConfig {
  /// <<< PASTE the Project URL here (without a trailing slash).
  static const String url = 'https://dswqrstrwaykaklsxqnf.supabase.co';

  /// <<< PASTE the anon / publishable key here.
  static const String anonKey =
      'sb_publishable_lzm6obK9hotyE20XAp8--w_b_z_87W2';

  /// Name of the public bucket created in Supabase → Storage.
  static const String avatarsBucket = 'avatars';

  static bool isFilled(String value) =>
      value.isNotEmpty && !value.startsWith('PASTE_');
}
