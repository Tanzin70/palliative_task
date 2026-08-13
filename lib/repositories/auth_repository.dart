import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthRepository {
  Future<UserModel> login(String email, String password) async {
    final response = await ApiService.post('/login', {
      'email': email,
      'password': password,
    });
    final token = response['token'] as String;
    final user = UserModel.fromJson(response, token);
    await StorageService.saveToken(token);
    return user;
  }

  Future<String?> checkAutoLogin() async {
    return await StorageService.getToken();
  }

  Future<void> logout() async {
    await StorageService.clearToken();
  }
}
