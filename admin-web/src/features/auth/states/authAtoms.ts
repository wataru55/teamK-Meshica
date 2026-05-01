import { atom } from "jotai";

import type { AdminAuthState } from "@/features/auth/types";

export const adminAuthStateAtom = atom<AdminAuthState>({ status: "loading" });
