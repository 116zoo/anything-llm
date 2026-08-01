jest.mock("../../utils/http", () => ({
  reqBody: (request) => request.body,
}));
jest.mock("../../endpoints/utils", () => ({
  getModelTag: jest.fn(),
}));
jest.mock("../../models/mobileDevice", () => ({
  MobileDevice: {
    platform: "server",
    delete: jest.fn(),
  },
}));
jest.mock("../../models/workspace", () => ({
  Workspace: {
    get: jest.fn(),
    getWithUser: jest.fn(),
  },
}));
jest.mock("../../models/workspaceChats", () => ({
  WorkspaceChats: {
    markThreadHistoryInvalidV2: jest.fn(),
  },
}));
jest.mock("../../models/workspaceThread", () => ({
  WorkspaceThread: {
    new: jest.fn(),
  },
}));
jest.mock("../../utils/chats/apiChatHandler", () => ({
  ApiChatHandler: {
    streamChat: jest.fn(),
  },
}));
jest.mock("../../utils/prisma", () => ({
  workspace_threads: {
    findFirst: jest.fn(),
    findMany: jest.fn(),
    count: jest.fn(),
  },
  workspace_chats: {
    findMany: jest.fn(),
    count: jest.fn(),
  },
}));

const { Workspace } = require("../../models/workspace");
const { ApiChatHandler } = require("../../utils/chats/apiChatHandler");
const { handleMobileCommand } = require("../../endpoints/mobile/utils");

describe("mobile command contract", () => {
  it("stream-chat passes no attachments in V1", async () => {
    Workspace.get.mockResolvedValue({ id: 1, slug: "research" });
    ApiChatHandler.streamChat.mockResolvedValue();

    const request = {
      params: { command: "stream-chat" },
      body: {
        workspaceSlug: "research",
        message: "Hello",
      },
    };
    const response = {
      locals: {},
      setHeader: jest.fn(),
      flushHeaders: jest.fn(),
      end: jest.fn(),
      status: jest.fn().mockReturnThis(),
      json: jest.fn(),
    };

    await handleMobileCommand(request, response);

    expect(ApiChatHandler.streamChat).toHaveBeenCalledWith(
      expect.objectContaining({
        attachments: [],
        mode: "chat",
        message: "Hello",
      })
    );
    expect(response.setHeader).toHaveBeenCalledWith(
      "Content-Type",
      "text/event-stream"
    );
  });
});
