import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
// Keep material.dart for compatibility with Flutter 3.x versions before 3.47.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hyperevac_mobile/core/providers.dart';
import 'package:hyperevac_mobile/data/models/evacuation_response.dart';
import 'package:hyperevac_mobile/data/models/geojson_geometry.dart';
import 'package:hyperevac_mobile/data/models/road_report_payload.dart';
import 'package:hyperevac_mobile/data/repositories/report_repo.dart';
import 'package:hyperevac_mobile/data/services/offline_queue_service.dart';
import 'package:hyperevac_mobile/presentation/widgets/sos_report_modal.dart';
import 'package:latlong2/latlong.dart';

void main() {
  late Directory tempDir;
  late Box<String> box;
  late _CaptureReportRepository repo;
  late OfflineQueueService queueService;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hyperevac_sos_modal_');
    Hive.init(tempDir.path);
    box = await Hive.openBox<String>('sos_modal_test_box');
    repo = _CaptureReportRepository();
    queueService = OfflineQueueService(
      repository: repo,
      box: box,
      watchConnectivity: () => const Stream.empty(),
      checkConnectivity: () async => [ConnectivityResult.wifi],
    );
    await queueService.start();
  });

  tearDown(() async {
    await queueService.dispose();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  testWidgets(
    'BUG-03: loads nearby segments when opened without prior route search and keeps manual UUID hidden',
    (tester) async {
      final nearby = RouteSegment(
        segmentId: 'b7a6c5d4-0000-0000-0000-000000000030',
        rwId: '3f0c6b1e-0000-0000-0000-000000000001',
        geometry: const GeoJsonGeometry(
          type: 'LineString',
          coordinates: [
            [97.9683, 4.4683],
            [97.9672, 4.4688],
          ],
        ),
        lengthMeters: 145,
        capacity: 400,
        activeUsers: 10,
        status: 'AMAN',
        manuallyBlocked: false,
        reason: 'Jl. Gampong Jawa — jalur utama',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [offlineQueueServiceProvider.overrideWithValue(queueService)],
          child: MaterialApp(
            home: Scaffold(
              body: SosReportModal(
                deviceId: 'device-01',
                position: const LatLng(4.4683, 97.9683),
                segments: const [],
                loadNearbySegments: () async => [nearby],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ID RUAS'), findsNothing);
      expect(find.textContaining('Jl. Gampong Jawa'), findsWidgets);

      await tester.tap(find.text('Kirim Laporan SOS'));
      await tester.pumpAndSettle();

      expect(repo.submitted, hasLength(1));
      expect(
        repo.submitted.single.segmentId,
        'b7a6c5d4-0000-0000-0000-000000000030',
      );
    },
  );

  testWidgets(
    'BUG-03: falls back to quick-pick RW segments when offline and allows optional manual UUID toggle',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [offlineQueueServiceProvider.overrideWithValue(queueService)],
          child: MaterialApp(
            home: Scaffold(
              body: SosReportModal(
                deviceId: 'device-01',
                position: const LatLng(4.4683, 97.9683),
                segments: const [],
                loadNearbySegments: () async => throw Exception('offline'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ID RUAS'), findsNothing);
      expect(find.textContaining('pilihan cepat ruas terdekat'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sos-manual-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('ID RUAS'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, '').first,
        'b7a6c5d4-0000-0000-0000-000000000035',
      );
      await tester.tap(find.text('Kirim Laporan SOS'));
      await tester.pumpAndSettle();

      expect(repo.submitted, hasLength(1));
      expect(
        repo.submitted.single.segmentId,
        'b7a6c5d4-0000-0000-0000-000000000035',
      );
    },
  );
}

class _CaptureReportRepository implements ReportSubmissionRepository {
  final List<RoadReportPayload> submitted = [];

  @override
  Future<void> submitReport(RoadReportPayload payload) async {
    submitted.add(payload);
  }
}
