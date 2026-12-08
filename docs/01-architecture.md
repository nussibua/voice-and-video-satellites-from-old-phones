# Architecture

```
 phones (Kiosk Satellite)           Home Assistant host                 other hosts
 +--------------------+   API      +----------------------+
 | wake word on-device|----------->| Assist pipeline      |--> faster-whisper (STT)
 | mic / speaker      |<-----------| conversation triggers|--> Piper (TTS)
 | dashboard (WebView)|  select    | automations          |--> Ollama (LLM + vision)
 | intercom           |  entity    +---------+------------+
 | Sendspin player ---+------------------+   | MQTT
 +--------------------+                  v   v
        | Bluetooth                Music Assistant      Frigate (+ face recognition)
        v                          (Spotify, Audible,         ^
   BT receiver                      radio, podcasts)          | RTSP via go2rtc
                                                          door camera
```

* **Satellites:** 3 old phones (Android 12/13), always on power, kiosk launcher = Kiosk Satellite.
  Each phone becomes an `assist_satellite` plus a set of entities (screen light, dashboard-view
  `select`, screensaver timeout `number`, media player via Sendspin).
* **HA connects to the phones by mDNS hostname**, not IP: a DHCP change used to leave the integration
  "unavailable" until it was reconfigured.
* **LLM:** Ollama on a separate machine. Local intents first (`prefer_local_intents`), LLM only as fallback.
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
