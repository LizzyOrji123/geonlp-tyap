# Geofencing for In-Situ Tyap Language Data Collection

A privacy-conscious prototype for context-aware language data collection in Southern Kaduna, Nigeria. A facilitator's project device can use software-defined geofences to select a prompt queue suited to a field setting, such as a market or transport hub. This repository is a starting point for community-led design and technical prototyping; it is not a production data-collection app.

## Project flow

1. A facilitator receives a clear explanation of location and recording practices and gives the required consent.
2. The device evaluates an authorized location sample against locally configured geofences.
3. When a geofence is selected, the app can present its configured prompt queue.
4. Audio capture is started only with separate, explicit recording consent.
5. Any resulting records are prepared for review before transfer or sharing.

## Repository map

- [`assets/geofences.json`](assets/geofences.json) — geofence configuration placeholder. No real site coordinates or prompts are published in this scaffold.
- [`assets/wireframes/`](assets/wireframes/) — starter flow diagram and notes for UI exports.
- [`docs/architecture.md`](docs/architecture.md) — proposed geofencing and data pipeline.
- [`docs/ethics_and_consent.md`](docs/ethics_and_consent.md) — consent, governance, and compensation considerations.
- [`docs/sample_schema.jsonl`](docs/sample_schema.jsonl) — illustrative JSONL record shape; it contains no real participant data or audio.
- [`src/geofence_service.dart`](src/geofence_service.dart) — dependency-free geofence selection logic.
- [`src/audio_capture_service.dart`](src/audio_capture_service.dart) — consent-gated service boundary for a platform recorder adapter.
- [`LICENSE`](LICENSE) — MIT for code; CC BY 4.0 for documentation and sample data.

## Privacy and field-data warning

This is a public repository. Exact coordinates can identify sensitive community locations, and prompts or recordings can reveal personal or culturally sensitive information. Do not commit real geofence coordinates, participant data, transcripts, or audio here. Populate field configuration only through an approved, access-controlled process after consultation and consent; keep production data out of public source control.

The included geofence list is intentionally empty. The examples are not field instructions, approved prompts, or evidence of community authorization. Confirm governance, language data practices, and any ACDA-related review with the appropriate community representatives before field use.

## Prototype status

The Dart files provide small, platform-independent building blocks, not a complete Flutter application. A Flutter app still needs a UI, platform-specific location and audio adapters, permission handling, secure storage, offline synchronization, and tests on target devices. See [the architecture notes](docs/architecture.md) before integrating plugins or collecting data.

## License

Code is provided under the MIT License. Documentation and sample data are provided under CC BY 4.0. See [`LICENSE`](LICENSE) for details.
