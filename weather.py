"""
Fetch current weather (temp °C, humidity %) via OpenWeatherMap and log to file.
Env vars:
  OPENWEATHER_API_KEY (required)
  CITY (default: London)
  UNITS (default: metric)  # 'metric' -> °C
Log file: ./logs/weather.log
"""
import os, sys, json, time
from datetime import datetime

try:
    import requests  # type: ignore
except Exception as e:
    sys.stderr.write("The 'requests' package is required. Install with: pip install requests\n")
    raise

LOG_DIR = os.path.join(os.path.dirname(__file__), "logs")
os.makedirs(LOG_DIR, exist_ok=True)
LOG_FILE = os.path.join(LOG_DIR, "weather.log")

def log(msg: str) -> None:
    ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    with open(LOG_FILE, "a", encoding="utf-8") as f:
        f.write(f"{ts} - {msg}\n")

def main() -> int:
    api_key = os.getenv("OPENWEATHER_API_KEY")
    if not api_key:
        log("Error: OPENWEATHER_API_KEY not set")
        return 2
    city = os.getenv("CITY", "London")
    units = os.getenv("UNITS", "metric")

    url = "https://api.openweathermap.org/data/2.5/weather"
    try:
        resp = requests.get(url, params={"q": city, "appid": api_key, "units": units}, timeout=15)
        if resp.status_code != 200:
            log(f"Error: HTTP {resp.status_code} - {resp.text[:200]}")
            return 1
        data = resp.json()
        main = data.get("main", {})
        temp = main.get("temp")
        humidity = main.get("humidity")
        if temp is None or humidity is None:
            log(f"Error: Missing fields in response: {json.dumps(data)[:200]}")
            return 1
        # Ensure Celsius logging regardless of units by converting if needed
        if units == "imperial":
            temp_c = (temp - 32) * 5.0/9.0
        elif units == "standard":
            temp_c = temp - 273.15
        else:
            temp_c = temp
        log(f"Temp: {temp_c:.1f}°C, Humidity: {humidity}% (city={city})")
        return 0
    except Exception as e:
        log(f"Exception: {e!r}")
        return 1

if __name__ == "__main__":
    sys.exit(main())
