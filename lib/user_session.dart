class UserSession {
  // Singleton pattern
  static final UserSession instance = UserSession._init();
  
  UserSession._init();

  Map<String, dynamic>? _currentUser;

  Map<String, dynamic>? get currentUser => _currentUser;

  void login(Map<String, dynamic> user) {
    _currentUser = user;
  }

  void logout() {
    _currentUser = null;
  }
}
