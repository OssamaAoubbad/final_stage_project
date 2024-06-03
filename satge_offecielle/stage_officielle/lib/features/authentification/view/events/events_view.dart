import 'package:est1/features/authentification/view/login/login_view.dart';
import 'package:est1/utils/helper/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  _EventsScreenState createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  final Map<DateTime, List<Event>> _events = {
    DateTime(2024, 5, 20): [
      Event(
        'Annual Tech Conference 2024',
        'Join industry leaders and tech enthusiasts for a three-day event filled with insightful keynotes, hands-on workshops, and networking opportunities. The conference will cover the latest trends in technology, including AI, machine learning, cybersecurity, and more. Don’t miss the chance to learn from top experts and connect with peers from around the world.',
        'assets/images/event1.jpeg',
        false,
      ),
    ],
    DateTime(2024, 5, 29): [
      Event(
        'Music Festival Summer Bash',
        'Experience the ultimate summer bash at our annual Music Festival! Enjoy live performances from top artists across various genres, including rock, pop, and EDM. With food trucks, art installations, and fun activities, this festival promises an unforgettable weekend for music lovers of all ages. Grab your tickets now and join us for a celebration of music, art, and community.',
        'assets/images/event2.jpeg',
        false,
      ),
    ],
  };

  List<Event> _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  void _showEventDetails(Event event) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25.0))),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8.0),
              event.isNetworkImage
                  ? Image.network(
                event.imageUrl,
                width: AppHelperFunctions.screenWidth() - 32,
                fit: BoxFit.cover,
              )
                  : Image.asset(
                event.imageUrl,
                width: AppHelperFunctions.screenWidth() - 32,
                fit: BoxFit.cover,
              ),
              SizedBox(height: 8.0),
              Text(AppHelperFunctions.truncateText(event.details, 50)),
              SizedBox(height: 16.0),
              Center(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.to(() => EventDetailsScreen(event: event));
                    },
                    child: Text('Explore Event'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome to Est Events'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.login),
            onPressed: () {
              Get.to(() => LoginScreen());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar(
            focusedDay: _focusedDay,
            firstDay: DateTime(2020),
            lastDay: DateTime(2030),
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay; // update `_focusedDay` here as well
              });

              final events = _getEventsForDay(selectedDay);
              if (events.isNotEmpty) {
                _showEventDetails(events.first);
              }
            },
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() {
                  _calendarFormat = format;
                });
              }
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                if (_events[DateTime(date.year, date.month, date.day)] != null) {
                  return Container(
                    margin: const EdgeInsets.all(4.0),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                  );
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }
}

class Event {
  final String title;
  final String details;
  final String imageUrl;
  final bool isNetworkImage;

  Event(this.title, this.details, this.imageUrl, this.isNetworkImage);
}

class EventDetailsScreen extends StatelessWidget {
  final Event event;

  const EventDetailsScreen({required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            event.isNetworkImage
                ? Image.network(
              event.imageUrl,
              width: AppHelperFunctions.screenWidth() - 32,
              fit: BoxFit.cover,
            )
                : Image.asset(
              event.imageUrl,
              width: AppHelperFunctions.screenWidth() - 32,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16.0),
            Text(event.details),
          ],
        ),
      ),
    );
  }
}