jest.mock("../../utils/middleware/validatedRequest", () => ({
  validatedRequest: (_request, _response, next) => next(),
}));
jest.mock("../../utils/middleware/multiUserProtected", () => ({
  flexUserRoleValid: () => (_request, _response, next) => next(),
  ROLES: { admin: "admin" },
}));
jest.mock("../../utils/http", () => ({
  reqBody: (request) => request.body,
}));
jest.mock("../../endpoints/mobile/middleware", () => ({
  validDeviceToken: (_request, response, next) => {
    response.locals.device = { id: 1, approved: true };
    next();
  },
  validRegistrationToken: (_request, _response, next) => next(),
}));
jest.mock("../../endpoints/mobile/utils", () => ({
  handleMobileCommand: jest.fn(),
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
    connectionURL: () => "/api/mobile?t=temp123",
    get: jest.fn(),
    delete: jest.fn(),
    update: jest.fn(),
    where: jest.fn().mockResolvedValue([]),
    create: jest.fn().mockResolvedValue({
      device: { token: "device-token" },
      error: null,
    }),
  },
}));

const { mobileEndpoints } = require("../../endpoints/mobile");

function createAppRecorder() {
  const routes = [];
  return {
    routes,
    get(path, middleware, handler) {
      routes.push({ method: "GET", path, middleware, handler });
    },
    post(path, middleware, handler) {
      routes.push({ method: "POST", path, middleware, handler });
    },
    delete(path, middleware, handler) {
      routes.push({ method: "DELETE", path, middleware, handler });
    },
  };
}

describe("mobileEndpoints contract", () => {
  it("registers the V1 capabilities endpoint", () => {
    const app = createAppRecorder();
    mobileEndpoints(app);

    expect(app.routes).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          method: "GET",
          path: "/mobile/capabilities",
        }),
      ])
    );
  });
});
