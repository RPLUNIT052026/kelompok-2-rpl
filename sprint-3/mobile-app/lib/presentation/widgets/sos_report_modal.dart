import 'dart:math' as math;

// Keep material.dart for compatibility with Flutter 3.x versions before 3.47.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/api_client.dart';
import '../../core/providers.dart';
import '../../data/models/evacuation_response.dart';
import '../../data/models/geojson_geometry.dart';
import '../../data/models/road_report_payload.dart';

typedef NearbySegmentsLoader = Future<List<RouteSegment>> Function();

RouteSegment _presetSegment({
  required String id,
  required String rwId,
  required String reason,
  required List<List<double>> coords,
}) {
  return RouteSegment(
    segmentId: id,
    rwId: rwId,
    geometry: GeoJsonGeometry(type: 'LineString', coordinates: coords),
    lengthMeters: 150,
    capacity: 400,
    activeUsers: 0,
    status: 'AMAN',
    manuallyBlocked: false,
    reason: reason,
  );
}

/// Pilihan cepat ruas wilayah lokal untuk kondisi darurat tanpa riwayat rute
/// maupun saat offline / seluruh rute tertutup (BUG-03).
final List<RouteSegment> kDefaultQuickSegments = List.unmodifiable([
  _presetSegment(
    id: 'b7a6c5d4-0000-0000-0000-000000000030',
    rwId: '3f0c6b1e-0000-0000-0000-000000000001',
    reason: 'Jl. Gampong Jawa — jalur utama',
    coords: const [
      [97.9683, 4.4683],
      [97.9672, 4.4688],
    ],
  ),
  _presetSegment(
    id: 'b7a6c5d4-0000-0000-0000-000000000031',
    rwId: '3f0c6b1e-0000-0000-0000-000000000001',
    reason: 'Jl. Gampong Jawa — segmen tengah',
    coords: const [
      [97.9672, 4.4688],
      [97.9668, 4.4698],
    ],
  ),
  _presetSegment(
    id: 'b7a6c5d4-0000-0000-0000-000000000032',
    rwId: '3f0c6b1e-0000-0000-0000-000000000001',
    reason: 'Jalur B — alternatif pusat kota',
    coords: const [
      [97.9683, 4.4683],
      [97.9692, 4.4675],
    ],
  ),
  _presetSegment(
    id: 'b7a6c5d4-0000-0000-0000-000000000035',
    rwId: '3f0c6b1e-0000-0000-0000-000000000001',
    reason: 'Jalur C — alternatif sisi timur',
    coords: const [
      [97.9683, 4.4683],
      [97.9690, 4.4715],
    ],
  ),
  _presetSegment(
    id: 'b7a6c5d4-0000-0000-0000-000000000040',
    rwId: '3f0c6b1e-0000-0000-0000-000000000002',
    reason: 'Jl. Peukan Langsa — jalur utama',
    coords: const [
      [97.9760, 4.4690],
      [97.9748, 4.4696],
    ],
  ),
  _presetSegment(
    id: 'b7a6c5d4-0000-0000-0000-000000000050',
    rwId: '3f0c6b1e-0000-0000-0000-000000000003',
    reason: 'Jl. Meurandeh Dayah — jalur utama',
    coords: const [
      [97.9710, 4.4570],
      [97.9690, 4.4575],
    ],
  ),
]);

/// Urutkan ruas berdasarkan jarak titik terdekat geometri ke posisi warga.
List<RouteSegment> sortSegmentsByDistance(
  List<RouteSegment> segments,
  LatLng position,
) {
  const distance = Distance();
  double nearest(RouteSegment segment) {
    final points = segment.geometry.lineString;
    if (points.isEmpty) return double.infinity;
    return points
        .map((point) => distance.as(LengthUnit.Meter, position, point))
        .reduce(math.min);
  }

  final unique = <String, RouteSegment>{
    for (final segment in segments)
      if (segment.segmentId.isNotEmpty) segment.segmentId: segment,
  };
  final sorted = unique.values.toList()
    ..sort((a, b) => nearest(a).compareTo(nearest(b)));
  return sorted;
}

class SosReportModal extends ConsumerStatefulWidget {
  const SosReportModal({
    super.key,
    required this.deviceId,
    required this.position,
    required this.segments,
    this.loadNearbySegments,
    this.fallbackSegments,
  });

  final String deviceId;
  final LatLng position;
  final List<RouteSegment> segments;

  /// Dipanggil ketika [segments] kosong (warga belum mencari rute) untuk
  /// mengambil daftar ruas terdekat secara otomatis (BUG-03).
  final NearbySegmentsLoader? loadNearbySegments;

  /// Daftar ruas cadangan saat pemuatan jaringan gagal/kosong (default: ruas RW lokal).
  final List<RouteSegment>? fallbackSegments;

  @override
  ConsumerState<SosReportModal> createState() => _SosReportModalState();
}

class _SosReportModalState extends ConsumerState<SosReportModal> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  final _manualSegmentController = TextEditingController();
  String _type = 'tertutup';
  String? _selectedSegmentId;
  bool _sending = false;
  String? _errorMessage;
  List<RouteSegment> _segments = const [];
  bool _loadingSegments = false;
  String? _segmentLoadError;
  bool _showManualInput = false;

  bool get _useManualInput => _showManualInput || _segments.isEmpty;

  @override
  void initState() {
    super.initState();
    _applySegments(widget.segments);
    if (_segments.isEmpty) {
      if (widget.loadNearbySegments != null) {
        _loadNearbySegments();
      } else {
        _applySegments(widget.fallbackSegments ?? kDefaultQuickSegments);
      }
    }
  }

  void _applySegments(List<RouteSegment> segments) {
    _segments = sortSegmentsByDistance(segments, widget.position);
    _selectedSegmentId = _segments.isEmpty ? null : _segments.first.segmentId;
  }

  Future<void> _loadNearbySegments() async {
    final loader = widget.loadNearbySegments;
    if (loader == null) return;
    setState(() {
      _loadingSegments = true;
      _segmentLoadError = null;
    });
    try {
      final segments = await loader();
      if (!mounted) return;
      setState(() {
        if (segments.isNotEmpty) {
          _applySegments(segments);
        } else {
          _applySegments(widget.fallbackSegments ?? kDefaultQuickSegments);
          if (_segments.isEmpty) {
            _segmentLoadError = 'Tidak ada ruas terdekat yang ditemukan.';
          } else {
            _segmentLoadError =
                'Menampilkan pilihan cepat ruas wilayah terdekat.';
          }
        }
        _loadingSegments = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _applySegments(widget.fallbackSegments ?? kDefaultQuickSegments);
        _loadingSegments = false;
        _segmentLoadError = _segments.isEmpty
            ? 'Ruas terdekat tidak dapat dimuat: ${apiErrorMessage(error)}'
            : 'Mode offline/darurat: menampilkan pilihan cepat ruas terdekat.';
      });
    }
  }

  String _segmentLabel(RouteSegment segment) {
    final shortId = segment.segmentId.length >= 8
        ? segment.segmentId.substring(0, 8).toUpperCase()
        : segment.segmentId.toUpperCase();
    final points = segment.geometry.lineString;
    final meters = points.isEmpty
        ? null
        : points
              .map(
                (point) => const Distance().as(
                  LengthUnit.Meter,
                  widget.position,
                  point,
                ),
              )
              .reduce(math.min)
              .round();
    final name = segment.reason.trim().isEmpty ? shortId : segment.reason;
    return meters == null ? name : '$name · ±$meters m';
  }

  @override
  void dispose() {
    _noteController.dispose();
    _manualSegmentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loadingSegments) return;
    if (_segments.isEmpty && !_showManualInput) {
      setState(() {
        _errorMessage =
            'Pilih ruas terdekat atau buka input ID ruas manual terlebih dahulu.';
      });
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final segmentId = _useManualInput
        ? _manualSegmentController.text.trim()
        : _selectedSegmentId;
    if (segmentId == null || segmentId.isEmpty) return;

    setState(() {
      _sending = true;
      _errorMessage = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await ref
          .read(offlineQueueServiceProvider)
          .submitReport(
            RoadReportPayload(
              deviceId: widget.deviceId,
              segmentId: segmentId,
              type: _type,
              latitude: widget.position.latitude,
              longitude: widget.position.longitude,
              note: _noteController.text.trim(),
              createdAt: DateTime.now().toUtc(),
            ),
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: result.queued
              ? const Color(0xFF704400)
              : const Color(0xFF20533D),
          content: Text(
            result.queued
                ? 'SOS disimpan. Laporan akan dikirim saat koneksi pulih.'
                : 'Laporan SOS berhasil dikirim ke operator.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _errorMessage = apiErrorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final segments = _segments;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Icon(Icons.sos_rounded, color: Color(0xFFB42318), size: 26),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Laporan SOS Lapangan',
                        style: TextStyle(
                          color: Color(0xFF182230),
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  'Pilih kondisi ruas yang Anda lihat. Waktu dan koordinat dicatat saat tombol kirim ditekan.',
                  style: TextStyle(
                    color: Colors.blueGrey.shade700,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'KONDISI RUAS',
                  style: TextStyle(
                    color: Color(0xFF475467),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'tertutup',
                      label: Text('Tertutup'),
                      icon: Icon(Icons.block_rounded),
                    ),
                    ButtonSegment(
                      value: 'aman',
                      label: Text('Aman'),
                      icon: Icon(Icons.check_circle_outline_rounded),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: _sending
                      ? null
                      : (selection) => setState(() => _type = selection.first),
                  showSelectedIcon: false,
                ),
                const SizedBox(height: 16),
                if (_loadingSegments) ...[
                  const Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Mencari ruas jalan terdekat dari lokasi Anda…',
                          style: TextStyle(
                            color: Color(0xFF475467),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else if (segments.isNotEmpty && !_showManualInput) ...[
                  const Text(
                    'RUAS YANG DILAPORKAN',
                    style: TextStyle(
                      color: Color(0xFF475467),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    key: ValueKey('segments-${segments.length}'),
                    isExpanded: true,
                    initialValue:
                        segments.any(
                          (item) => item.segmentId == _selectedSegmentId,
                        )
                        ? _selectedSegmentId
                        : segments.first.segmentId,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: segments.map((segment) {
                      return DropdownMenuItem(
                        value: segment.segmentId,
                        child: Text(
                          '${_segmentLabel(segment)} · ${segment.status}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: _sending
                        ? null
                        : (value) => setState(() => _selectedSegmentId = value),
                  ),
                ],
                if (_segmentLoadError != null &&
                    !_showManualInput &&
                    !_loadingSegments) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(11, 8, 4, 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _segmentLoadError!,
                            style: const TextStyle(
                              color: Color(0xFF704400),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (widget.loadNearbySegments != null)
                          TextButton(
                            onPressed: _sending ? null : _loadNearbySegments,
                            child: const Text('Muat ulang'),
                          ),
                      ],
                    ),
                  ),
                ],
                if (!_loadingSegments)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('sos-manual-toggle'),
                      onPressed: _sending
                          ? null
                          : () => setState(
                              () => _showManualInput = !_showManualInput,
                            ),
                      icon: Icon(
                        _showManualInput
                            ? Icons.list_alt_rounded
                            : Icons.keyboard_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _showManualInput
                            ? (segments.isNotEmpty
                                  ? 'Pilih dari daftar ruas terdekat'
                                  : 'Sembunyikan input ID manual')
                            : 'Ruas tidak ada di daftar? Masukkan ID manual',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                if (_showManualInput && !_loadingSegments) ...[
                  const Text(
                    'ID RUAS',
                    style: TextStyle(
                      color: Color(0xFF475467),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _manualSegmentController,
                    enabled: !_sending,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'UUID ruas dari papan/laporan petugas',
                      prefixIcon: Icon(Icons.route_outlined),
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (!RegExp(
                        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
                      ).hasMatch(trimmed)) {
                        return 'Masukkan UUID ruas yang valid.';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 15),
                TextFormField(
                  controller: _noteController,
                  enabled: !_sending,
                  maxLength: 1000,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan kondisi',
                    hintText:
                        'Contoh: genangan setinggi betis di dekat jembatan',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lokasi GPS: ${widget.position.latitude.toStringAsFixed(5)}, ${widget.position.longitude.toStringAsFixed(5)}',
                  style: const TextStyle(
                    color: Color(0xFF475467),
                    fontSize: 11,
                    fontFamily: 'monospace',
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE6E6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFF8F1D1D),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _sending ? null : _submit,
                  icon: _sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _sending ? 'Mengirim laporan…' : 'Kirim Laporan SOS',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: const Color(0xFFB42318),
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Laporan "aman" tidak membuka ruas secara otomatis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF667085), fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
