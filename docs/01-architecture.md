# Architecture

![Architecture overview](img/architecture.svg)

The diagram in text form: phones talk to Home Assistant, Home Assistant asks Ollama for the language
models, Frigate reports door events to Home Assistant over MQTT, and Home Assistant switches the phones' dashboards.

* **Satellites:** 3 old phones (Android 12/13), always on power, kiosk launcher = Kiosk Satellite.
  Each phone becomes an `assist_satellite` plus a set of entities (screen light, dashboard-view
  `select`, screensaver timeout `number`, media player via Sendspin).
* **HA connects to the phones by mDNS hostname**, not IP: a DHCP change used to leave the integration
  "unavailable" until it was reconfigured.
* **LLM:** Ollama in its own container on the same host (a separate machine works too). Local intents first (`prefer_local_intents`), LLM only as fallback.
* **Everything stays local.** No cloud STT/TTS/LLM.

## Entities per phone (names are examples)

| Purpose | Entity |
|---|---|
| Satellite | `assist_satellite.satellite_living_assist_satellite` |
| Screen on / brightness | `light.satellite_living_screen` |
| Which dashboard view is shown | `select.satellite_living_dashboard_view` |
| Screensaver timeout | `number.satellite_living_screensaver_timeout` |
| Player (Sendspin) | `media_player.satellite_living` |
| Intercom call service | `esphome.<node>_intercom_call` |
