import { Code, ConnectError } from "@connectrpc/connect";
import { z } from "zod";

import {
  type AdminUserListItem,
  adminUsersListSchema,
  type UserSearchInput,
  userSearchInputSchema,
} from "@/features/users/types";

const DEFAULT_USERS_API_BASE_URL = "/api/users";

type AdminUsersApi = {
  activateAdminUser: (userId: string) => Promise<void>;
  deactivateAdminUser: (userId: string) => Promise<void>;
  getAllAdminUsers: () => Promise<AdminUserListItem[]>;
  searchUsers: (input: UserSearchInput) => Promise<AdminUserListItem[]>;
};

type CreateAdminUsersApiOptions = {
  baseUrl?: string;
  fetch?: typeof fetch;
};

const usersResponseSchema = z.object({
  users: adminUsersListSchema,
});

const errorResponseSchema = z.object({
  message: z.string().min(1),
});

function trimTrailingSlash(value: string): string {
  return value.endsWith("/") ? value.slice(0, -1) : value;
}

function buildUsersApiUrl(baseUrl: string, path = ""): string {
  const trimmedBaseUrl = trimTrailingSlash(baseUrl);

  return `${trimmedBaseUrl}${path}`;
}

function resolveConnectErrorCode(status: number): Code {
  if (status === 401) {
    return Code.Unauthenticated;
  }
  if (status === 403) {
    return Code.PermissionDenied;
  }
  if (status === 400) {
    return Code.InvalidArgument;
  }

  return Code.Unavailable;
}

async function readErrorMessage(response: Response): Promise<string> {
  try {
    return errorResponseSchema.parse(await response.json()).message;
  } catch {
    return "ユーザー情報の取得に失敗しました。";
  }
}

async function assertUsersApiResponseOk(response: Response): Promise<void> {
  if (response.ok) {
    return;
  }

  throw new ConnectError(
    await readErrorMessage(response),
    resolveConnectErrorCode(response.status),
  );
}

export function createAdminUsersApi(
  options: CreateAdminUsersApiOptions = {},
): AdminUsersApi {
  const fetchImpl = options.fetch ?? fetch;
  const baseUrl = options.baseUrl ?? DEFAULT_USERS_API_BASE_URL;

  return {
    async getAllAdminUsers(): Promise<AdminUserListItem[]> {
      const response = await fetchImpl(buildUsersApiUrl(baseUrl), {
        cache: "no-store",
        credentials: "include",
      });
      await assertUsersApiResponseOk(response);

      return usersResponseSchema.parse(await response.json()).users;
    },

    async searchUsers(input: UserSearchInput): Promise<AdminUserListItem[]> {
      const parsedInput = userSearchInputSchema.parse(input);
      const response = await fetchImpl(buildUsersApiUrl(baseUrl, "/search"), {
        body: JSON.stringify(parsedInput),
        cache: "no-store",
        credentials: "include",
        headers: {
          "content-type": "application/json",
        },
        method: "POST",
      });
      await assertUsersApiResponseOk(response);

      return usersResponseSchema.parse(await response.json()).users;
    },

    async activateAdminUser(userId: string): Promise<void> {
      const response = await fetchImpl(
        buildUsersApiUrl(baseUrl, `/${encodeURIComponent(userId)}/activate`),
        {
          cache: "no-store",
          credentials: "include",
          method: "POST",
        },
      );
      await assertUsersApiResponseOk(response);
    },

    async deactivateAdminUser(userId: string): Promise<void> {
      const response = await fetchImpl(
        buildUsersApiUrl(baseUrl, `/${encodeURIComponent(userId)}/deactivate`),
        {
          cache: "no-store",
          credentials: "include",
          method: "POST",
        },
      );
      await assertUsersApiResponseOk(response);
    },
  };
}

const adminUsersApi = createAdminUsersApi();

export const {
  activateAdminUser,
  deactivateAdminUser,
  getAllAdminUsers,
  searchUsers,
} = adminUsersApi;
