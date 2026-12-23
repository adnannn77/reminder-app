import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import '../models/reminder.dart';
import '../models/label.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class FormReminderScreen extends StatefulWidget {
  final Reminder? reminder;

  const FormReminderScreen({Key? key, this.reminder}) : super(key: key);

  @override
  _FormReminderScreenState createState() => _FormReminderScreenState();
}

class _FormReminderScreenState extends State<FormReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  List<LabelModel> _labels = [];
  int? _selectedLabelId;
  int _selectedRepeatTypeId = 1;
  String _selectedPriority = 'Sedang';

  double? _latitude;
  double? _longitude;
  bool _gettingLocation = false;

  String _weatherTemp = '';
  String _weatherDesc = '';
  bool _hasWeatherData = false;

  final List<String> _priorities = ['Rendah', 'Sedang', 'Tinggi'];
  final Map<int, String> _repeatTypes = {
    1: 'Tidak Berulang',
    2: 'Harian',
    3: 'Mingguan',
    4: 'Bulanan',
    5: 'Tahunan',
  };

  @override
  void initState() {
    super.initState();
    _loadLabels();
    if (widget.reminder != null) {
      final r = widget.reminder!;
      _titleController.text = r.title;
      _noteController.text = r.note ?? '';
      _locationController.text = r.locationName ?? '';
      _selectedDate = DateTime.parse(r.reminderDate);
      final timeParts = r.reminderTime.split(':');
      if (timeParts.length >= 2) {
        _selectedTime = TimeOfDay(
          hour: int.parse(timeParts[0]),
          minute: int.parse(timeParts[1]),
        );
      }
      _selectedLabelId = r.labelId;
      _selectedRepeatTypeId = r.repeatTypeId ?? 1;
      _selectedPriority = r.priority ?? 'Sedang';
      _latitude = r.latitude;
      _longitude = r.longitude;
      if (_latitude != null && _longitude != null) {
        _fetchWeather(_latitude!, _longitude!);
      }
    }
  }

  Future<void> _loadLabels() async {
    try {
      final labels = await ApiService.getLabels();
      setState(() { _labels = labels; });
    } catch (e) {
      print('Gagal memuat label: $e');
    }
  }

  Future<void> _searchLocation() async {
    final query = _locationController.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nama lokasi untuk dicari')),
      );
      return;
    }

    setState(() { _gettingLocation = true; });
    try {
      final result = await ApiService.searchLocation(query);
      if (result != null) {
        setState(() {
          _latitude = result['lat'];
          _longitude = result['lon'];
          _locationController.text = result['display_name'];
          _gettingLocation = false;
        });
        _fetchWeather(result['lat'], result['lon']);
      } else {
        setState(() { _gettingLocation = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lokasi tidak ditemukan')),
        );
      }
    } catch (e) {
      setState(() { _gettingLocation = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mencari lokasi: $e')),
      );
    }
  }

  Future<void> _fetchWeather(double lat, double lon) async {
    try {
      final weather = await ApiService.getWeather(lat, lon);
      if (weather != null) {
        final temp = weather['temperature'] ?? 0.0;
        final code = weather['weather_code'] ?? 0;
        setState(() {
          _weatherTemp = '${temp.toStringAsFixed(1)}Â°C';
          _weatherDesc = _getWeatherDescription(code);
          _hasWeatherData = true;
        });
      }
    } catch (e) {
      print('Gagal mengambil cuaca: $e');
    }
  }

  String _getWeatherDescription(int code) {
    if (code == 0) return 'Cerah';
    if (code >= 1 && code <= 3) return 'Cerah Berawan';
    if (code >= 45 && code <= 48) return 'Berkabut';
    if (code >= 51 && code <= 55) return 'Gerimis';
    if (code >= 61 && code <= 65) return 'Hujan';
    if (code >= 80 && code <= 82) return 'Hujan Lebat';
    if (code >= 95 && code <= 99) return 'Badai Guntur';
    return 'Berawan';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() { _selectedDate = picked; });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() { _selectedTime = picked; });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final formattedTime = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}:00';

    final data = {
      'user_id': 1,
      'title': _titleController.text.trim(),
      'note': _noteController.text.trim(),
      'reminder_date': formattedDate,
      'reminder_time': formattedTime,
      'location_name': _locationController.text.trim(),
      'latitude': _latitude,
      'longitude': _longitude,
      'priority': _selectedPriority,
      'label_id': _selectedLabelId,
      'repeat_type_id': _selectedRepeatTypeId,
    };

    bool success = false;
    if (widget.reminder != null) {
      success = await ApiService.updateReminder(widget.reminder!.id, data);
    } else {
      success = await ApiService.createReminder(data);
    }

    if (success) {
      try {
        final scheduledDateTime = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );
        
        final notifId = widget.reminder?.id ?? 
            DateTime.now().millisecondsSinceEpoch.remainder(100000);
        
        if (scheduledDateTime.isAfter(DateTime.now())) {
          await NotificationService().scheduleNotification(
            id: notifId,
            title: 'Pengingat: ${_titleController.text.trim()}',
            body: _noteController.text.trim().isNotEmpty 
                ? _noteController.text.trim() 
                : 'Waktunya untuk tugas ini!',
            scheduledDate: scheduledDateTime,
          );
          print('[FormReminder] Notification scheduled for: $scheduledDateTime');
        } else {
          print('[FormReminder] Scheduled time is in the past, skipping notification');
        }
      } catch (e) {
        print('[FormReminder] Gagal menjadwalkan notifikasi: $e');
      }

      if (mounted) Navigator.pop(context, true);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan pengingat')),
        );
      }
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[500]),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: Text(widget.reminder != null ? 'Edit Pengingat' : 'Tambah Pengingat'),
        backgroundColor: const Color(0xFFF2F2F7),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Colors.black87),
                decoration: _inputDecoration('Judul Pengingat'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _noteController,
                style: const TextStyle(color: Colors.black87),
                maxLines: 3,
                decoration: _inputDecoration('Catatan / Deskripsi'),
              ),
              const SizedBox(height: 16),

              Row(children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(DateFormat('dd MMM yyyy').format(_selectedDate),
                            style: const TextStyle(color: Colors.black87)),
                          Icon(Icons.calendar_month, color: Colors.grey[400]),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _selectTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_selectedTime.format(context),
                            style: const TextStyle(color: Colors.black87)),
                          Icon(Icons.access_time, color: Colors.grey[400]),
                        ],
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 16),

              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedPriority,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: Colors.black87),
                    decoration: _inputDecoration('Prioritas'),
                    items: _priorities.map((String priority) {
                      return DropdownMenuItem(value: priority, child: Text(priority));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() { _selectedPriority = val; });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedRepeatTypeId,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: Colors.black87),
                    decoration: _inputDecoration('Pengulangan'),
                    items: _repeatTypes.entries.map((entry) {
                      return DropdownMenuItem(value: entry.key, child: Text(entry.value));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() { _selectedRepeatTypeId = val; });
                    },
                  ),
                ),
              ]),
              const SizedBox(height: 16),

              DropdownButtonFormField<int?>(
                value: _selectedLabelId,
                dropdownColor: Colors.white,
                style: const TextStyle(color: Colors.black87),
                decoration: _inputDecoration('Kategori / Label'),
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('Tanpa Label')),
                  ..._labels.map((LabelModel label) {
                    return DropdownMenuItem<int?>(value: label.id, child: Text(label.name));
                  }).toList()
                ],
                onChanged: (val) { setState(() { _selectedLabelId = val; }); },
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _locationController,
                      style: const TextStyle(color: Colors.black87),
                      decoration: _inputDecoration('Cari Lokasi (misal: Bogor)'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _gettingLocation ? null : _searchLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007AFF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _gettingLocation 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.search),
                    ),
                  ),
                ],
              ),

              if (_hasWeatherData) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(children: [
                    const Icon(Icons.wb_cloudy_outlined, color: Color(0xFF007AFF), size: 28),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cuaca Lokasi Pengingat:',
                          style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                        const SizedBox(height: 4),
                        Text('$_weatherTemp, $_weatherDesc',
                          style: const TextStyle(
                            color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold,
                          )),
                      ],
                    )
                  ]),
                ),
              ],

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007AFF),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Simpan Pengingat',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
