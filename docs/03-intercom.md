# Intercom

Kiosk Satellite has a built-in intercom (all phones that share one intercom key can call each other).
Voice control is added with HA **conversation triggers**: the phone that heard you is identified by
`trigger.device_id`, and the call is started with the ESPHome service `esphome.<node>_intercom_call`.

Example: [`homeassistant/automations/intercom_by_voice.yaml`](../homeassistant/automations/intercom_by_voice.yaml)

Lessons:

* Use the **same sentence blueprints for every target** (9 blueprints x 3 targets instead of ~80 hand-written
  sentences) and add wake words and common mis-transcriptions as **aliases** ("Mycroft" = studio phone).
* Whisper mishears names: add typical mis-hearings as aliases and add the names to Whisper's `initial_prompt`.
* `mode: parallel`: two phones can issue commands at the same time.
* Strip filler words (`please`, `once`) from a captured `{who}` slot before the spoken reply.
* Echo / hiss / feedback on calls: see [02](02-kiosk-satellite-settings.md).
