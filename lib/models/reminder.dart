class Reminder {
  final int id;
  final int userId;
  final int? labelId;
  final int? repeatTypeId;
  final String title;
  final String? note;
  final String? url;
  final String reminderDate;
  final String reminderTime;
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final String? priority;
  final int? reminderBefore;
  final String? color;
  final bool isCompleted;
  final bool isArchived;
  final String? labelName;
  final String? labelColor;
  final String? repeatTypeName;

  Reminder({
    required this.id,
    required this.userId,
    this.labelId,
    this.repeatTypeId,
    required this.title,
    this.note,
    this.url,
    required this.reminderDate,
    required this.reminderTime,
    this.locationName,
    this.latitude,
    this.longitude,
    this.priority,
    this.reminderBefore,
    this.color,
    required this.isCompleted,
    required this.isArchived,
    this.labelName,
    this.labelColor,
    this.repeatTypeName,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 1,
      labelId: json['label_id'],
      repeatTypeId: json['repeat_type_id'],
      title: json['title'] ?? '',
      note: json['note'],
      url: json['url'],
      reminderDate: json['reminder_date'] ?? '',
      reminderTime: json['reminder_time'] ?? '',
      locationName: json['location_name'],
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      priority: json['priority'],
      reminderBefore: json['reminder_before'],
      color: json['color'],
      isCompleted: json['is_completed'] == true || json['is_completed'] == 1,
      isArchived: json['is_archived'] == true || json['is_archived'] == 1,
      labelName: json['label_name'],
      labelColor: json['label_color'],
      repeatTypeName: json['repeat_type_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'label_id': labelId,
      'repeat_type_id': repeatTypeId,
      'title': title,
      'note': note,
      'url': url,
      'reminder_date': reminderDate,
      'reminder_time': reminderTime,
      'location_name': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'priority': priority,
      'reminder_before': reminderBefore,
      'color': color,
      'is_completed': isCompleted,
      'is_archived': isArchived,
    };
  }
}
