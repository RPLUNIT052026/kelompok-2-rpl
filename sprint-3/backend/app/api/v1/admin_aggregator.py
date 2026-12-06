"""Pemicu refresh DataAggregator untuk deployment serverless (BUG-02).

Pada Vercel/serverless, APScheduler di ``lifespan`` tidak dijamin berjalan
periodik. Endpoint ini dapat dipanggil oleh cron eksternal (Vercel Cron,
GitHub Actions, cron-job.org) menggunakan ``Authorization: Bearer <CRON_SECRET>``
atau oleh operator yang terautentikasi.
"""

import hmac

from fastapi import APIRouter, Depends
from fastapi.security import HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from app.core.auth import _bearer_scheme, require_operator
from app.core.config import get_settings
from app.core.database import get_db
from app.core.redis_client import get_redis
from app.services.aggregator import DataAggregator

router = APIRouter(prefix="/admin/aggregator", tags=["admin-aggregator"])


def require_cron_or_operator(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer_scheme),
) -> str:
    settings = get_settings()
    if (
        credentials is not None
        and credentials.scheme.lower() == "bearer"
        and settings.cron_secret
        and hmac.compare_digest(credentials.credentials, settings.cron_secret)
    ):
        return "cron"
    require_operator(credentials)
    return "operator"


@router.api_route("/refresh", methods=["GET", "POST"])
async def refresh_aggregator(
    db: Session = Depends(get_db),
    redis=Depends(get_redis),
    caller: str = Depends(require_cron_or_operator),
) -> dict:
    statuses = await DataAggregator(db, redis).run_cycle()
    return {
        "pemicu": caller,
        "sumber": statuses,
        "data_kedaluwarsa": all(status != "ok" for status in statuses.values()),
    }
