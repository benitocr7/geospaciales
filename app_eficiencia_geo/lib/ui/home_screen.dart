
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/location_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to proximity changes to trigger resource loading
    ref.listen<bool>(isInProximityProvider, (previous, isInProximity) {
      if (isInProximity) {
        // Trigger load if not already loaded
        ref.read(assetLoaderProvider.notifier).loadResources();
      }
    });

    final currentPositionAsync = ref.watch(currentLocationProvider);
    final distance = ref.watch(distanceProvider);
    final assetState = ref.watch(assetLoaderProvider);
    final targetPosition = ref.read(targetLocationProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Auditoría Geoespacial'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2C3E50),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            _buildStatusCard(distance, assetState),
            const SizedBox(height: 20),
            
            // Map/Location visualization placeholder
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.map_outlined, size: 64, color: Colors.blueGrey),
                    const SizedBox(height: 16),
                    Text(
                      'Target: ${targetPosition.latitude}, ${targetPosition.longitude}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    currentPositionAsync.when(
                      data: (pos) => Text(
                        'Current: ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      loading: () => const CircularProgressIndicator(),
                      error: (err, stack) => Text('Error: $err', style: const TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(double? distance, AssetState assetState) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (assetState) {
      case AssetState.initial:
        statusColor = Colors.grey;
        statusText = 'Resources Pending';
        statusIcon = Icons.cloud_off;
        break;
      case AssetState.loading:
        statusColor = Colors.orange;
        statusText = 'Downloading Assets...';
        statusIcon = Icons.cloud_download;
        break;
      case AssetState.loaded:
        statusColor = Colors.green;
        statusText = 'AR Models Active';
        statusIcon = Icons.view_in_ar;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Distancia al Objetivo',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    distance != null ? '${distance.toStringAsFixed(1)} m' : '--',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: distance != null && distance < 50
                      ? Colors.green.withOpacity(0.1)
                      : Colors.blue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.near_me,
                  color: distance != null && distance < 50 ? Colors.green : Colors.blue,
                  size: 30,
                ),
              ),
            ],
          ),
          const Divider(height: 30),
          Row(
            children: [
              Icon(statusIcon, color: statusColor),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estado de Recursos (Lazy Load)',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
               if (assetState == AssetState.loading) ...[
                const Spacer(),
                const SizedBox(
                  width: 20, 
                  height: 20, 
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ]
            ],
          ),
        ],
      ),
    );
  }
}
