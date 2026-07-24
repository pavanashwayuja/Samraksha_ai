import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart'; // Add this for better date formatting

void main() {
  runApp(const SamrakshaApp());
}

class SamrakshaApp extends StatelessWidget {
  const SamrakshaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Samraksha AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LatLng? currentPosition;
  bool isLoading = true;
  GoogleMapController? mapController;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => isLoading = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        _showPermissionDeniedDialog();
        return;
      }
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        currentPosition = LatLng(position.latitude, position.longitude);
        isLoading = false;
      });

      if (mapController != null && currentPosition != null) {
        mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(currentPosition!, 16),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showErrorDialog(e.toString());
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Permission Required"),
        content: const Text("Please enable location permissions in settings."),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  Future<void> _triggerSOS() async {
    if (currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location not available yet. Please wait...")),
      );
      return;
    }

    final String locationUrl =
        "https://www.google.com/maps?q=${currentPosition!.latitude},${currentPosition!.longitude}";

    // Professional SOS Message
    final String formattedTime = DateFormat('dd MMMM yyyy, hh:mm:ss a').format(DateTime.now());

    final String message = """
🚨 EMERGENCY SOS - SAMRAKSHA AI

I am currently in danger and require immediate assistance.

📍 My Live Location:
$locationUrl

🕒 Time: $formattedTime
📌 Coordinates: ${currentPosition!.latitude.toStringAsFixed(6)}, ${currentPosition!.longitude.toStringAsFixed(6)}

Please help immediately. This is a genuine distress signal.

Stay Safe.
Samraksha AI - Women's Safety App
""";

    // Confirmation Dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("🚨 Confirm SOS Alert"),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("This will send your live location to emergency contacts."),
            SizedBox(height: 12),
            Text("Are you sure you want to trigger the SOS?"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("YES, SEND SOS"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Share the message
    try {
      await Share.share(message, subject: "🚨 SOS Alert - Samraksha AI");
    } catch (e) {
      final Uri whatsappUrl = Uri.parse(
        "https://wa.me/?text=${Uri.encodeComponent(message)}",
      );
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please share the location manually.")),
        );
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("SOS Sent Successfully! Stay Safe."),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Samraksha AI"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _getCurrentLocation,
            tooltip: "Refresh Location",
          ),
        ],
      ),
      body: isLoading || currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: currentPosition!,
                zoom: 16,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId("user_location"),
                  position: currentPosition!,
                  infoWindow: const InfoWindow(title: "Your Location"),
                ),
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              onMapCreated: (GoogleMapController controller) {
                mapController = controller;
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red,
        icon: const Icon(Icons.warning_amber_rounded, size: 28),
        label: const Text("SOS", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        onPressed: _triggerSOS,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}