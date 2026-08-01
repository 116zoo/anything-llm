jest.mock("../../endpoints/mobile/utils", () => ({
  SUPPORTED_MOBILE_COMMANDS: [
    "workspaces",
    "workspace-content",
    "model-tag",
    "reset-chat",
    "new-thread",
    "stream-chat",
    "unregister-device",
  ],
}));
jest.mock("../../models/mobileDevice", () => ({
  MobileDevice: {
    platform: "server",
    validDeviceOs: ["android", "ios"],
  },
}));

const { mobileCapabilities } = require("../../endpoints/mobile/capabilities");

describe("mobileCapabilities", () => {
  it("reports V1 mobile capabilities", () => {
    expect(mobileCapabilities()).toEqual({
      platform: "server",
      contractVersion: 1,
      deviceOs: ["android", "ios"],
      commands: [
        "workspaces",
        "workspace-content",
        "model-tag",
        "reset-chat",
        "new-thread",
        "stream-chat",
        "unregister-device",
      ],
      supportsAttachments: false,
      supportsLocalKnowledgeSync: false,
    });
  });
});
