import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/reminder.dart';
import '../models/label.dart';
import '../models/checklist.dart';
import 'device_service.dart';

class ApiService {
  static const String baseUrl = 'https://reminder-app-8q6m.vercel.app/api';


  static Future<List<Reminder>> getReminders() async {
    final deviceId = await DeviceService.getDeviceId();
    final response = await http.get(Uri.parse('$baseUrl/reminders/device/$deviceId'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == true) {
        final List<dynamic> data = json['data'];
        return data.map((item) => Reminder.fromJson(item)).toList();
      }
    }
    return [];
  }

  static Future<Reminder?> getReminderById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/reminders/$id'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == true) {
        return Reminder.fromJson(json['data']);
      }
    }
    return null;
  }

  static Future<bool> createReminder(Map<String, dynamic> data) async {
    final deviceId = await DeviceService.getDeviceId();
    data['device_id'] = deviceId;
    final response = await http.post(
      Uri.parse('$baseUrl/reminders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return response.statusCode == 201;
  }

  static Future<bool> updateReminder(int id, Map<String, dynamic> data) async {
    final deviceId = await DeviceService.getDeviceId();
    data['device_id'] = deviceId;
    final response = await http.put(
      Uri.parse('$baseUrl/reminders/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return response.statusCode == 200;
  }

  static Future<bool> deleteReminder(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/reminders/$id'));
    return response.statusCode == 200;
  }

  static Future<bool> completeReminder(int id) async {
    final response = await http.put(Uri.parse('$baseUrl/reminders/$id/complete'));
    return response.statusCode == 200;
  }

  static Future<bool> archiveReminder(int id) async {
    final response = await http.patch(Uri.parse('$baseUrl/reminders/$id/archive'));
    return response.statusCode == 200;
  }


  static Future<List<LabelModel>> getLabels() async {
    final deviceId = await DeviceService.getDeviceId();
    final response = await http.get(Uri.parse('$baseUrl/labels/device/$deviceId'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == true) {
        final List<dynamic> data = json['data'];
        return data.map((item) => LabelModel.fromJson(item)).toList();
      }
    }
    return [];
  }

  static Future<bool> createLabel(String name, String color) async {
    final deviceId = await DeviceService.getDeviceId();
    final response = await http.post(
      Uri.parse('$baseUrl/labels'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'color': color, 'device_id': deviceId}),
    );
    return response.statusCode == 201;
  }

  static Future<bool> updateLabel(int id, String name, String color) async {
    final response = await http.put(
      Uri.parse('$baseUrl/labels/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'color': color}),
    );
    return response.statusCode == 200;
  }

  static Future<bool> deleteLabel(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/labels/$id'));
    return response.statusCode == 200;
  }


  static Future<List<Checklist>> getChecklists() async {
    final response = await http.get(Uri.parse('$baseUrl/checklists'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == true) {
        final List<dynamic> data = json['data'];
        return data.map((item) => Checklist.fromJson(item)).toList();
      }
    }
    return [];
  }

  static Future<bool> createChecklist(int reminderId, String title, int sortOrder) async {
    final response = await http.post(
      Uri.parse('$baseUrl/checklists'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'reminder_id': reminderId,
        'title': title,
        'sort_order': sortOrder,
      }),
    );
    return response.statusCode == 201;
  }

  static Future<bool> toggleChecklist(int id, bool isChecked) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/checklists/$id/check'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'is_checked': isChecked}),
    );
    return response.statusCode == 200;
  }

  static Future<bool> deleteChecklist(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/checklists/$id'));
    return response.statusCode == 200;
  }


  static Future<Map<String, dynamic>?> searchLocation(String query) async {
    try {
      final response = await http.get(
        Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1'),
        headers: {'User-Agent': 'NudgeApp/1.0'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final location = data[0];
          return {
            'lat': double.parse(location['lat']),
            'lon': double.parse(location['lon']),
            'display_name': location['display_name'],
          };
        }
      }
    } catch (e) {
      print('Location search error: $e');
    }
    return null;
  }


  static Future<Map<String, dynamic>?> getWeather(double lat, double lon) async {
    final response = await http.get(Uri.parse('$baseUrl/external/weather?lat=$lat&lon=$lon'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == true) {
        return json['data'];
      }
    }
    return null;
  }
}
