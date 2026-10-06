import json
import os
import boto3
from decimal import Decimal

dynamodb = boto3.resource("dynamodb")
TABLE_NAME = os.environ.get("DYNAMODB_TABLE_NAME", "cci-events")
table = dynamodb.Table(TABLE_NAME)

ALLOWED_CATEGORIES = {"general", "next", "alive", "shift", "cumbre"}


class _DecimalEncoder(json.JSONEncoder):
    def default(self, obj):
        if isinstance(obj, Decimal):
            if obj % 1 == 0:
                return int(obj)
            return float(obj)
        return super().default(obj)


def _normalize_event_item(item: dict) -> dict:
    out = dict(item)
    if "eventId" not in out and "eventID" in out:
        out["eventId"] = out.get("eventID")
    return out


def _item_category_raw(item: dict) -> str:
    raw = item.get("category", None)
    if raw is None:
        return ""
    return str(raw).strip()


def _item_category_norm(item: dict) -> str:
    return _item_category_raw(item).lower()


def _is_general_bucket(item: dict) -> bool:
    """General incluye category ausente, vacío o "general"."""
    cat = _item_category_norm(item)
    return (cat == "") or (cat == "general")


def _matches_category_filter(item: dict, requested: str | None) -> bool:
    if requested is None or requested == "general":
        return _is_general_bucket(item)

    return _item_category_norm(item) == requested


def lambda_handler(event, context):
    try:
        qs = event.get("queryStringParameters") or {}
        raw_q = (qs.get("category") or "").strip()
        requested_q = raw_q.lower() if raw_q else None

        if requested_q is not None and requested_q not in ALLOWED_CATEGORIES:
            requested_q = "__invalid__"

        items: list[dict] = []
        resp = table.scan()
        items.extend(resp.get("Items", []))

        while "LastEvaluatedKey" in resp:
            resp = table.scan(ExclusiveStartKey=resp["LastEvaluatedKey"])
            items.extend(resp.get("Items", []))

        filtered = [i for i in items if _matches_category_filter(i, requested_q)]
        events = [_normalize_event_item(i) for i in filtered]

        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
            },
            "body": json.dumps({"events": events}, cls=_DecimalEncoder),
        }
    except Exception as e:
        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
            },
            "body": json.dumps({"events": [], "error": str(e)}),
        }
