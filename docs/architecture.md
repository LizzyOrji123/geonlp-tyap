# Architecture

## Scope

The prototype separates geofence selection from platform integrations. `src/geofence_service.dart` is dependency-free Dart: it models coordinates and circular geofences, calculates great-circle distance, and chooses the smallest matching geofence (breaking ties by ID). The returned geofence contains prompt IDs for the app to use when presenting a queue. The selection function does not request location, persist coordinates, or display prompts.

`src/audio_capture_service.dart` is a thin consent-gated boundary around an `AudioRecorderAdapter`. A Flutter host app must implement the adapter with a maintained platform plugin and handle the operating system's microphone permission and lifecycle requirements. The service does not store audio or participant metadata.

## Proposed field workflow

1. Before collection, load field-approved configuration into the device using a controlled channel. `assets/geofences.json` is intentionally empty; its geofence entries should include a stable ID, label, latitude, longitude, radius in meters, and prompt IDs. Do not store private production coordinates in this public repository.
2. Explain location use and obtain the applicable permission. Prefer foreground, short-lived location samples; request background access only if the approved protocol truly requires it.
3. Reject or defer samples whose accuracy is insufficient for the configured radius. Avoid recording a continuous location trail. Do not treat entry into a geofence as consent to participate or to record.
4. On a match, switch the visible prompt queue. On exit or loss of a reliable fix, return to a neutral queue. The current Dart helper selects the smallest containing radius; product policy for overlapping areas should be reviewed with field facilitators.
5. Ask for separate audio-recording consent before starting capture. Make it possible to decline, pause, or stop without penalty.
6. Keep capture offline when necessary, minimize stored metadata, encrypt data at rest and in transit, and restrict access. Define retention, deletion, and incident-response procedures before any collection.
7. Review consent and metadata before export. Only share data through a community-approved process and in the formats required by the receiving project or dataset.

## Data flow

```text
Approved configuration -> location permission -> location sample
    -> geofence selection -> context-specific prompt queue
    -> separate recording consent -> platform audio adapter
    -> local review -> approved export / downstream dataset pipeline
```

Do not upload precise device locations as training metadata by default. If a location-derived context is necessary, prefer a broad domain label (for example, `market`) over coordinates, and assess re-identification risk with community reviewers.

## Integration work remaining

- Flutter application shell and accessible facilitator UI.
- Platform location adapter with permission, accuracy, and lifecycle handling.
- Platform audio adapter, safe file naming, and storage encryption.
- Configuration validation and a community-approved prompt-management process.
- Offline queue, controlled synchronization, export validation, and deletion support.
- Tests for geofence boundaries, overlapping matches, poor accuracy, permission denial, and recording-consent flows.
