import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reminder.dart';
import '../models/label.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import 'form_reminder_screen.dart';
import 'detail_reminder_screen.dart';
import 'label_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Reminder> _reminders = [];
  List<LabelModel> _labels = [];
  bool _isLoading = true;
  
  String _filterType = 'Semua'; // Hari Ini, Terjadwal, Semua, Aktif, Selesai
  int? _selectedLabelId;
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    NotificationService().requestPermissions();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; });
    try {
      final reminders = await ApiService.getReminders();
      final labels = await ApiService.getLabels();
      setState(() {
        _reminders = reminders;
        _labels = labels;
        _isLoading = false;
      });
    } catch (e) {
      setState(() { _isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data: $e')),
      );
    }
  }

  Color _hexToColor(String? hexString) {
    if (hexString == null || hexString.isEmpty) return const Color(0xFF007AFF);
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return const Color(0xFF007AFF);
    }
  }

  List<Reminder> _getFilteredReminders() {
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);

    return _reminders.where((r) {
      if (_selectedLabelId != null && r.labelId != _selectedLabelId) return false;

      if (_filterType == 'Hari Ini' && r.reminderDate != todayStr) return false;
      if (_filterType == 'Terjadwal' && r.reminderDate.isEmpty) return false;
      if (_filterType == 'Aktif' && r.isCompleted) return false;
      if (_filterType == 'Selesai' && !r.isCompleted) return false;

      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchTitle = r.title.toLowerCase().contains(query);
        final matchLoc = r.locationName?.toLowerCase().contains(query) ?? false;
        if (!matchTitle && !matchLoc) return false;
      }
      return true;
    }).toList();
  }

  int _getCount(String type) {
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    
    return _reminders.where((r) {
      if (type == 'Hari Ini') return r.reminderDate == todayStr;
      if (type == 'Terjadwal') return r.reminderDate.isNotEmpty;
      if (type == 'Aktif') return !r.isCompleted;
      if (type == 'Selesai') return r.isCompleted;
      return true; // Semua
    }).length;
  }

  int _getLabelCount(int labelId) {
    return _reminders.where((r) => r.labelId == labelId).length;
  }

  @override
  Widget build(BuildContext context) {
    final filteredReminders = _getFilteredReminders();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari Pengingat atau Lokasi...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    suffixIcon: _searchQuery.isNotEmpty 
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              setState(() { _searchQuery = ''; });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.grey[300],
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) {
                    setState(() { _searchQuery = val; });
                  },
                ),
              ),
            ),
            
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.2,
                ),
                delegate: SliverChildListDelegate([
                  _buildGridCard('Hari Ini', Icons.calendar_today, Colors.blue, _getCount('Hari Ini')),
                  _buildGridCard('Terjadwal', Icons.calendar_month, Colors.red, _getCount('Terjadwal')),
                  _buildGridCard('Semua', Icons.all_inbox, Colors.black, _getCount('Semua')),
                  _buildGridCard('Aktif', Icons.flag, Colors.orange, _getCount('Aktif')),
                  _buildGridCard('Selesai', Icons.check, Colors.grey, _getCount('Selesai')),
                ]),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
                child: Text(
                  'Daftar Saya',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: _labels.map((label) {
                      final isSelected = _selectedLabelId == label.id;
                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _hexToColor(label.color),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.list, color: Colors.white, size: 16),
                        ),
                        title: Text(
                          label.name,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: Text(
                          _getLabelCount(label.id).toString(),
                          style: TextStyle(color: Colors.grey[500], fontSize: 16),
                        ),
                        onTap: () {
                          setState(() {
                            if (_selectedLabelId == label.id) {
                              _selectedLabelId = null; // deselect
                            } else {
                              _selectedLabelId = label.id;
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedLabelId != null 
                          ? (_labels.firstWhere((l) => l.id == _selectedLabelId).name)
                          : _filterType,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _selectedLabelId != null 
                            ? _hexToColor(_labels.firstWhere((l) => l.id == _selectedLabelId).color)
                            : Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            _isLoading 
              ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
              : filteredReminders.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Center(
                          child: Text(
                            'Tidak ada pengingat',
                            style: TextStyle(color: Colors.grey[500], fontSize: 16),
                          ),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final reminder = filteredReminders[index];
                          final labelColor = _hexToColor(reminder.labelColor);
                          return ReminderCard(
                            reminder: reminder,
                            labelColor: labelColor,
                            onRefresh: _loadData,
                          );
                        },
                        childCount: filteredReminders.length,
                      ),
                    ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 80)), // Padding for bottom nav
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFFF2F2F7),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FormReminderScreen()),
                  );
                  if (result == true) { _loadData(); }
                },
                icon: const Icon(Icons.add_circle, size: 28),
                label: const Text('Pengingat Baru', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LabelScreen()),
                  );
                  _loadData();
                },
                child: const Text('Tambah Daftar', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridCard(String title, IconData icon, Color color, int count) {
    final isSelected = _filterType == title && _selectedLabelId == null;
    return InkWell(
      onTap: () {
        setState(() {
          _filterType = title;
          _selectedLabelId = null;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey[300] : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                Text(
                  count.toString(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReminderCard extends StatefulWidget {
  final Reminder reminder;
  final Color labelColor;
  final VoidCallback onRefresh;

  const ReminderCard({
    Key? key,
    required this.reminder,
    required this.labelColor,
    required this.onRefresh,
  }) : super(key: key);

  @override
  _ReminderCardState createState() => _ReminderCardState();
}

class _ReminderCardState extends State<ReminderCard> {
  String? weatherTemp;
  IconData? weatherIcon;
  bool fetchingWeather = false;

  @override
  void initState() {
    super.initState();
    if (widget.reminder.latitude != null && widget.reminder.longitude != null) {
      _fetchWeather();
    }
  }

  Future<void> _fetchWeather() async {
    setState(() { fetchingWeather = true; });
    try {
      final weather = await ApiService.getWeather(widget.reminder.latitude!, widget.reminder.longitude!);
      if (weather != null && mounted) {
        final temp = weather['temperature'] ?? 0.0;
        final code = weather['weather_code'] ?? 0;
        setState(() {
          weatherTemp = '${temp.toStringAsFixed(1)}Â°C';
          weatherIcon = _getWeatherIcon(code);
          fetchingWeather = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { fetchingWeather = false; });
    }
  }

  IconData _getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code >= 1 && code <= 3) return Icons.cloud_queue;
    if (code >= 45 && code <= 48) return Icons.cloud_queue;
    if (code >= 51 && code <= 55) return Icons.cloudy_snowing;
    if (code >= 61 && code <= 65) return Icons.cloud;
    if (code >= 80 && code <= 82) return Icons.thunderstorm;
    if (code >= 95 && code <= 99) return Icons.thunderstorm;
    return Icons.cloud;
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
    final reminder = widget.reminder;
    final priorityColor = _getPriorityColor(reminder.priority);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailReminderScreen(reminderId: reminder.id),
              ),
            );
            widget.onRefresh();
          },
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: Icon(
                    reminder.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: reminder.isCompleted ? const Color(0xFF34C759) : Colors.grey[400],
                    size: 28,
                  ),
                  onPressed: () async {
                    await ApiService.completeReminder(reminder.id);
                    widget.onRefresh();
                  },
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.title,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            decoration: reminder.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (reminder.note != null && reminder.note!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              reminder.note!,
                              style: TextStyle(color: Colors.grey[500], fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (reminder.reminderDate.isNotEmpty) ...[
                              Icon(Icons.calendar_today, color: priorityColor, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '${reminder.reminderDate} ${reminder.reminderTime}',
                                style: TextStyle(color: priorityColor, fontSize: 12),
                              ),
                              const SizedBox(width: 12),
                            ],
                            if (reminder.locationName != null && reminder.locationName!.isNotEmpty) ...[
                              Icon(Icons.location_on, color: Colors.grey[400], size: 14),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  reminder.locationName!,
                                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (reminder.latitude != null && reminder.longitude != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(weatherIcon ?? Icons.cloud, size: 16, color: Colors.blueGrey),
                              const SizedBox(width: 6),
                              Text(
                                fetchingWeather ? 'Memuat cuaca...' : (weatherTemp ?? 'Cuaca tdk tersedia'),
                                style: TextStyle(color: Colors.blueGrey, fontSize: 12, fontWeight: FontWeight.bold),
                              )
                            ],
                          )
                        ]
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
