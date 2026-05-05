import { Code, type ConnectError } from "@connectrpc/connect";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { createAdminUsersApi } from "./adminUsers";

const users = [
  {
    departmentNames: ["CyberAgent", "AI Shift"],
    email: "meshica.taro@example.com",
    id: "user-1",
    isActive: true,
    name: "飯河 太郎",
    organizationName: "Meshica",
  },
];

function jsonResponse(body: unknown, init: ResponseInit = {}): Response {
  return new Response(JSON.stringify(body), {
    headers: {
      "content-type": "application/json",
    },
    ...init,
  });
}

describe("getAllAdminUsers", () => {
  const fetchMock = vi.fn();
  const api = createAdminUsersApi({ fetch: fetchMock });

  beforeEach(() => {
    fetchMock.mockReset();
  });

  it("[正常系] /api/users の結果をAdminUserListItemの配列として返す", async () => {
    fetchMock.mockResolvedValue(jsonResponse({ users }));

    await expect(api.getAllAdminUsers()).resolves.toEqual(users);
    expect(fetchMock).toHaveBeenCalledWith(
      "/api/users",
      expect.objectContaining({
        cache: "no-store",
        credentials: "include",
      }),
    );
  });
});

describe("searchUsers", () => {
  const fetchMock = vi.fn();
  const api = createAdminUsersApi({ fetch: fetchMock });

  beforeEach(() => {
    fetchMock.mockReset();
  });

  it("[正常系] UserSearchInputを/api/users/searchへ送信する", async () => {
    fetchMock.mockResolvedValue(jsonResponse({ users: [] }));

    await api.searchUsers({
      query: "飯河 太郎",
      searchBy: "name",
    });

    const [, init] = fetchMock.mock.calls[0] ?? [];
    expect(fetchMock).toHaveBeenCalledWith(
      "/api/users/search",
      expect.objectContaining({
        method: "POST",
      }),
    );
    expect(JSON.parse(String(init?.body))).toEqual({
      query: "飯河 太郎",
      searchBy: "name",
    });
  });

  it("[正常系] userId検索を/api/users/searchへ送信する", async () => {
    fetchMock.mockResolvedValue(jsonResponse({ users: [] }));

    await api.searchUsers({
      query: " user-1 ",
      searchBy: "userId",
    });

    const [, init] = fetchMock.mock.calls[0] ?? [];

    expect(JSON.parse(String(init?.body))).toEqual({
      query: "user-1",
      searchBy: "userId",
    });
  });
});

describe("activateAdminUser / deactivateAdminUser", () => {
  const fetchMock = vi.fn();
  const api = createAdminUsersApi({ fetch: fetchMock });

  beforeEach(() => {
    fetchMock.mockReset();
    fetchMock.mockResolvedValue(new Response(null, { status: 204 }));
  });

  it("[正常系] ActivateとDeactivateをBFF endpointへ送信する", async () => {
    await api.activateAdminUser("user-1");
    await api.deactivateAdminUser("user-2");

    expect(fetchMock).toHaveBeenNthCalledWith(
      1,
      "/api/users/user-1/activate",
      expect.objectContaining({ method: "POST" }),
    );
    expect(fetchMock).toHaveBeenNthCalledWith(
      2,
      "/api/users/user-2/deactivate",
      expect.objectContaining({ method: "POST" }),
    );
  });
});

describe("BFF error", () => {
  const fetchMock = vi.fn();
  const api = createAdminUsersApi({ fetch: fetchMock });

  beforeEach(() => {
    fetchMock.mockReset();
  });

  it("[異常系] 401はConnectErrorのUnauthenticatedとして扱う", async () => {
    fetchMock.mockResolvedValue(
      jsonResponse({ message: "Authentication required" }, { status: 401 }),
    );

    await expect(api.getAllAdminUsers()).rejects.toMatchObject({
      code: Code.Unauthenticated,
      rawMessage: "Authentication required",
    } satisfies Partial<ConnectError>);
  });
});
