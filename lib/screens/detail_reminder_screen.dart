import 'package:flutter/material.dart';
import '../models/reminder.dart';
import '../models/checklist.dart';
import '../services/api_service.dart';
import 'form_reminder_screen.dart';

class DetailReminderScreen extends StatefulWidget {
  final int reminderId;

  const DetailReminderScreen({Key? key, required this.reminderId}) : super(key: key);

  @override
  _DetailReminderScreenState createState() => _DetailReminderScreenState();
}

class _DetailReminderScreenState extends State<DetailReminderScreen> {
  Reminder? _reminder;
  List<Checklist> _checklists = [];
  bool _isLoading = true;
  bool _dataChanged = false;
  final _checklistController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() { _isLoading = true; });
    try {
      final reminder = await ApiService.getReminderById(widget.reminderId);
      final allChecklists = await ApiService.getChecklists();
      final filteredChecklists = allChecklists.where((c) => c.reminderId == widget.reminderId).toList();
      setState(() {
        _reminder = reminder;
        _checklists = filteredChecklists;
        _isLoading = false;
      });
    } catch (e) {
      setState(() { _isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat detail: $e')),
      );
    }
  }

  Future<void> _addChecklist() async {
    final title = _checklistController.text.trim();
    if (title.isEmpty) return;
    try {
      final success = await ApiService.createChecklist(
        widget.reminderId, title, _checklists.length,
      );
      if (success) {
        _checklistController.clear();
        _loadDetail();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambah checklist: $e')),
      );
    }
  }

  Future<void> _toggleChecklist(Checklist checklist) async {
    try {
      final success = await ApiService.toggleChecklist(checklist.id, !checklist.isChecked);
      if (success) {
        setState(() { checklist.isChecked = !checklist.isChecked; });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah checklist: $e')),
      );
    }
  }

  Future<void> _deleteChecklist(int id) async {
    try {
      final success = await ApiService.deleteChecklist(id);
      if (success) { _loadDetail(); }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus checklist: $e')),
      );
    }
  }

  Future<void> _deleteReminder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Hapus Pengingat', style: TextStyle(color: Colors.black)),
        content: const Text('Apakah Anda yakin ingin menghapus pengingat ini?', style: TextStyle(color: Colors.black54)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF3B30)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        final success = await ApiService.deleteReminder(widget.reminderId);
        if (success) { Navigator.pop(context, true); }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: $e')),
        );
      }
    }
  }

  Color _getPriorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'tinggi': return const Color(0xFFFF3B30);
      case 'sedang': return const Color(0xFFFF9500);
      case 'rendah': return const Color(0xFF34C759);
      default: return const Color(0xFF007AFF);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF2F2F7),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF007AFF))),
      );
    }
    if (_reminder == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFF2F2F7),
        body: Center(child: Text('Pengingat tidak ditemukan', style: TextStyle(color: Colors.black54))),
      );
    }

    final reminder = _reminder!;
    final priorityColor = _getPriorityColor(reminder.priority);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _dataChanged);
        }
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2F2F7),
        foregroundColor: Colors.black,
        title: const Text('Detail Pengingat'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, _dataChanged),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FormReminderScreen(reminder: reminder),
                ),
              );
              if (result == true) {
                _dataChanged = true;
                _loadDetail();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFFF3B30)),
            onPressed: _deleteReminder,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: priorityColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Prioritas: ${reminder.priority ?? 'Sedang'}',
                style: TextStyle(
                  color: priorityColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              reminder.title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(children: [
                    Icon(Icons.calendar_today, color: Colors.grey[400], size: 20),
                    const SizedBox(width: 12),
                    Text(reminder.reminderDate, style: const TextStyle(color: Colors.black87, fontSize: 15)),
                  ]),
                  Divider(color: Colors.grey[200], height: 24),
                  Row(children: [
                    Icon(Icons.access_time, color: Colors.grey[400], size: 20),
                    const SizedBox(width: 12),
                    Text(reminder.reminderTime, style: const TextStyle(color: Colors.black87, fontSize: 15)),
                  ]),
                  if (reminder.locationName != null && reminder.locationName!.isNotEmpty) ...[
                    Divider(color: Colors.grey[200], height: 24),
                    Row(children: [
                      Icon(Icons.location_on_outlined, color: Colors.grey[400], size: 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text(reminder.locationName!, style: const TextStyle(color: Colors.black87, fontSize: 15))),
                    ]),
                  ],
                  if (reminder.repeatTypeName != null) ...[
                    Divider(color: Colors.grey[200], height: 24),
                    Row(children: [
                      Icon(Icons.repeat, color: Colors.grey[400], size: 20),
                      const SizedBox(width: 12),
                      Text(reminder.repeatTypeName!, style: const TextStyle(color: Colors.black87, fontSize: 15)),
                    ]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (reminder.note != null && reminder.note!.isNotEmpty) ...[
              Text('Catatan', style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(reminder.note!, style: TextStyle(color: Colors.grey[700], fontSize: 15, height: 1.4)),
              ),
              const SizedBox(height: 20),
            ],

            const Text('Sub-Tugas (Checklist)', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                child: TextField(
                  controller: _checklistController,
                  style: const TextStyle(color: Colors.black87),
                  decoration: InputDecoration(
                    hintText: 'Tambah sub-tugas baru...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF007AFF)),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addChecklist,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007AFF),
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ]),
            const SizedBox(height: 16),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _checklists.length,
              itemBuilder: (context, index) {
                final item = _checklists[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: Checkbox(
                        activeColor: const Color(0xFF34C759),
                        value: item.isChecked,
                        onChanged: (val) => _toggleChecklist(item),
                      ),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          color: item.isChecked ? Colors.grey[400] : Colors.black87,
                          decoration: item.isChecked ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Color(0xFFFF3B30), size: 20),
                        onPressed: () => _deleteChecklist(item.id),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    ),
    );
  }
}
