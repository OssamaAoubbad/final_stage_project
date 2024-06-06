import 'dart:io';

import 'package:est1/features/authentification/view/login/login_view.dart';
import 'package:est1/utils/helper/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:est1/providers/dio_provider.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  _EventsScreenState createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  Map<DateTime, List<Event>> _events = {};

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token != null) {
      final dioProvider = Provider.of<DioProvider>(context, listen: false);
      var response = await dioProvider.getEvents(token);

      if (response is List) {
        setState(() {
          _events = _mapEvents(response);
          _isLoading = false;
        });
      } else {
        // handle error
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Map<DateTime, List<Event>> _mapEvents(List<dynamic> events) {
    Map<DateTime, List<Event>> mappedEvents = {};
    for (var event in events) {
      if (event['start_date'] != null && event['start_date'] is String) {
        try {
          DateTime eventDate = DateTime.parse(event['start_date']);
          if (mappedEvents[eventDate] == null) {
            mappedEvents[eventDate] = [];
          }
          mappedEvents[eventDate]!.add(Event(
            event['title'] ?? 'No Title',
            event['description'] ?? 'No Details',
            event['image'] ?? 'assets/images/logo.png',
            event['image']?.startsWith('http') ?? false,
          ));
        } catch (e) {
          print("Error parsing date for event: $event");
        }
      } else {
        print("Invalid date format or null date for event: $event");
      }
    }
    return mappedEvents;
  }

  List<Event> _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  void _showEventDetails(Event event) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25.0))),
      builder: (context) {
        return SingleChildScrollView(
          child: Container(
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
                if (event.hasValidImageUrl)
                  event.isNetworkImage
                      ? Image.network(
                          event.imageUrl,
                          width: MediaQuery.of(context).size.width - 32,
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          File(event.imageUrl),
                          width: MediaQuery.of(context).size.width - 32,
                          fit: BoxFit.cover,
                        )
                else
                  Image.asset(
                    'assets/images/logo.png', // Default image
                    width: MediaQuery.of(context).size.width - 32,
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
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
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

  bool get hasValidImageUrl {
    return imageUrl.isNotEmpty && (isNetworkImage || File(imageUrl).existsSync());
  }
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16.0),
              if (event.hasValidImageUrl)
                event.isNetworkImage
                    ? Image.network(
                        event.imageUrl,
                        width: MediaQuery.of(context).size.width - 32,
                        fit: BoxFit.cover,
                      )
                    : Image.file(
                        File(event.imageUrl),
                        width: MediaQuery.of(context).size.width - 32,
                        fit: BoxFit.cover,
                      )
              else
                Image.asset(
                  'assets/images/logo.png', // Default image
                  width: MediaQuery.of(context).size.width - 32,
                  fit: BoxFit.cover,
                ),
              const SizedBox(height: 16.0),
              Text(event.details),
            ],
          ),
        ),
      ),
    );
  }
}
