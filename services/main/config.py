import json
import asyncio
import os

DATA_CONFIG = None

# Secrets are read from environment variables, never from config.json.
SECRET_ENV_KEYS = ("SECRET_KEY", "SENDER_PASSWORD")


def apply_env_secrets(config):
    missing = [key for key in SECRET_ENV_KEYS if not os.environ.get(key)]
    if missing:
        raise RuntimeError(f"Missing environment variables: {', '.join(missing)}")

    for section in config.values():
        if isinstance(section, dict):
            for key in SECRET_ENV_KEYS:
                if key in section:
                    section[key] = os.environ[key]


async def load_config():
    global DATA_CONFIG
    try:
        with open("config.json", "r", encoding="utf-8") as f:
            config = json.load(f)
        apply_env_secrets(config)
        DATA_CONFIG = config
        print("Config loaded successfully")
    except Exception as e:
        print("Error loading config:", e)
        raise e

def get_config():
    if DATA_CONFIG is None:
        raise Exception("Config not loaded yet. Call load_config() first.")
    return DATA_CONFIG
