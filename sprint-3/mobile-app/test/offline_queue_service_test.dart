import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hyperevac_mobile/data/models/road_report_payload.dart';
import 'package:hyperevac_mobile/data/repositories/report_repo.dart';
import 'package:hyperevac_mobile/data/services/offline_queue_service.dart';

void main() {
  late Directory tempDirectory;
  late Box<String> box;
  late StreamController<List<ConnectivityResult>> connectivity;
  late _FakeReportRepository repository;
  late OfflineQueueService service;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('hyperevac_queue_');
    Hive.init(tempDirectory.path);
    box = await Hive.openBox<String>(OfflineQueueService.boxName);
    connectivity = StreamController<List<ConnectivityResult>>.broadcast();
    repository = _FakeReportRepository();
    service = OfflineQueueService(
      repository: repository,
      box: box,
      watchConnectivity: () => connectivity.stream,
      checkConnectivity: () async => [ConnectivityResult.none],
      idGenerator: () => 'queued-report-1',
    );
  });

  tearDown(() async {
    await service.dispose();
    await connectivity.close();
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test(
    'persists offline report and auto-syncs when connectivity returns',
    () async {
      await service.start();
      final payload = RoadReportPayload(
        deviceId: 'device-1',
        segmentId: 'b7a6c5d4-0000-0000-0000-000000000030',
        type: 'tertutup',
        latitude: 4.4683,
        longitude: 97.9683,
        note: 'Genangan menutup jalan',
        createdAt: DateTime.utc(2026, 9, 29, 8),
      );

      final result = await service.submitReport(payload);
      expect(result.queued, isTrue);
      expect(box.length, 1);
      expect(box.get('queued-report-1'), contains('"device_id":"device-1"'));
      expect(service.currentStatus.queuedCount, 1);

      connectivity.add([ConnectivityResult.wifi]);
      await repository.firstSubmission.timeout(const Duration(seconds: 2));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repository.submissions, hasLength(1));
      expect(repository.submissions.single.segmentId, payload.segmentId);
      expect(repository.submissions.single.createdAt, payload.createdAt);
      expect(box.length, 0);
      expect(service.currentStatus.queuedCount, 0);
      expect(service.currentStatus.isOnline, isTrue);
    },
  );

  group('BUG-07 / TC-SOS-04: error permanen tidak memblokir antrean', () {
    RoadReportPayload payloadFor(String segmentId) => RoadReportPayload(
      deviceId: 'device-1',
      segmentId: segmentId,
      type: 'tertutup',
      latitude: 4.4683,
      longitude: 97.9683,
      note: 'Laporan $segmentId',
      createdAt: DateTime.utc(2026, 9, 29, 8),
    );

    Future<OfflineQueueService> startOnline(
      _ScriptedReportRepository repo,
    ) async {
      final online = OfflineQueueService(
        repository: repo,
        box: box,
        watchConnectivity: () => const Stream.empty(),
        checkConnectivity: () async => [ConnectivityResult.wifi],
      );
      addTearDown(online.dispose);
      await online.start();
      return online;
    }

    test('404 pada item pertama dikeluarkan dan laporan valid tetap terkirim',
        () async {
      await box.put('q-1', jsonEncode(payloadFor(invalidSegment).toJson()));
      await box.put('q-2', jsonEncode(payloadFor(validSegment).toJson()));
      final repo = _ScriptedReportRepository({invalidSegment: 404});

      final online = await startOnline(repo);

      expect(repo.attempts, [invalidSegment, validSegment]);
      expect(repo.accepted, [validSegment]);
      expect(box.length, 0);
      expect(online.currentStatus.queuedCount, 0);
      expect(online.currentStatus.discardedCount, 1);
      expect(online.currentStatus.lastError, contains('HTTP 404'));
      expect(online.currentStatus.isSyncing, isFalse);
    });

    test('422 dan data rusak dikeluarkan tanpa menghentikan flush', () async {
      await box.put('q-1', jsonEncode(payloadFor(invalidSegment).toJson()));
      await box.put('q-2', '{bukan json');
      await box.put('q-3', jsonEncode(payloadFor(validSegment).toJson()));
      final repo = _ScriptedReportRepository({invalidSegment: 422});

      final online = await startOnline(repo);

      expect(repo.accepted, [validSegment]);
      expect(box.length, 0);
      expect(online.currentStatus.discardedCount, 2);
      expect(online.currentStatus.lastError, isNotNull);
    });

    test('5xx bersifat sementara: item dipertahankan untuk retry', () async {
      await box.put('q-1', jsonEncode(payloadFor(invalidSegment).toJson()));
      await box.put('q-2', jsonEncode(payloadFor(validSegment).toJson()));
      final repo = _ScriptedReportRepository({invalidSegment: 503});

      final online = await startOnline(repo);

      expect(repo.accepted, isEmpty);
      expect(box.keys, ['q-1', 'q-2']);
      expect(online.currentStatus.discardedCount, 0);
      expect(online.currentStatus.lastError, contains('gagal diterima API'));
    });

    test('double connectivity event tidak mengirim laporan duplikat', () async {
      final gate = Completer<void>();
      var calls = 0;
      final slowRepo = _DelayedReportRepository(() async {
        calls++;
        await gate.future;
      });
      final stream = StreamController<List<ConnectivityResult>>.broadcast();
      addTearDown(stream.close);
      final guarded = OfflineQueueService(
        repository: slowRepo,
        box: box,
        watchConnectivity: () => stream.stream,
        checkConnectivity: () async => [ConnectivityResult.none],
      );
      addTearDown(guarded.dispose);
      await guarded.start();

      await box.put('q-1', jsonEncode(payloadFor(validSegment).toJson()));
      stream.add([ConnectivityResult.wifi]);
      stream.add([ConnectivityResult.mobile]);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      gate.complete();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(calls, 1);
      expect(box.length, 0);
    });
  });
}

const invalidSegment = '00000000-0000-0000-0000-00000000dead';
const validSegment = 'b7a6c5d4-0000-0000-0000-000000000030';

class _ScriptedReportRepository implements ReportSubmissionRepository {
  _ScriptedReportRepository(this.statusBySegment);

  final Map<String, int> statusBySegment;
  final List<String> attempts = [];
  final List<String> accepted = [];

  @override
  Future<void> submitReport(RoadReportPayload payload) async {
    attempts.add(payload.segmentId);
    final status = statusBySegment[payload.segmentId];
    if (status != null) {
      final options = RequestOptions(path: 'reports');
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: status,
          data: {
            'detail': {'code': 'ERR', 'message': 'Ditolak ($status)'},
          },
        ),
      );
    }
    accepted.add(payload.segmentId);
  }
}

class _DelayedReportRepository implements ReportSubmissionRepository {
  _DelayedReportRepository(this._onSubmit);

  final Future<void> Function() _onSubmit;

  @override
  Future<void> submitReport(RoadReportPayload payload) => _onSubmit();
}

class _FakeReportRepository implements ReportSubmissionRepository {
  final List<RoadReportPayload> submissions = [];
  final Completer<void> _firstSubmission = Completer<void>();

  Future<void> get firstSubmission => _firstSubmission.future;

  @override
  Future<void> submitReport(RoadReportPayload payload) async {
    submissions.add(payload);
    if (!_firstSubmission.isCompleted) _firstSubmission.complete();
  }
}
