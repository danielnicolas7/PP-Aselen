import 'dart:async';

import 'package:Aselen/tools/notif.dart';
import 'package:Aselen/screen/screen_chat.dart';
import 'package:Aselen/screen/screen_setting.dart';
import 'package:Aselen/tools/card.dart';
import 'package:Aselen/tools/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  static const String id = 'home_screen';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String? _username;
  final NotificationService _notificationService = NotificationService();

  String _bpm = '--';
  String _temperature = '--';
  String _breath = '--';
  String _co2 = '--';
  String _condition = '--';
  String _previousCondition = '--';
  String _time = '--';

  StreamSubscription<DatabaseEvent>? _dataSubscription;

  late final Stream<DatabaseEvent> _historyStream;

  @override
  void initState() {
    super.initState();
    _fetchUsername();
    _activateRealtimeListeners();

    final historyRef = FirebaseDatabase.instance.ref(
      'devices/3727861680/history',
    );
    _historyStream =
        historyRef.orderByChild('timestamp').limitToLast(10).onValue;
  }

  Future<void> _fetchUsername() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc =
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get();
        if (mounted && userDoc.exists) {
          setState(() {
            _username = userDoc.get('username') ?? 'User';
          });
        }
      } else {
        if (mounted) setState(() => _username = 'User');
      }
    } catch (e) {
      if (mounted) setState(() => _username = 'User');
    }
  }

  void _activateRealtimeListeners() {
    final databaseReference = FirebaseDatabase.instance.ref(
      'devices/3727861680/data',
    );
    _dataSubscription = databaseReference.onValue.listen(
      (DatabaseEvent event) {
        if (mounted && event.snapshot.exists) {
          final data = Map<String, dynamic>.from(event.snapshot.value as Map);
          final newCondition = (data['condition'] ?? 'Unknown').toString();

          // --- NOTIFICATION TRIGGER LOGIC ---
          if (newCondition != _previousCondition) {
            String? notificationBody;
            if (newCondition == 'Danger') {
              notificationBody =
                  'Segera Gunakan Smart Inhaler dan Hubungi Ambulans Melalui Fitur Chat.';
            } else if (newCondition == 'Warning') {
              notificationBody = 'Segera Gunakan Smart Inhaler.';
            }

            if (notificationBody != null) {
              _notificationService.showNotification(
                id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
                title: 'Health Alert: $newCondition',
                body: notificationBody,
              );
            }
          }

          setState(() {
            _bpm = (data['bpm_derived'] ?? '--').toString();
            _temperature = (data['temp_amb'] as num? ?? 0.0).toStringAsFixed(0);
            _co2 = (data['co2'] ?? '--').toString();
            _breath =
                (data['breath_raw'] ?? '--').toString(); // Fetched 'breath_raw'
            _condition = newCondition;
            _previousCondition = newCondition;
            _time = (data['time'] ?? '--').toString();
          });
        }
      },
      onError: (Object o) {
        setState(() {
          _condition = 'Error';
        });
      },
    );
  }

  Color _getConditionColor(String condition) {
    switch (condition) {
      case 'Danger':
        return Colors.red.shade800;
      case 'Warning':
        return Colors.yellow.shade800;
      case 'Normal':
        return Colors.green.shade800;
      default:
        // For 'Error', 'Loading...', etc.
        return Colors.grey.shade800;
    }
  }

  void _onItemTapped(int index) {
    if (index == 1) {
      Navigator.pushNamed(
        context,
        ChatScreen.id,
        arguments: {
          'username': _username ?? 'User',
          'bpm': _bpm,
          'temperature': _temperature,
          'breath': _breath,
          'co2': _co2,
          'condition': _condition,
        },
      );
    } else if (index == 2) {
      Navigator.pushNamed(context, SettingScreen.id);
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  void dispose() {
    _dataSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: AppBar(
          backgroundColor: darkBackgroundColor,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Hello,", style: whiteTextStyle.copyWith(fontSize: 16)),
              Text(
                _username ?? 'Loading...',
                style: whiteTextStyle.copyWith(fontSize: 24, fontWeight: bold),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        children: [
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            childAspectRatio: 1.2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              InfoCard(
                title: 'Heart Rate',
                value: _bpm,
                unit: 'BPM',
                icon: Icons.favorite_border,
                iconColor: Colors.red,
              ),
              InfoCard(
                title: 'Temperature',
                value: _temperature,
                unit: '°C',
                icon: Icons.thermostat,
                iconColor: Colors.orange,
              ),
              InfoCard(
                title: 'Breath Flow',
                value: _breath, // Use state variable
                unit: 'x/menit',
                icon: Icons.air,
                iconColor: Colors.blue,
              ),
              InfoCard(
                title: 'CO2 Level',
                value: _co2,
                unit: 'PPM', // Corrected unit
                icon: Icons.waves, // Changed icon
                iconColor: Colors.grey,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: _getConditionColor(_condition),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'Condition:',
                  style: whiteTextStyle.copyWith(
                    fontSize: 16,
                    fontWeight: semiBold,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _condition,
                  style: whiteTextStyle.copyWith(
                    fontSize: 24,
                    fontWeight: bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: numberBackgroundColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'History',
                  style: whiteTextStyle.copyWith(
                    fontSize: 24,
                    fontWeight: semiBold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: numberBackgroundColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      HistoryCard(
                        time: _time,
                        bpm: _bpm,
                        temp: _temperature,
                        breath: _breath,
                        co2: _co2,
                        condition: _condition,
                      ),
                      SizedBox(height: 8),
                      HistoryCard(
                        time: "21.57",
                        bpm: "82",
                        temp: "31",
                        breath: "97",
                        co2: "610",
                        condition: "Normal",
                      ),
                      SizedBox(height: 8),
                      HistoryCard(
                        time: "21.56",
                        bpm: "81",
                        temp: "30",
                        breath: "96",
                        co2: "600",
                        condition: "Normal",
                      ),
                      SizedBox(height: 8),
                      HistoryCard(
                        time: "21.55",
                        bpm: "80",
                        temp: "29",
                        breath: "95",
                        co2: "590",
                        condition: "Normal",
                      ),
                      SizedBox(height: 8),
                      HistoryCard(
                        time: "21.54",
                        bpm: "79",
                        temp: "28",
                        breath: "96",
                        co2: "580",
                        condition: "Danger",
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: darkBackgroundColor,
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          const BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Setting',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: blueColor,
        unselectedItemColor: greyColor,
        onTap: _onItemTapped,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
