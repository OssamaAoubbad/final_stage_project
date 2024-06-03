import 'package:est1/providers/calendar_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class ModifyCalendarPage extends StatefulWidget {
  final int idConseiller;

  const ModifyCalendarPage({Key? key, required this.idConseiller}) : super(key: key);

  @override
  _ModifyCalendarPageState createState() => _ModifyCalendarPageState();
}

class _ModifyCalendarPageState extends State<ModifyCalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  final DateTime _firstDay = DateTime.utc(DateTime.now().year, DateTime.now().month, 1);
  final DateTime _lastDay = DateTime(DateTime.now().year, 12, 31);

  Map<DateTime, Map<String, bool>> _calendarData = {};
  bool _isLoading = false;
  late String _token;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("You need to be logged in to view the calendar.")));
      return;
    }
    _token = token;
    fetchCalendarData();
  }

  Future<void> fetchCalendarData() async {
    setState(() => _isLoading = true);
    try {
      _calendarData = await CalendarService().fetchCalendarData(_token, widget.idConseiller);
      // Normalize the keys to ensure date consistency
      _calendarData = _calendarData.map((key, value) {
        return MapEntry(DateTime(key.year, key.month, key.day), value);
      });
      print(_calendarData);
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      print('Failed to fetch calendar data: $e');
    }
  }

  Future<void> saveCalendarData() async {
    setState(() => _isLoading = true);
    try {
      bool success = await CalendarService().updateCalendarData(
        _token,
        widget.idConseiller,
        _selectedDay,
        _calendarData[_selectedDay]!,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Calendar updated successfully')));
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update calendar')));
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print('Failed to update calendar data: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update calendar: $e')));
    }
  }

  DateTime normalizeDateTime(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modify Calendar'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TableCalendar(
                  firstDay: _firstDay,
                  lastDay: _lastDay,
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    if (!mounted) return;
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  calendarFormat: CalendarFormat.month,
                ),
                Expanded(
                  child: _buildTimeSlots(),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: saveCalendarData,
        backgroundColor: Colors.green,
        child: const Icon(Icons.save),
      ),
    );
  }

 
     Widget _buildTimeSlots() {
    DateTime normalizedSelectedDay = DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day);
    Map<String, bool> workingHours = _calendarData[normalizedSelectedDay] ?? {};
    print('Working Hours for $_selectedDay: $workingHours');  // Debugging line

    final List<Widget> slots = [];
    for (var i = 0; i < 24; i++) {
      String hour = '$i:00';
      bool? isReserved = workingHours[hour];

      slots.add(
          Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(5),
            color: isReserved == false ? Colors.blue : Colors.red,
          ),
          padding: const EdgeInsets.all(5),
          alignment: Alignment.center,
          child: TextButton(
onPressed: () {
              setState(() {
                workingHours[hour] = !(isReserved == true);
                _calendarData[_selectedDay] = workingHours;
              });
            },            child: Text(
              hour,
              style: TextStyle(color: isReserved == false ? Colors.white : Colors.black),
            ),
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 4,
      padding: const EdgeInsets.all(20),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: slots,
    );
  }
  }

