import 'package:est1/providers/appointment_service.dart';
import 'package:est1/providers/calendar_service.dart';
import 'package:est1/providers/event_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:est1/common/components/custom_appbar.dart';
import 'package:est1/providers/dio_provider.dart';
import 'package:est1/features/advisor/view/screen/success_booked.dart';

class BookingPage extends StatefulWidget {
  final int idConseiller;

  const BookingPage({super.key, required this.idConseiller});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final CalendarFormat _format = CalendarFormat.month;
  DateTime _focusDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  Map<DateTime, Map<String, bool>> _calendarData = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchCalendarData();
  }

  Future<void> fetchCalendarData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You need to be logged in to access the calendar.")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      _calendarData = await CalendarService().fetchCalendarData(token, widget.idConseiller);

      // Normalize the keys to ensure date consistency
      _calendarData = _calendarData.map((key, value) {
        return MapEntry(DateTime(key.year, key.month, key.day), value);
      });

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      print('Failed to fetch calendar data: $e');
    }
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
            color: isReserved == false ? Colors.blue : Colors.grey,  // blue if available, grey if reserved or not listed
            border: Border.all(color: isReserved == false ? Colors.blue : Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(5),
          alignment: Alignment.center,
          child: TextButton(
            onPressed: isReserved == false ? () => _bookAppointment(hour) : null,  // Disable button if not available
            child: Text(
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

  Future<void> _bookAppointment(String time) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You need to be logged in to book an appointment.")));
      return;
    }

    final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDay);
    final dayOfWeek = DateFormat('EEEE').format(_selectedDay);

    bool confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Booking'),
        content: Text('Do you want to book the appointment at $time on $formattedDate?'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Confirm')),
        ],
      ),
    );

    if (!confirmed) return;

    // First, update the backend to mark the slot as reserved
    bool result = await CalendarService().updateReservation(token, widget.idConseiller, formattedDate, time);

    if (result) {
      // Then, book the appointment
      bool appointmentResult = await AppointmentService().bookAppointment(formattedDate, dayOfWeek, time, widget.idConseiller, token);

      if (appointmentResult) {
        // Update the local state if booking is successful
        setState(() {
          _calendarData[_selectedDay]?[time] = true; // Mark the time slot as reserved
        });
        Get.to(() => const AppointmentBooked());
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to book the appointment, please try again.")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to reserve the time slot, please try again.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(appTitle: 'Book Appointment', icon: FaIcon(Icons.arrow_back_ios)),
      body: Column(
        children: [
          TableCalendar(
            focusedDay: _focusDay,
            firstDay: DateTime.utc(DateTime.now().year, DateTime.now().month, 1),
            lastDay: DateTime(DateTime.now().year + 1, 12, 31),
            calendarFormat: _format,
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusDay = focusedDay;
              });
              fetchCalendarData();
            },
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          ),
          Expanded(child: _isLoading ? const Center(child: CircularProgressIndicator()) : _buildTimeSlots()),
        ],
      ),
    );
  }
}
