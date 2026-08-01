jest.mock("../../utils/prisma", () => ({
  desktop_mobile_devices: {
    create: jest.fn(),
  },
}));
jest.mock("uuid", () => ({ v4: jest.fn(() => "device-token") }), {
  virtual: true,
});
jest.mock("ip", () => ({ address: jest.fn(() => "192.168.1.10") }), {
  virtual: true,
});

const prisma = require("../../utils/prisma");
const { MobileDevice } = require("../../models/mobileDevice");

describe("MobileDevice", () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it("allows iOS devices to register", async () => {
    prisma.desktop_mobile_devices.create.mockResolvedValue({
      id: 1,
      deviceName: "iPhone",
      deviceOs: "ios",
      token: "device-token",
      approved: false,
      userId: null,
    });

    const result = await MobileDevice.create({
      deviceOs: "ios",
      deviceName: "iPhone",
      userId: null,
    });

    expect(result.error).toBeNull();
    expect(prisma.desktop_mobile_devices.create).toHaveBeenCalledWith({
      data: expect.objectContaining({
        deviceName: "iPhone",
        deviceOs: "ios",
        userId: null,
      }),
    });
  });

  it("still rejects unsupported mobile operating systems", async () => {
    const result = await MobileDevice.create({
      deviceOs: "windows-phone",
      deviceName: "Unsupported",
      userId: null,
    });

    expect(result.device).toBeNull();
    expect(result.error).toBe("Invalid device OS - windows-phone");
    expect(prisma.desktop_mobile_devices.create).not.toHaveBeenCalled();
  });
});
