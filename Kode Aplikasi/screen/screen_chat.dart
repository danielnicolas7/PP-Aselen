import 'package:Aselen/screen/screen_setting.dart';
import 'package:Aselen/screen/screen_home.dart';
import 'package:Aselen/tools/theme.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatScreen extends StatefulWidget {
  static const String id = 'chat_screen';

  final String username;
  final String bpm;
  final String temperature;
  final String breath;
  final String co2;
  final String condition;

  const ChatScreen({
    super.key,
    required this.username,
    required this.bpm,
    required this.temperature,
    required this.breath,
    required this.co2,
    required this.condition,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  bool _isLoading = false;

  /// Determines the current position of the device.
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get current position
      final Position position = await _determinePosition();
      final String googleMapsUrl =
          'https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}';

      const String phoneNumber = '6282134234193';
      final String message =
          'Halo, saya butuh bantuan medis untuk pengguna: ${widget.username}.\n'
          'Data terakhir: BPM: ${widget.bpm}, Suhu: ${widget.temperature}, Napas: ${widget.breath}, CO2: ${widget.co2}.\n'
          'Kondisi: ${widget.condition}.\n'
          'Lokasi: $googleMapsUrl';

      final Uri whatsappUrl = Uri.parse(
        'https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}',
      );

      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Tidak dapat membuka WhatsApp. Pastikan sudah terinstall.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal mendapatkan lokasi: $e')));
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: darkBackgroundColor,
        title: Text(
          'Chat',
          style: whiteTextStyle.copyWith(fontWeight: semiBold),
        ),
        automaticallyImplyLeading: false,
      ),
      backgroundColor: darkBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: 100,
                color: Colors.green.shade300,
              ),
              const SizedBox(height: 24),
              Text(
                'Konsultasi Medis Darurat',
                style: whiteTextStyle.copyWith(fontSize: 22, fontWeight: bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Anda akan diarahkan ke WhatsApp untuk memulai percakapan dengan tim medis. Data kesehatan dan lokasi terakhir Anda akan disertakan dalam pesan.',
                style: greyTextStyle.copyWith(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _isLoading ? null : () => _launchWhatsApp(context),
                child:
                    _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                          'Mulai Chat via WhatsApp',
                          style: whiteTextStyle.copyWith(
                            fontSize: 16,
                            fontWeight: semiBold,
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: darkBackgroundColor,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Setting'),
        ],
        currentIndex: 1, // Set index to 1 for Chat
        selectedItemColor: blueColor,
        unselectedItemColor: greyColor,
        onTap: (index) {
          if (index == 0) {
            // Correct way to go back to HomeScreen
            Navigator.pushNamed(context, HomeScreen.id);
          } else if (index == 2) {
            // Go to Settings
            Navigator.pushNamed(context, SettingScreen.id);
          }
        },
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
