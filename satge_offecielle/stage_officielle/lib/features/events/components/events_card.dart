import 'package:est1/features/events/view/event_feed.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:est1/providers/event_service.dart';
import 'package:est1/features/events/view/event_details.dart';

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
      setState(() {
        if (response != 'Error') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Successfully registered to the event')),
          );
          widget.event['is_registered'] = true;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to register to the event')),
          );
        }
      });
    }
  }

  Future<void> _unregisterFromEvent(BuildContext context, int eventId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await eventService.unregisterFromEvent(token, eventId);

    if (mounted) {
      setState(() {
        if (response != 'Error') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Successfully unregistered from the event')),
          );
          widget.event['is_registered'] = false;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to unregister from the event')),
          );
        }
      });
    }
  }

  Future<void> _showConfirmationDialog(BuildContext context, String action, Function onConfirm) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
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

  bool isValidImageUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && uri.hasAbsolutePath && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  bool _isEventEnded(String endDate) {
    final eventEndDate = DateTime.tryParse(endDate);
    if (eventEndDate == null) {
      return false;
    }
    return DateTime.now().isAfter(eventEndDate);
  }

  void _giveFeedback(BuildContext context) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final etudiantId = prefs.getInt('userId') ?? 0; // Assuming you store etudiant_id in SharedPreferences

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FeedbackFormPage(
          eventId: widget.event['id'],
        ),
      ),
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
    String eventImage = widget.event['image'] ?? 'assets/images/logo.png';
    bool isRegistered = widget.event['is_registered'] ?? false;
    bool isEnded = _isEventEnded(endDate);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => EventDetailsPage(event: widget.event),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(0.0, 1.0);
              const end = Offset.zero;
              const curve = Curves.ease;

              var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
          ),
        );
      },
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: widget.event['id'],
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                child: isValidImageUrl(eventImage)
                    ? CachedNetworkImage(
                        imageUrl: eventImage,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) => Image.asset(
                          'assets/images/logo.png',
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        'assets/images/logo.png',
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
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
                      color: Colors.black87,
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
                      Expanded(
                        child: Text(
                          '$startDate - $endDate',
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 16, color: Colors.grey),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '$startTime - $endTime',
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.grey),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          location,
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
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
                          child: const Text('Unregister'),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white, backgroundColor: Colors.red,
                          ),
                        )
                      : ElevatedButton(
                          onPressed: () => _showConfirmationDialog(
                            context,
                            'Register',
                            () => _registerToEvent(context, widget.event['id']),
                          ),
                          child: const Text('Register'),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white, backgroundColor: Colors.green,
                          ),
                        ),
                  if (isRegistered && isEnded)
                    ElevatedButton(
                      onPressed: () => _giveFeedback(context),
                      child: const Text('Give Feedback'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white, backgroundColor: Colors.blue,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
