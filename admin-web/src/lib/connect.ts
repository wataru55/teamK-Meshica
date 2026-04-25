import type { Transport } from "@connectrpc/connect";
import { createConnectTransport } from "@connectrpc/connect-web";
import { z } from "zod";

import { readAdminAuthSession } from "@/features/auth/utils";

const DEFAULT_API_BASE_URL = "http://localhost:8080";
const MESHICA_CLIENT_TYPE_HEADER = "X-Meshica-Client-Type";
const MESHICA_CLIENT_TYPE = "web";
const apiBaseUrlSchema = z.string().trim().url();

function trimTrailingSlash(value: string): string {
  return value.endsWith("/") ? value.slice(0, -1) : value;
}

export const connectApiBaseUrl = trimTrailingSlash(
  process.env.NEXT_PUBLIC_API_BASE_URL ?? DEFAULT_API_BASE_URL,
);

type CreateAppConnectTransportOptions = {
  baseUrl?: string;
  fetch?: typeof fetch;
  getAccessToken?: () => string | null;
};

function createAppConnectFetch(
  options: CreateAppConnectTransportOptions, // NOTE: optionsはテストでのみ使用する
): typeof fetch {
  const fetchImpl = options.fetch ?? fetch;

  return (input, init) => {
    const headers = new Headers(
      init?.headers ??
        (typeof Request !== "undefined" && input instanceof Request
          ? input.headers
          : undefined),
    );
    const accessToken = options.getAccessToken?.();

    if (accessToken && !headers.has("authorization")) {
      headers.set("authorization", `Bearer ${accessToken}`);
    }

    if (!headers.has(MESHICA_CLIENT_TYPE_HEADER)) {
      headers.set(MESHICA_CLIENT_TYPE_HEADER, MESHICA_CLIENT_TYPE);
    }

    return fetchImpl(input, {
      ...init,
      credentials: "include",
      headers,
    });
  };
}

function validateConnectApiBaseUrl(baseUrl: string): string {
  return apiBaseUrlSchema.parse(trimTrailingSlash(baseUrl));
}

export function createAppConnectTransport(
  options: CreateAppConnectTransportOptions = {},
): Transport {
  return createConnectTransport({
    baseUrl: validateConnectApiBaseUrl(options.baseUrl ?? connectApiBaseUrl),
    fetch: createAppConnectFetch(options),
  });
}

export const connectTransport = createAppConnectTransport({
  getAccessToken: () => readAdminAuthSession()?.accessToken ?? null,
});
