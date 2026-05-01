import type { Transport } from "@connectrpc/connect";
import { z } from "zod";

import { createAppConnectTransport } from "@/lib/connect";

const DEFAULT_BACKEND_CONNECT_BASE_URL = "http://localhost:8080";
const backendConnectBaseUrlSchema = z.string().trim().url();
type BackendConnectEnvInput = Record<string, string | undefined>;

function trimTrailingSlash(value: string): string {
  return value.endsWith("/") ? value.slice(0, -1) : value;
}

function readBackendConnectBaseUrl(
  env: BackendConnectEnvInput = process.env,
): string {
  return trimTrailingSlash(
    backendConnectBaseUrlSchema.parse(
      env.ADMIN_WEB_API_BASE_URL ??
        env.NEXT_PUBLIC_API_BASE_URL ??
        DEFAULT_BACKEND_CONNECT_BASE_URL,
    ),
  );
}

export function createBackendConnectTransport(): Transport {
  return createAppConnectTransport({
    baseUrl: readBackendConnectBaseUrl(),
    fetch,
  });
}
