# Mobile Server Contract

AnythingLLM mobile clients use `/api/mobile` to register, authenticate, and send workspace chat commands.

## V1 Capabilities

`GET /api/mobile/capabilities` requires an approved mobile device token and returns:

```json
{
  "platform": "server",
  "contractVersion": 1,
  "deviceOs": ["android", "ios"],
  "supportsAttachments": false,
  "supportsLocalKnowledgeSync": false
}
```

V1 mobile chat uses `/api/mobile/send/stream-chat` and does not accept mobile-local file attachments or mobile-local folder context.
