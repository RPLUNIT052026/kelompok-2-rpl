"""Regresi graf seed.sql (BUG-05 / TC-RTE-01).

Membaca langsung segmen RW 05 dari ``Setup-Code/seed.sql`` dan menjalankan
``RoutingEngine.calculate_k_shortest_paths`` tanpa hazard aktif, sehingga
konektivitas data demo terverifikasi tanpa membutuhkan PostGIS.
"""

import re
import uuid
from pathlib import Path
from types import SimpleNamespace

from shapely import wkt
from shapely.geometry import Point

from app.models.enums import RoadSegmentStatus
from app.services.routing_engine import RoutingEngine

SEED_PATH = Path(__file__).resolve().parents[2] / "Setup-Code" / "seed.sql"
RW_05 = "3f0c6b1e-0000-0000-0000-000000000001"
ASSEMBLY_POINT = (97.9664134, 4.4708906)
SEGMENT_PATTERN = re.compile(
    r"\('(?P<sid>b7a6c5d4-[0-9a-f-]+)',\s*'(?P<rw>[0-9a-f-]+)',\s*"
    r"ST_GeomFromText\('(?P<wkt>LINESTRING\([^']+\))',\s*4326\),\s*"
    r"(?P<len>[\d.]+),\s*(?P<speed>[\d.]+),\s*(?P<cap>\d+),\s*(?P<active>\d+),\s*'(?P<status>\w+)'"
)


def _seed_segments(rw_id: str):
    text = SEED_PATH.read_text(encoding="utf-8")
    segments = []
    for match in SEGMENT_PATTERN.finditer(text):
        if match["rw"] != rw_id:
            continue
        segments.append(
            SimpleNamespace(
                segment_id=uuid.UUID(match["sid"]),
                rw_id=uuid.UUID(match["rw"]),
                geometri=wkt.loads(match["wkt"]),
                panjang_m=float(match["len"]),
                kecepatan_rata_rata_mps=float(match["speed"]),
                kapasitas_maks=int(match["cap"]),
                pengguna_aktif=int(match["active"]),
                status=RoadSegmentStatus(match["status"]),
                diblokir_manual=False,
                alasan="",
            )
        )
    return segments


def _suffixes(route):
    return [str(segment.segment_id)[-4:] for segment in route["segments"]]


def test_seed_rw05_main_route_reaches_lapangan_merdeka():
    segments = _seed_segments(RW_05)
    assert segments, "Segmen RW 05 tidak ditemukan di seed.sql"

    routes = RoutingEngine(db=None).calculate_k_shortest_paths(
        origin=(97.9683, 4.4683),
        destination=ASSEMBLY_POINT,
        segments=segments,
        rw_id=uuid.UUID(RW_05),
        rw_name="RW 05 — Gampong Jawa, Langsa Kota",
    )

    paths = [_suffixes(route) for route in routes]
    assert len(routes) == 3
    assert paths[0] == ["0030", "0031", "0037"]
    assert ["0035", "0036"] in paths
    assert ["0032", "0033", "0034"] in paths
    end = routes[0]["geometri"]["coordinates"][-1]
    assert Point(end).distance(Point(ASSEMBLY_POINT)) < 1e-6
