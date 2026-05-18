import json
import os
import socket
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

import boto3


API_URL = "https://api.tomorrow.io/v4/weather/realtime"


def get_required_env(name: str) -> str:
    value = os.getenv(name)
    if not value:
        raise ValueError(f"Missing required environment variable: {name}")
    return value


def get_request_timeout_seconds() -> float:
    raw_value = get_required_env("REQUEST_TIMEOUT_SECONDS")
    try:
        return float(raw_value)
    except ValueError as exc:
        raise ValueError("REQUEST_TIMEOUT_SECONDS must be a number") from exc


def get_tomorrow_api_key() -> str:
    local_api_key = os.getenv("TOMORROW_API_KEY")
    if local_api_key:
        return local_api_key

    secret_name = get_required_env("TOMORROW_SECRET_NAME")
    region_name = get_required_env("AWS_REGION")
    client = boto3.client("secretsmanager", region_name=region_name)
    response = client.get_secret_value(SecretId=secret_name)
    secret_string = response.get("SecretString")

    if not secret_string:
        raise ValueError("Tomorrow.io secret has no SecretString value")

    try:
        secret_payload = json.loads(secret_string)
    except json.JSONDecodeError:
        return secret_string

    if isinstance(secret_payload, dict):
        for key in ("TOMORROW_API_KEY", "tomorrow_api_key", "api_key"):
            value = secret_payload.get(key)
            if value:
                return str(value)

    raise ValueError("Tomorrow.io secret does not contain an API key")


def fetch_realtime_weather(api_key: str, location: str, units: str, timeout_seconds: float) -> dict[str, Any]:
    query_string = urlencode({
        "location": location,
        "units": units,
        "apikey": api_key,
    })
    request = Request(
        f"{API_URL}?{query_string}",
        headers={"Accept": "application/json"},
        method="GET",
    )

    try:
        with urlopen(request, timeout=timeout_seconds) as response:
            response_body = response.read().decode("utf-8")
    except TimeoutError as exc:
        raise RuntimeError(f"Tomorrow.io request timed out after {timeout_seconds} seconds") from exc
    except socket.timeout as exc:
        raise RuntimeError(f"Tomorrow.io request timed out after {timeout_seconds} seconds") from exc
    except HTTPError as exc:
        body = exc.read().decode("utf-8", errors="replace")[:1000]
        status_code = exc.code
        raise RuntimeError(f"Tomorrow.io HTTP error: status={status_code}, body={body}") from exc
    except URLError as exc:
        if isinstance(exc.reason, (TimeoutError, socket.timeout)):
            raise RuntimeError(f"Tomorrow.io request timed out after {timeout_seconds} seconds") from exc
        raise RuntimeError("Connection error while calling Tomorrow.io API") from exc

    try:
        return json.loads(response_body)
    except json.JSONDecodeError as exc:
        raise RuntimeError("Tomorrow.io API returned invalid JSON") from exc


def normalize_payload(raw_payload: dict[str, Any], requested_location: str, units: str) -> dict[str, Any]:
    data = raw_payload.get("data") or {}
    values = data.get("values") or {}
    location = raw_payload.get("location") or {}

    return {
        "source": "tomorrow.io",
        "endpoint": API_URL,
        "requested_location": requested_location,
        "units": units,
        "time": data.get("time"),
        "location": {
            "name": location.get("name"),
            "lat": location.get("lat"),
            "lon": location.get("lon"),
            "type": location.get("type"),
        },
        "weather": {
            "temperature": values.get("temperature"),
            "humidity": values.get("humidity"),
            "wind_speed": values.get("windSpeed"),
            "wind_direction": values.get("windDirection"),
            "wind_gust": values.get("windGust"),
            "precipitation_probability": values.get("precipitationProbability"),
            "precipitation_intensity": values.get("precipitationIntensity"),
            "rain_intensity": values.get("rainIntensity"),
            "uv_index": values.get("uvIndex"),
            "weather_code": values.get("weatherCode"),
        },
        "raw_response": raw_payload,
    }


def build_json_line(record: dict[str, Any]) -> str:
    return json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n"


def create_weather_record() -> dict[str, Any]:
    location = get_required_env("LOCATION")
    units = get_required_env("UNITS")
    timeout_seconds = get_request_timeout_seconds()
    api_key = get_tomorrow_api_key()
    raw_payload = fetch_realtime_weather(api_key, location, units, timeout_seconds)
    return normalize_payload(raw_payload, location, units)


def send_record_to_kinesis(record_jsonl: str, stream_name: str, region_name: str) -> dict[str, Any]:
    client = boto3.client("kinesis", region_name=region_name)
    return client.put_record(
        StreamName=stream_name,
        Data=record_jsonl.encode("utf-8"),
        PartitionKey="tomorrow-realtime",
    )


def lambda_handler(event: dict[str, Any], context: Any) -> dict[str, Any]:
    stream_name = get_required_env("KINESIS_STREAM_NAME")
    region_name = get_required_env("AWS_REGION")

    record = create_weather_record()
    record_jsonl = build_json_line(record)
    kinesis_response = send_record_to_kinesis(record_jsonl, stream_name, region_name)

    print("Producer completed: sent 1 record to Kinesis")
    return {
        "statusCode": 200,
        "records_sent": 1,
        "stream_name": stream_name,
        "sequence_number": kinesis_response.get("SequenceNumber"),
        "shard_id": kinesis_response.get("ShardId"),
    }
