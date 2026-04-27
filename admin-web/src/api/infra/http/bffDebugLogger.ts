type BffDebugMetadata = Record<
  string,
  boolean | number | string | null | undefined
>;

function isBffDebugLogEnabled(): boolean {
  return process.env.ADMIN_BFF_DEBUG_LOG === "true";
}

function cleanMetadata(metadata: BffDebugMetadata): BffDebugMetadata {
  return Object.fromEntries(
    Object.entries(metadata).filter(([, value]) => value !== undefined),
  );
}

export function maskForLog(value: string | null | undefined): string | null {
  if (!value) {
    return null;
  }

  if (value.length <= 10) {
    return `${value.slice(0, 2)}***`;
  }

  return `${value.slice(0, 6)}...${value.slice(-4)}`;
}

export function getEmailDomainForLog(value: unknown): string | null {
  if (typeof value !== "string") {
    return null;
  }

  const [, domain] = value.split("@");
  return domain?.trim().toLowerCase() || null;
}

export function logBffDebugEvent(
  event: string,
  metadata: BffDebugMetadata = {},
): void {
  if (!isBffDebugLogEnabled()) {
    return;
  }

  console.info(`[admin-web:bff] ${event}`, cleanMetadata(metadata));
}

export function logBffDebugError(
  event: string,
  error: unknown,
  metadata: BffDebugMetadata = {},
): void {
  if (!isBffDebugLogEnabled()) {
    return;
  }

  console.warn(
    `[admin-web:bff] ${event}`,
    cleanMetadata({
      ...metadata,
      errorMessage: error instanceof Error ? error.message : String(error),
      errorName: error instanceof Error ? error.name : typeof error,
    }),
  );
}
