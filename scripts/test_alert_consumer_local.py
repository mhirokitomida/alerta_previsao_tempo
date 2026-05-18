import base64
import importlib.util
from pathlib import Path

from dotenv import load_dotenv


PROJECT_ROOT = Path(__file__).resolve().parents[1]
CONSUMER_PATH = PROJECT_ROOT / "lambda" / "alert_consumer" / "lambda_function.py"
INPUT_PATH = PROJECT_ROOT / "data" / "processed" / "producer_payload_sample.jsonl"


def load_module(module_name: str, path: Path):
    spec = importlib.util.spec_from_file_location(module_name, path)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Could not load module from {path}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def build_fake_kinesis_event(jsonl_payload: str) -> dict:
    encoded_payload = base64.b64encode(jsonl_payload.encode("utf-8")).decode("utf-8")
    return {
        "Records": [
            {
                "eventSource": "aws:kinesis",
                "eventName": "aws:kinesis:record",
                "kinesis": {
                    "partitionKey": "tomorrow-realtime",
                    "sequenceNumber": "local-sequence-number",
                    "data": encoded_payload,
                    "kinesisSchemaVersion": "1.0",
                },
            }
        ]
    }


def main() -> None:
    load_dotenv(PROJECT_ROOT / ".env")
    load_dotenv(PROJECT_ROOT / ".secrets")

    if not INPUT_PATH.exists():
        raise FileNotFoundError(
            f"Missing producer sample at {INPUT_PATH}. Run scripts/test_producer_local.py first."
        )

    jsonl_payload = INPUT_PATH.read_text(encoding="utf-8")
    event = build_fake_kinesis_event(jsonl_payload)

    consumer = load_module("alert_consumer_lambda_function", CONSUMER_PATH)
    result = consumer.process_event(event, publish_to_sns=False)

    print("Alert consumer local test completed.")
    print(f"Result: {result}")


if __name__ == "__main__":
    main()
