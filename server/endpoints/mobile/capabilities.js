const { MobileDevice } = require("../../models/mobileDevice");
const { SUPPORTED_MOBILE_COMMANDS } = require("./utils");

function mobileCapabilities() {
  return {
    platform: MobileDevice.platform,
    contractVersion: 1,
    deviceOs: MobileDevice.validDeviceOs,
    commands: SUPPORTED_MOBILE_COMMANDS,
    supportsAttachments: false,
    supportsLocalKnowledgeSync: false,
  };
}

module.exports = { mobileCapabilities };
