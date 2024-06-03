import 'package:est1/providers/event_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EventCard extends StatefulWidget {
  final Map<String, dynamic> event;

  const EventCard({super.key, required this.event});

  @override
  _EventCardState createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  late EventService eventService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    eventService = Provider.of<EventService>(context, listen: false);
  }

  Future<void> _registerToEvent(BuildContext context, int eventId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await eventService.registerToEvent(token, eventId);

    if (mounted) {
      if (response != 'Error') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully registered to the event')),
        );
        setState(() {
          widget.event['is_registered'] = true;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to register to the event')),
        );
      }
    }
  }

  Future<void> _unregisterFromEvent(BuildContext context, int eventId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await eventService.unregisterFromEvent(token, eventId);

    if (mounted) {
      if (response != 'Error') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully unregistered from the event')),
        );
        setState(() {
          widget.event['is_registered'] = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to unregister from the event')),
        );
      }
    }
  }

  Future<void> _showConfirmationDialog(BuildContext context, String action, Function onConfirm) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('$action Confirmation'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to $action for this event?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Confirm'),
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String eventTitle = widget.event['title'] ?? 'No Title';
    String eventDescription = widget.event['description'] ?? 'No Description';
    String startDate = widget.event['start_date'] ?? 'No Start Date';
    String endDate = widget.event['end_date'] ?? 'No End Date';
    String startTime = widget.event['start_time'] ?? 'No Start Time';
    String endTime = widget.event['end_time'] ?? 'No End Time';
    String location = widget.event['location'] ?? 'No Location';
    String eventImage = widget.event['image'] ?? 'assets/images/logo.png'; // Image par défaut si aucune image n'est fournie

    bool isRegistered = widget.event['is_registered'] ?? false; // Suppose you have this info from the backend

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      elevation: 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Image.network(
              eventImage,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/logo.png',
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eventTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  eventDescription,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 5),
                    Text(
                      '$startDate - $endDate',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 5),
                    Text(
                      '$startTime - $endTime',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 5),
                    Text(
                      location,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                isRegistered
                    ? ElevatedButton(
                        onPressed: () => _showConfirmationDialog(
                          context,
                          'Unregister',
                          () => _unregisterFromEvent(context, widget.event['id']),
                        ),
                        child: const Text('Se désinscrire'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white, backgroundColor: Colors.red, // couleur du texte du bouton
                        ),
                      )
                    : ElevatedButton(
                        onPressed: () => _showConfirmationDialog(
                          context,
                          'Register',
                          () => _registerToEvent(context, widget.event['id']),
                        ),
                        child:  const Text('S\'inscrire'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white, backgroundColor: Colors.green, // couleur du texte du bouton
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
