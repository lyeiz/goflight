import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';

class ConnectedDevicesPage extends StatelessWidget {
  const ConnectedDevicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final hasDevice = appState.connectedDeviceId != null &&
        appState.connectedDeviceId!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Perangkat Tersambung')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Kelola perangkat yang terhubung dengan akun Anda',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          if (hasDevice)
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone_android, color: Colors.blue),
                title: Text(appState.connectedDeviceName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(appState.connectedDeviceType),
                    const Text('Aktif sekarang',
                        style: TextStyle(color: Colors.green)),
                  ],
                ),
                trailing: PopupMenuButton(
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      child: Text('Detail'),
                    ),
                    PopupMenuItem(
                      child: const Text('Logout'),
                      onTap: () {
                        appState.logout();
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                    ),
                  ],
                ),
              ),
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Tidak ada perangkat yang terhubung'),
              ),
            ),
          const SizedBox(height: 24),
          const Text(
            'Tips Keamanan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '• Logout dari perangkat yang tidak lagi Anda gunakan\n'
            '• Jangan bagikan password Anda kepada siapa pun\n'
            '• Gunakan password yang kuat dan unik\n'
            '• Perbarui aplikasi secara berkala',
            style: TextStyle(color: Colors.grey, height: 1.6),
          ),
        ],
      ),
    );
  }
}
