from pathlib import Path
import os

from dotenv import load_dotenv
from openai import OpenAI


ROOT = Path(__file__).resolve().parents[1]
load_dotenv(ROOT / ".env")

host = os.getenv("HOST", "127.0.0.1")
port = os.getenv("PORT", "8000")
model = os.getenv("SERVED_MODEL_NAME", "local-model")
api_key = os.getenv("OPENAI_API_KEY", "local-dev-key")

client = OpenAI(
    base_url=f"http://{host}:{port}/v1",
    api_key=api_key,
)

response = client.chat.completions.create(
    model=model,
    messages=[
        {
            "role": "system",
            "content": "You are a concise local coding assistant.",
        },
        {
            "role": "user",
            "content": "In two short bullets, explain what vLLM is and why an OpenAI-compatible API is useful.",
        },
    ],
    temperature=0.2,
    max_tokens=180,
)

print(response.choices[0].message.content)
