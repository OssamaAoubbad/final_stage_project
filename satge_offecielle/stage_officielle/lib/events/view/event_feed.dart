import 'package:est1/providers/dio_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:est1/providers/event_service.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart'; // Import correct

class FeedbackFormPage extends StatefulWidget {
  final int eventId;

  const FeedbackFormPage({Key? key, required this.eventId}) : super(key: key);

  @override
  _FeedbackFormPageState createState() => _FeedbackFormPageState();
}

class _FeedbackFormPageState extends State<FeedbackFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();

  late EventService eventService;
  bool _isLoading = false; // To handle loading state
  double _rating = 0; // Initialize rating

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    eventService = Provider.of<EventService>(context, listen: false);
  }

  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true; // Show loading indicator
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final idUser = prefs.getInt('userId') ?? 0;
      final userData = await DioProvider()
          .getUser(token); // Assuming this is where you get user data
      final response = await eventService.submitFeedback(
        token,
        widget.eventId,
        idUser,
        _rating.toInt(), // Use double rating
        _feedbackController.text,
        userData['user']['name'], // Use user name from user data
      );

      if (response != 'Error') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Feedback submitted successfully')),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit feedback')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false; // Hide loading indicator
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Submit Feedback'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              RatingBar.builder(
                initialRating: _rating,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) => Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (rating) {
                  setState(() {
                    _rating = rating;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _feedbackController,
                decoration: const InputDecoration(labelText: 'Feedback'),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your feedback';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : _submitFeedback, // Disable button when loading
                child: _isLoading
                    ? CircularProgressIndicator(
                        color: Colors.white) // Show loading indicator in button
                    : const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
