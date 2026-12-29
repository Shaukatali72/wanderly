"""Server-only OpenAI transport. No credentials are stored in this repository."""
import json
import os
from urllib.request import Request, urlopen


def configured() -> bool:
    return bool(os.environ.get("OPENAI_API_KEY") and os.environ.get("OPENAI_MODEL"))


def json_completion(instructions: str, data: dict) -> dict:
    key = os.environ["OPENAI_API_KEY"]
    model = os.environ["OPENAI_MODEL"]
    payload = json.dumps({
        "model": model,
        "messages": [{"role": "system", "content": instructions + " Return a JSON object."},
                     {"role": "user", "content": json.dumps(data)}],
        "response_format": {"type": "json_object"},
        "max_completion_tokens": 3000,
    }).encode()
    request = Request(
        "https://api.openai.com/v1/chat/completions", data=payload,
        headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json"},
        method="POST",
    )
    with urlopen(request, timeout=30) as response:
        content = json.load(response)["choices"][0]["message"]["content"]
    result = json.loads(content)
    if not isinstance(result, dict):
        raise ValueError("Expected model JSON object")
    return result
