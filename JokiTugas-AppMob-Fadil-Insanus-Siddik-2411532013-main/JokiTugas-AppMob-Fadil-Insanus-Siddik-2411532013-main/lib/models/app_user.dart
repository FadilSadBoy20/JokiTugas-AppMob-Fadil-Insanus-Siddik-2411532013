/// Pengguna Tugasin yang sedang masuk.
///
/// Model ini sengaja terpisah dari tipe `User` milik Firebase agar
/// halaman dan pengujian tidak bergantung langsung pada Firebase.
class AppUser {
  final String uid;
  final String email;
  final String? displayName;

  const AppUser({required this.uid, required this.email, this.displayName});

  /// Nama yang ditampilkan di profil: nama tampilan bila ada,
  /// jika tidak, bagian email sebelum tanda @.
  String get name {
    if (displayName != null && displayName!.trim().isNotEmpty) {
      return displayName!.trim();
    }
    return email.split('@').first;
  }
}
