class Constants {
  // Untuk HP Fisik (pakai IP komputer)
  static const String baseUrl = 'http://192.168.1.10:8000';

  // Untuk Emulator Android
  // static const String baseUrl = 'http://10.0.2.2:8000';

  // Untuk Web/Chrome
  // static const String baseUrl = 'http://localhost:8000';

  static const String apiUrl = '$baseUrl/api';

  static const String register = '$apiUrl/register';
  static const String login = '$apiUrl/login';
  static const String logout = '$apiUrl/logout';
  static const String profile = '$apiUrl/profile';
  static const String uploadFoto = '$apiUrl/upload-foto';

  static const String matakuliah = '$apiUrl/matakuliah';
  static const String materi = '$apiUrl/materi';
  static const String tugas = '$apiUrl/tugas';
  static const String catatan = '$apiUrl/catatan';

  static const String storageUrl = '$baseUrl/storage';
}
