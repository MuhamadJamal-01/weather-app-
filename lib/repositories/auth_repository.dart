abstract class IAuthRepository {
  Future<bool> login(String username, String password);
  Future<void> logout();
  Future<bool> isAuthenticated();
}

class AuthRepository implements IAuthRepository {
  @override
  Future<bool> login(String username, String password) async {
    // Simulate network request
    await Future.delayed(const Duration(seconds: 1));
    // Username is not required to be an email now. 
    // Just check if it's not empty and password has minimum length.
    if (username.isNotEmpty && password.length >= 6) {
      return true;
    }
    return false;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<bool> isAuthenticated() async {
    return false; // Default starting state
  }
}
