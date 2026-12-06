from conftest import RW_ID
from sprint3b_fakes import SEGMENT_ID, Sprint3BSession


def test_twin_returns_refreshed_software_estimates(api_client, api_state, operator_headers):
    db = Sprint3BSession()
    db.rainfall_max = 3.5
    db.correction_report_count = 2
    api_state.db = db

    response = api_client.get(f"/v1/twin/{RW_ID}", headers=operator_headers)

    assert response.status_code == 200
    payload = response.json()
    assert payload["rw_id"] == str(RW_ID)
    assert payload["zona_bahaya"]["type"] == "Polygon"
    assert payload["tinggi_genangan_cm"] == 45.0
    assert payload["ruas_tertutup"] == 0
    assert payload["perangkat_aktif"] == 1
    assert payload["estimasi_warga_terdampak"] == 1
    assert payload["diperbarui_pada"].endswith("Z")
    assert db.twin is not None


def test_twin_refreshes_closed_road_count_after_manual_block(
    api_client, api_state, operator_headers
):
    db = Sprint3BSession()
    api_state.db = db
    block_response = api_client.post(
        "/v1/admin/routes/block",
        headers=operator_headers,
        json={"segment_id": str(SEGMENT_ID), "alasan": "Banjir"},
    )
    assert block_response.status_code == 200

    twin_response = api_client.get(f"/v1/twin/{RW_ID}", headers=operator_headers)

    assert twin_response.status_code == 200
    assert twin_response.json()["ruas_tertutup"] == 1


def test_twin_rainfall_query_includes_seed_hujan_lebat(api_client, api_state, operator_headers):
    """BUG-06 / TC-DTW-03: hazard RW 06 di seed.sql memakai jenis 'hujan_lebat'."""
    from sqlalchemy.dialects import postgresql

    db = Sprint3BSession()
    rainfall_queries = []
    original_scalar = db.scalar

    def recording_scalar(statement):
        sql = str(statement).lower()
        if "max(hazard.tingkat_bahaya)" in sql:
            compiled = statement.compile(
                dialect=postgresql.dialect(), compile_kwargs={"literal_binds": True}
            )
            rainfall_queries.append(str(compiled))
        return original_scalar(statement)

    db.scalar = recording_scalar
    db.rainfall_max = 3.5
    db.correction_report_count = 0
    api_state.db = db

    response = api_client.get(f"/v1/twin/{RW_ID}", headers=operator_headers)

    assert response.status_code == 200
    assert rainfall_queries, "rainfall query tidak dieksekusi"
    assert "'hujan_lebat'" in rainfall_queries[0]
    assert "'cuaca_ekstrem'" in rainfall_queries[0]
    assert "'curah_hujan'" in rainfall_queries[0]
    assert response.json()["tinggi_genangan_cm"] == 35.0
