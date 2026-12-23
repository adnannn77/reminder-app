class Checklist {
  final int id;
  final int reminderId;
  final String title;
  bool isChecked;
  final int sortOrder;

  Checklist({
    required this.id,
    required this.reminderId,
    required this.title,
    required this.isChecked,
    required this.sortOrder,
  });

  factory Checklist.fromJson(Map<String, dynamic> json) {
    return Checklist(
      id: json['id'] ?? 0,
      reminderId: json['reminder_id'] ?? 0,
      title: json['title'] ?? '',
      isChecked: json['is_checked'] == true || json['is_checked'] == 1,
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reminder_id': reminderId,
      'title': title,
      'is_checked': isChecked,
      'sort_order': sortOrder,
    };
  }
}
