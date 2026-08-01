# AnythingLLM Mobile V1

This Flutter app pairs with an existing AnythingLLM server through the `/api/mobile` API.

## Manual Smoke Test

1. Start AnythingLLM server and frontend.
2. Open AnythingLLM mobile connection settings from the web UI.
3. Copy or scan the connection URL.
4. Launch the Flutter app on an iOS simulator, Android emulator, or device.
5. Submit the connection URL and device name.
6. Approve the device in AnythingLLM web settings.
7. Confirm the app can authenticate, list workspaces, open a workspace, create a thread, and stream chat.

V1 does not include local folder ingestion, Xberg extraction, OCR, transcription, translation, summary, or local Gemma.
