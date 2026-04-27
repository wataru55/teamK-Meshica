import type { z } from "zod";

import type {
  adminUserListItemSchema,
  searchBySchema,
  userSearchInputSchema,
} from "./schemas";

export type SearchBy = z.infer<typeof searchBySchema>;
export type AdminUserListItem = z.infer<typeof adminUserListItemSchema>;
export type UserSearchInput = z.infer<typeof userSearchInputSchema>;

export type UserSearchState =
  | {
      mode: "all";
    }
  | {
      mode: "search";
      query: string;
      searchBy: SearchBy;
    };
