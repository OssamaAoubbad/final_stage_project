import 'package:est1/providers/appointment_service.dart';
import 'package:est1/providers/calendar_service.dart';
import 'package:est1/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppointmentPageConseiller extends StatefulWidget {
  const AppointmentPageConseiller({super.key});

  @override
  State<AppointmentPageConseiller> createState() =>
      _AppointmentPageConseillerState();
}

// Enum for appointment status
enum FilterStatus { upcoming, complete, cancel }

class _AppointmentPageConseillerState extends State<AppointmentPageConseiller> {
  FilterStatus status = FilterStatus.upcoming; // Initial status
  Alignment _alignment = Alignment.centerLeft;
  List<dynamic> schedules = [];

  @override
  void initState() {
    super.initState();
    getAppointments();
  }

  // Get appointments details
  Future<void> getAppointments() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final appointmentResponse =
        await AppointmentService().getAppointments(token);
    print(appointmentResponse);

    if (appointmentResponse != 'Error' &&
        appointmentResponse is Map<String, dynamic> &&
        appointmentResponse.containsKey('appointments')) {
      if (mounted) {
        setState(() {
          schedules = appointmentResponse['appointments'];
          print(schedules);
        });
      }
    } else {
      print("Error fetching appointments: $appointmentResponse");
    }
  }

  Future<void> confirmCancelAppointment(
      int appointmentId, String date, String time, int conseillerId) async {
    bool confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Cancellation'),
        content:
            const Text('Are you sure you want to cancel this appointment?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed) {
      await cancelAppointment(appointmentId, date, time, conseillerId);
    }
  }

  Future<void> cancelAppointment(
      int appointmentId, String date, String time, int conseillerId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final response = await AppointmentService().updateAppointment(
      appointmentId,
      token,
      status: 'cancel',
    );
    if (response) {
      final markAvailableResponse = await CalendarService()
          .updateReservation(token, conseillerId, date, time);
      if (markAvailableResponse) {
        getAppointments(); // Refresh the appointments list
      } else {
        print("Erreur lors de la mise à jour de la disponibilité de l'heure");
      }
    } else {
      print("Erreur lors de l'annulation du rendez-vous");
    }
  }

  Future<void> showRescheduleDialog(
      int appointmentId, String date, int conseillerId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text("You need to be logged in to reschedule an appointment.")));
      return;
    }

    final timeSlots =
        await CalendarService().fetchCalendarData(token, conseillerId);
    if (timeSlots != null && timeSlots[DateTime.parse(date)] != null) {
      Map<String, bool> daySlots = timeSlots[DateTime.parse(date)] ?? {};
      List<String> availableTimes = [];

      // Collect only available times
      daySlots.forEach((time, available) {
        if (!available) {
          availableTimes.add(time);
        }
      });

      if (availableTimes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No available times for this date.")));
        return;
      }

      // Get the current time of the appointment
      var currentAppointment =
          schedules.firstWhere((schedule) => schedule['id'] == appointmentId);
      String currentTime = currentAppointment['time'];

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Select a new time"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: availableTimes.map((time) {
                return ListTile(
                  title: Text(time),
                  onTap: () async {
                    // Make the current time available again
                    await CalendarService().updateReservation(
                      token,
                      conseillerId,
                      date,
                      currentTime,
                    );

                    // Update the appointment with the new time
                    final response =
                        await AppointmentService().updateAppointment(
                      appointmentId,
                      token,
                      date: date,
                      time: time,
                    );
                    if (response) {
                      // Reserve the new time slot
                      await CalendarService().updateReservation(
                        token,
                        conseillerId,
                        date,
                        time,
                      );
                      if (mounted) {
                        setState(() {
                          getAppointments(); // Refresh the appointments list
                        });
                      }
                      Navigator.of(context).pop(); // Close the dialog
                    } else {
                      print("Erreur lors de la reprogrammation du rendez-vous");
                    }
                  },
                );
              }).toList(),
            ),
          );
        },
      );
    } else {
      print("Pas d'heures disponibles pour cette date");
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No available times for this date.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> filteredSchedules = schedules.where((var schedule) {
      FilterStatus scheduleStatus;
      switch (schedule['status']) {
        case 'upcoming':
          scheduleStatus = FilterStatus.upcoming;
          break;
        case 'complete':
          scheduleStatus = FilterStatus.complete;
          break;
        case 'cancel':
          scheduleStatus = FilterStatus.cancel;
          break;
        default:
          return false;
      }
      return scheduleStatus == status;
    }).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: 20, top: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Appointment Schedule',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Config.spaceSmall,
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: FilterStatus.values.map((filterStatus) {
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              status = filterStatus;
                              switch (filterStatus) {
                                case FilterStatus.upcoming:
                                  _alignment = Alignment.centerLeft;
                                  break;
                                case FilterStatus.complete:
                                  _alignment = Alignment.center;
                                  break;
                                case FilterStatus.cancel:
                                  _alignment = Alignment.centerRight;
                                  break;
                              }
                            });
                          },
                          child: Center(
                            child: Text(filterStatus.name),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                AnimatedAlign(
                  alignment: _alignment,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: 100,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Config.primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        status.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Config.spaceSmall,
            Expanded(
              child: ListView.builder(
                itemCount: filteredSchedules.length,
                itemBuilder: ((context, index) {
                  var schedule = filteredSchedules[index];
                  var image = schedule['etudiant_profile'];
                  bool isLastElement = filteredSchedules.length + 1 == index;
                  return Card(
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(
                        color: Color.fromARGB(255, 205, 210, 208),
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    margin: !isLastElement
                        ? const EdgeInsets.only(bottom: 20)
                        : EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundImage:
                                    NetworkImage('http://192.168.28.116$image'),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    schedule['etudiant_name'],
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    schedule['etudiant_email'],
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          ScheduleCard(
                            date: schedule['date'],
                            day: schedule['day'],
                            time: schedule['time'],
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          if (schedule['status'] != 'cancel')
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                    ),
                                    onPressed: () => confirmCancelAppointment(
                                        schedule['id'],
                                        schedule['date'],
                                        schedule['time'],
                                        schedule['cons_id']),
                                    child: const Text(
                                      'Cancel',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 16),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 20,
                                ),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blueAccent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                    ),
                                    onPressed: () => showRescheduleDialog(
                                        schedule['id'],
                                        schedule['date'],
                                        schedule['cons_id']),
                                    child: const Text(
                                      'Reschedule',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    Key? key,
    required this.date,
    required this.day,
    required this.time,
  }) : super(key: key);
  final String date;
  final String day;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Color.fromARGB(255, 214, 134, 54),
        borderRadius: BorderRadius.circular(10),
      ),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          const Icon(
            Icons.calendar_today,
            color: Colors.black,
            size: 18,
          ),
          const SizedBox(
            width: 10,
          ),
          Expanded(
            child: Text(
              '$day, $date',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(
            width: 10,
          ),
          const Icon(
            Icons.access_alarm,
            color: Colors.black,
            size: 18,
          ),
          const SizedBox(
            width: 10,
          ),
          Text(
            time,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
