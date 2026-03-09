import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/services/firebase_messaging.service.dart';
import 'package:vnb_ban_hang/core/services/device_token_api.service.dart';
import 'package:vnb_ban_hang/core/data/network/network_api_services.dart';

/// Example screen showing Firebase Messaging Service usage
class FirebaseMessagingExampleScreen extends StatefulWidget {
  const FirebaseMessagingExampleScreen({Key? key}) : super(key: key);

  @override
  State<FirebaseMessagingExampleScreen> createState() =>
      _FirebaseMessagingExampleScreenState();
}

class _FirebaseMessagingExampleScreenState
    extends State<FirebaseMessagingExampleScreen> {
  String? _deviceToken;
  Map<String, dynamic>? _serviceStatus;
  late DeviceTokenApiService _deviceTokenService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _deviceTokenService = DeviceTokenApiService(NetworkApiServices());
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get device token
      final token = await FirebaseMessagingService.getDeviceToken();

      // Get service status
      final status = FirebaseMessagingService.getServiceStatus();

      setState(() {
        _deviceToken = token;
        _serviceStatus = status;
      });
    } catch (e) {
      print('Error loading data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _subscribeToTopic() async {
    try {
      await FirebaseMessagingService.subscribeToTopic('promotions');
      _showSnackBar('Subscribed to promotions topic');
    } catch (e) {
      _showSnackBar('Error subscribing to topic: $e');
    }
  }

  Future<void> _unsubscribeFromTopic() async {
    try {
      await FirebaseMessagingService.unsubscribeFromTopic('promotions');
      _showSnackBar('Unsubscribed from promotions topic');
    } catch (e) {
      _showSnackBar('Error unsubscribing from topic: $e');
    }
  }

  Future<void> _testNotification() async {
    if (_deviceToken == null) {
      _showSnackBar('Device token not available');
      return;
    }

    try {
      await _deviceTokenService.testPushNotification(
        deviceToken: _deviceToken!,
        title: 'Test Notification',
        body: 'This is a test notification from the app',
        data: {'screen': 'test', 'timestamp': DateTime.now().toIso8601String()},
      );
      _showSnackBar('Test notification sent');
    } catch (e) {
      _showSnackBar('Error sending test notification: $e');
    }
  }

  Future<void> _updateNotificationPreferences() async {
    if (_deviceToken == null) {
      _showSnackBar('Device token not available');
      return;
    }

    try {
      await _deviceTokenService.updateNotificationPreferences(
        deviceToken: _deviceToken!,
        notificationsEnabled: true,
        preferences: {
          'order_updates': true,
          'promotions': true,
          'new_products': false,
        },
      );
      _showSnackBar('Notification preferences updated');
    } catch (e) {
      _showSnackBar('Error updating preferences: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Messaging Example'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service Status Section
                  _buildSectionTitle('Service Status'),
                  _buildServiceStatusCard(),
                  const SizedBox(height: 24),

                  // Device Token Section
                  _buildSectionTitle('Device Token'),
                  _buildDeviceTokenCard(),
                  const SizedBox(height: 24),

                  // Actions Section
                  _buildSectionTitle('Actions'),
                  _buildActionsSection(),
                  const SizedBox(height: 24),

                  // Topic Subscription Section
                  _buildSectionTitle('Topic Subscription'),
                  _buildTopicSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildServiceStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_serviceStatus != null) ...[
              _buildStatusItem('Initialized', _serviceStatus!['initialized']),
              _buildStatusItem(
                'Messaging Available',
                _serviceStatus!['messaging_available'],
              ),
              _buildStatusItem(
                'Notifications Enabled',
                _serviceStatus!['notifications_enabled'],
              ),
              _buildStatusItem(
                'Local Notifications',
                _serviceStatus!['local_notifications_available'],
              ),
              _buildStatusItem(
                'API Service Available',
                _serviceStatus!['api_service_available'],
              ),
            ] else
              const Text('Service status not available'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(String label, bool? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Icon(
            value == true ? Icons.check_circle : Icons.cancel,
            color: value == true ? Colors.green : Colors.red,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceTokenCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_deviceToken != null) ...[
              const Text(
                'Device Token:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  _deviceToken!,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ] else
              const Text('Device token not available'),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _testNotification,
            icon: const Icon(Icons.notifications),
            label: const Text('Send Test Notification'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _updateNotificationPreferences,
            icon: const Icon(Icons.settings),
            label: const Text('Update Preferences'),
          ),
        ),
      ],
    );
  }

  Widget _buildTopicSection() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _subscribeToTopic,
            icon: const Icon(Icons.add_circle),
            label: const Text('Subscribe to Promotions'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _unsubscribeFromTopic,
            icon: const Icon(Icons.remove_circle),
            label: const Text('Unsubscribe from Promotions'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
