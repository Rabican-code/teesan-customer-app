import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/store.dart';

class ApiService {
  static Future<List<Store>> fetchStores() async {
    final response =
        await http.get(Uri.parse('http://localhost:8000/api/stores'));

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => Store.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load stores');
    }
  }
}
