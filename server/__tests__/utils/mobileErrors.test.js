const { mobileError } = require("../../endpoints/mobile/errors");

describe("mobileError", () => {
  it("returns status and stable error body", () => {
    const response = {
      status: jest.fn().mockReturnThis(),
      json: jest.fn(),
    };

    mobileError(response, 400, "device_not_approved", "Device not approved");

    expect(response.status).toHaveBeenCalledWith(400);
    expect(response.json).toHaveBeenCalledWith({
      error: "Device not approved",
      code: "device_not_approved",
    });
  });
});
