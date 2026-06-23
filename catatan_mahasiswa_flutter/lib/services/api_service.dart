import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ============ AUTH ============
  static Future<Map<String, dynamic>> register(
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse(Constants.register),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> login(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse(Constants.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<void> logout() async {
    final headers = await _getHeaders();
    await http.post(Uri.parse(Constants.logout), headers: headers);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(Constants.profile),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // ============ UPDATE PROFILE ============
  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse(Constants.profile),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  // ============ UPLOAD FOTO ============
  static Future<Map<String, dynamic>> uploadFoto(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    var request = http.MultipartRequest(
      'POST',
      Uri.parse(Constants.uploadFoto),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('foto', path));

    var response = await request.send();
    var responseData = await response.stream.toBytes();
    var responseString = String.fromCharCodes(responseData);

    return jsonDecode(responseString);
  }

  // ============ MATAKULIAH ============
  static Future<List<dynamic>> getMatakuliah() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(Constants.matakuliah),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createMatakuliah(
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse(Constants.matakuliah),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateMatakuliah(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('${Constants.matakuliah}/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteMatakuliah(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('${Constants.matakuliah}/$id'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // ============ MATERI ============
  static Future<List<dynamic>> getMateri() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(Constants.materi),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createMateri(
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse(Constants.materi),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateMateri(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('${Constants.materi}/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteMateri(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('${Constants.materi}/$id'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // ============ MATERI DENGAN PDF ============
  static Future<Map<String, dynamic>> createMateriWithPdf(
    Map<String, dynamic> data,
    String? pdfPath,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    var request = http.MultipartRequest('POST', Uri.parse(Constants.materi));

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['matakuliah_id'] = data['matakuliah_id'].toString();
    request.fields['judul_materi'] = data['judul_materi'];
    request.fields['catatan'] = data['catatan'];

    if (pdfPath != null && pdfPath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('file_pdf', pdfPath));
    }

    var response = await request.send();
    var responseData = await response.stream.toBytes();
    var responseString = String.fromCharCodes(responseData);

    return jsonDecode(responseString);
  }

  static Future<Map<String, dynamic>> updateMateriWithPdf(
    int id,
    Map<String, dynamic> data,
    String? pdfPath,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${Constants.materi}/$id'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    if (data.containsKey('judul_materi')) {
      request.fields['judul_materi'] = data['judul_materi'];
    }
    if (data.containsKey('catatan')) {
      request.fields['catatan'] = data['catatan'];
    }
    if (data.containsKey('matakuliah_id')) {
      request.fields['matakuliah_id'] = data['matakuliah_id'].toString();
    }

    if (pdfPath != null && pdfPath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('file_pdf', pdfPath));
    }

    var response = await request.send();
    var responseData = await response.stream.toBytes();
    var responseString = String.fromCharCodes(responseData);

    return jsonDecode(responseString);
  }

  // ============ TUGAS ============
  static Future<List<dynamic>> getTugas() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(Constants.tugas),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createTugas(
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse(Constants.tugas),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateTugas(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('${Constants.tugas}/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteTugas(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('${Constants.tugas}/$id'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // ============ CATATAN ============
  static Future<List<dynamic>> getCatatan() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse(Constants.catatan),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createCatatan(
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse(Constants.catatan),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateCatatan(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('${Constants.catatan}/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteCatatan(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('${Constants.catatan}/$id'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }
}
