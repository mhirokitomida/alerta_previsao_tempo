import base64
import json
import os
from typing import Any

import boto3


THRESHOLD_ENV_VARS = {
    "temperature": "TEMP_C_MAX",
    "humidity": "HUMIDITY_MAX",
    "wind_speed": "WIND_SPEED_MAX",
    "wind_gust": "WIND_GUST_MAX",
    "precipitation_probability": "PRECIPITATION_PROBABILITY_MAX",
    "precipitation_intensity": "PRECIPITATION_INTENSITY_MAX",
    "rain_intensity": "RAIN_INTENSITY_MAX",
    "uv_index": "UV_INDEX_MAX",
}


def parse_bool_env(name: str, default: bool = False) -> bool:
    raw_value = os.getenv(name)
    if raw_value is None:
        return default
    return raw_value.strip().lower() in ("1", "true", "yes", "y", "on")


def load_thresholds() -> dict[str, float]:
    thresholds = {}
    for metric, env_name in THRESHOLD_ENV_VARS.items():
        raw_value = os.getenv(env_name)
        if raw_value in (None, ""):
            continue
        try:
            thresholds[metric] = float(raw_value)
        except ValueError as exc:
            raise ValueError(f"{env_name} must be a number") from exc
    return thresholds


def decode_kinesis_record(record: dict[str, Any]) -> dict[str, Any]:
    encoded_data = record.get("kinesis", {}).get("data")
    if not encoded_data:
        raise ValueError("Kinesis record does not contain kinesis.data")

    decoded_data = base64.b64decode(encoded_data).decode("utf-8").strip()
    return json.loads(decoded_data)


def evaluate_thresholds(payload: dict[str, Any], thresholds: dict[str, float]) -> list[dict[str, Any]]:
    weather = payload.get("weather") or {}
    violations = []

    for metric, limit in thresholds.items():
        observed = weather.get(metric)
        if observed is None:
            continue

        try:
            observed_value = float(observed)
        except (TypeError, ValueError):
            raise ValueError(f"Weather metric {metric} must be numeric when present")

        if observed_value > limit:
            violations.append(
                {
                    "metric": metric,
                    "observed": observed_value,
                    "limit": limit,
                    "time": payload.get("time"),
                    "location": payload.get("location") or {},
                    "requested_location": payload.get("requested_location"),
                }
            )

    return violations


def format_alert_message(violation: dict[str, Any]) -> str:
    location = violation.get("location") or {}
    location_label = location.get("name") or violation.get("requested_location") or "unknown"
    return (
        "Weather alert\n"
        f"Location: {location_label}\n"
        f"Timestamp: {violation.get('time')}\n"
        f"Metric: {violation.get('metric')}\n"
        f"Observed: {violation.get('observed')}\n"
        f"Limit: {violation.get('limit')}"
    )


def publish_alert(message: str, topic_arn: str, region_name: str | None = None) -> dict[str, Any]:
    client_kwargs = {}
    if region_name:
        client_kwargs["region_name"] = region_name
    client = boto3.client("sns", **client_kwargs)
    return client.publish(
        TopicArn=topic_arn,
        Subject="Weather alert",
        Message=message,
    )


def process_event(event: dict[str, Any], publish_to_sns: bool = True) -> dict[str, Any]:
    thresholds = load_thresholds()
    enable_alerts = parse_bool_env("ENABLE_ALERTS", default=False)
    topic_arn = os.getenv("SNS_TOPIC_ARN")
    region_name = os.getenv("AWS_REGION")

    if publish_to_sns and enable_alerts and not topic_arn:
        raise ValueError("SNS_TOPIC_ARN is required when ENABLE_ALERTS=true")

    decoded_records = 0
    alerts = []
    published_alerts = 0

    for record in event.get("Records", []):
        payload = decode_kinesis_record(record)
        decoded_records += 1
        violations = evaluate_thresholds(payload, thresholds)

        for violation in violations:
            message = format_alert_message(violation)
            alerts.append(message)
            if publish_to_sns and enable_alerts:
                publish_alert(message, topic_arn, region_name)
                published_alerts += 1

    if alerts and not (publish_to_sns and enable_alerts):
        print("Alerts detected but SNS publishing is disabled:")
        for message in alerts:
            print(message)

    return {
        "records_processed": decoded_records,
        "alerts_detected": len(alerts),
        "alerts_published": published_alerts,
    }


def lambda_handler(event: dict[str, Any], context: Any) -> dict[str, Any]:
    result = process_event(event, publish_to_sns=True)
    print(
        "Alert consumer completed: "
        f"records_processed={result['records_processed']}, "
        f"alerts_detected={result['alerts_detected']}, "
        f"alerts_published={result['alerts_published']}"
    )
    return result
