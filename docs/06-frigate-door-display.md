# Door camera: wake the displays on motion, and "Who was at the door?"

Two features built on one Frigate camera (door/carport) with person detection and face recognition.

## A) Satellite displays wake up on motion

Automation: [`carport_motion_wake_displays.yaml`](../homeassistant/automations/carport_motion_wake_displays.yaml)

1. Trigger: Frigate `motion` or `person occupancy` binary sensor turns on (only 06:00-22:00).
2. Rain/snow guard: if the weather is rainy/snowy, only the **person** trigger counts (flakes and drops are "motion").
3. For each satellite: raise the screensaver timeout (180 s), turn the screen light on, and switch the
   **dashboard view** through the `select.<phone>_dashboard_view` entity to the live-camera view.
   Using the `select` takes ~3 s; opening a URL took >10 s.
4. Wait until motion and person are off (max 90 s), then +20 s, then fire the event `satellites_camera_back`.
5. A second automation ([`satellites_back_to_intercom.yaml`](../homeassistant/automations/satellites_back_to_intercom.yaml))
   is the **only** place that switches phones back to their home view, and only phones still on the camera view
   (never a phone someone is using for something else).

`mode: restart` so new motion extends the display time.

## B) "Who was at the door last?"

Pieces:

| Piece | What it does |
|---|---|
| [`carport_person_photo_description.yaml`](../homeassistant/automations/carport_person_photo_description.yaml) | On a new Frigate person event (MQTT `frigate/events`, type `new`): snapshot (alternating `person_a/b.jpg` so a false alarm never overwrites the last real photo), a **vision LLM** describes the person in one short sentence, result stored in `input_text`s. 2 min cooldown. |
| [`carport_face_name_mirror.yaml`](../homeassistant/automations/carport_face_name_mirror.yaml) | When Frigate later adds a face name (`sub_label`) to **the same event id**, prefix the description with the name. Event-id matching instead of a time window avoids attaching a name to the wrong photo. |
| [`last_person_by_voice.yaml`](../homeassistant/automations/last_person_by_voice.yaml) | Conversation trigger ("who was at the door last?"). Replies "Today at 14:32: Name: woman in dark clothes carrying bags" and shows the photo on the phone that was asked. The phone returns to its home view after 30 s. |

The photos live in a protected media folder (needs login), not in `/config/www`.

## Frigate settings that mattered ([`config.example.yml`](../frigate/config.example.yml))

* **Detect on the main stream** (2304x1296), not a 1280x720 sub stream: faces were only ~40x50 px there
  and almost nothing was recognised by name.
* `face_recognition.model_size: large` (ArcFace). Needs RAM: it was OOM-killed three times inside a
  3 GB container limit while I ran extra face-mining scripts **in the Frigate container**. Run such jobs in a separate container.
* Person `min_area` 16000 and motion `contour_area` 50 / `threshold` 35 against insects in IR light.
* Do not override person `min_score`/`threshold`: the CPU model scores real people and insects alike (0.6-0.83);
  overrides switched detection off completely.
* VAAPI hardware acceleration on the iGPU.

## Training the face library (what went wrong)

* A person seen **from behind** was recognised as another household member with **score 1.0**.
  Cause: 3 blurry night-IR "faces" (< 1 KB, no recognisable features) in that person's training folder.
  Such images match almost anything. Delete anything that is not clearly a frontal face; check the file sizes first.
* Good source for training crops: your photo library (e.g. Immich) - frontal faces, >= ~200 px box,
  sunglasses-free, recent. Take **no children's photos** if the person is now an adult; the camera sees
  the adult face.
* Events with no visible face should stay "unknown" rather than get a wrong name.
* Frigate keeps only the last 200 recognition attempts in `train/`; mine events you care about soon.

## Privacy

Face data is biometric. Keep the library, snapshots and descriptions local, protected by login, and out of this repo.
