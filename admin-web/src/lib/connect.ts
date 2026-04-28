import type { Transport } from "@connectrpc/connect";
import { createConnectTransport } from "@connectrpc/connect-web";
import { z } from "zod";

const DEFAULT_API_BASE_URL = "http://localhost:8080";
const apiBaseUrlSchema = z.string().trim().url();

function trimTrailingSlash(value: string): string {
  return value.endsWith("/") ? value.slice(0, -1) : value;
}

const connectFetch: typeof fetch = (input, init) =>
  fetch(input, {
    ...init,
    credentials: "include",
  });

export const connectApiBaseUrl = trimTrailingSlash(
  process.env.NEXT_PUBLIC_API_BASE_URL ?? DEFAULT_API_BASE_URL,
);

type CreateAppConnectTransportOptions = {
  baseUrl?: string;
  fetch?: typeof fetch;
};

function resolveConnectFetch(fetchOverride?: typeof fetch): typeof fetch {
  return fetchOverride ?? connectFetch;
}

function validateConnectApiBaseUrl(baseUrl: string): string {
  return apiBaseUrlSchema.parse(trimTrailingSlash(baseUrl));
}

export function createAppConnectTransport(
  options: CreateAppConnectTransportOptions = {},
): Transport {
  return createConnectTransport({
    baseUrl: validateConnectApiBaseUrl(options.baseUrl ?? connectApiBaseUrl),
    fetch: resolveConnectFetch(options.fetch),
  });
}

export const connectTransport = createAppConnectTransport();
