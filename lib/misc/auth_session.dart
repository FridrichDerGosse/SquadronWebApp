import 'package:material_ui/material_ui.dart';

class _AuthSession extends ChangeNotifier
{
  String? token;
  String? username;

  bool get isLoggedIn => token != null && token!.isNotEmpty;

  void setToken(String newToken) {
    token = newToken;
    notifyListeners();
  }

  void setUsername(String newUsername) {
    username = newUsername;
    notifyListeners();
  }

  void clear() {
    token = null;
    username = null;
    notifyListeners();
  }
}


final AuthSession = _AuthSession();
