import 'package:est1/features/advisor/view/settings/modify_calednar.dart';
import 'package:est1/providers/calendar_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:dio/dio.dart';

class CalendarPage extends StatefulWidget {
  final int idConseiller;

  const CalendarPage({Key? key, required this.idConseiller}) : super(key: key);

  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  final DateTime _firstDay =
      DateTime.utc(DateTime.now().year, DateTime.now().month, 1);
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("You need to be logged in to view the calendar.")));
      return;
    }
    _token = token;
    removePastDays().then((_) {
      fetchCalendarData();
    });
  }

  Future<void> fetchCalendarData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("You need to be logged in to access the calendar.")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      _calendarData =
          await CalendarService().fetchCalendarData(token, widget.idConseiller);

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

  DateTime normalizeDateTime(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              bool? modified = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      ModifyCalendarPage(idConseiller: widget.idConseiller),
                ),
              );
              if (modified == true) {
                fetchCalendarData(); // Reload calendar if modifications were made
              }
            },
            
          ),
        ],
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
                      _selectedDay = normalizeDateTime(selectedDay);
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
    );
  }

  Widget _buildTimeSlots() {
    Map<String, bool> workingHours =
        _calendarData[normalizeDateTime(_selectedDay)] ?? {};
    final List<String> allHours = List.generate(24, (index) => "$index:00");

    return GridView.count(
      crossAxisCount: 4,
      padding: const EdgeInsets.all(20),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: allHours.map((hour) {
        bool? isReserved = workingHours[hour];
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(5),
            color: isReserved == false ? Colors.blue : Colors.red,
          ),
          padding: const EdgeInsets.all(10),
          alignment: Alignment.center,
          child: Text(
            hour,
            style: TextStyle(
                color: isReserved == true ? Colors.white : Colors.black),
          ),
        );
      }).toList(),
    );
  }

   Future<void> removePastDays() async {
    setState(() => _isLoading = true);
    try {
      bool success = await CalendarService().removePastDays(_token, widget.idConseiller);
      if (success) {
        // Remove past days from local _calendarData
        DateTime today = DateTime.now();
        _calendarData.removeWhere((date, _) => date.isBefore(today));
        setState(() => _isLoading = false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Failed to remove past days from the calendar.")));
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print('Failed to remove past days: $e');
    }
  }
}
