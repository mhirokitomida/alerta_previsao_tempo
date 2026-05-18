import importlib.util
from pathlib import Path

from dotenv import load_dotenv


PROJECT_ROOT = Path(__file__).resolve().parents[1]
PRODUCER_PATH = PROJECT_ROOT / "lambda" / "producer" / "lambda_function.py"
OUTPUT_PATH = PROJECT_ROOT / "data" / "processed" / "producer_payload_sample.jsonl"


def load_module(module_name: str, path: Path):
    spec = importlib.util.spec_from_file_location(module_name, path)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Could not load module from {path}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def main() -> None:
    load_dotenv(PROJECT_ROOT / ".env")
    load_dotenv(PROJECT_ROOT / ".secrets")

    producer = load_module("producer_lambda_function", PRODUCER_PATH)
    record = producer.create_weather_record()
    record_jsonl = producer.build_json_line(record)

    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT_PATH.write_text(record_jsonl, encoding="utf-8")

    print("Producer local test completed.")
    print(f"Sample saved to: {OUTPUT_PATH}")


if __name__ == "__main__":
    main()
