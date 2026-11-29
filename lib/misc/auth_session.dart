class AuthSession
{
  static String? token;
  static String? username;

  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  static void setToken(String newToken) {
    token = newToken;
  }

  static void setUsername(String newUsername) {
    username = newUsername;
  }

  static void clear() {
    token = null;
  }
}
