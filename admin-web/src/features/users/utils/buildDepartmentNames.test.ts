import { describe, expect, it } from "vitest";

import type { Department } from "@/gen/public/admin/v1/admin_pb";
import { buildDepartmentNames } from "./buildDepartmentNames";

function createDepartment(
  id: string,
  name: string,
  parentId?: string,
): Department {
  return {
    id,
    name,
    parentId,
  } as Department;
}

describe("buildDepartmentNames", () => {
  it("[正常系] ルートから末端の順で部門名を返す", () => {
    const departments = [
      createDepartment("child-1", "AI Worker", "parent"),
      createDepartment("parent", "AI Shift"),
      createDepartment("child-2", "VoiceAgent", "child-1"),
    ];

    expect(buildDepartmentNames(departments)).toEqual([
      "AI Shift",
      "AI Worker",
      "VoiceAgent",
    ]);
  });

  it("[正常系] 複数の末端部門が同じ親を持つ場合も親部門名を重複させない", () => {
    const departments = [
      createDepartment("parent", "AI Shift"),
      createDepartment("child-1", "AI Worker", "parent"),
      createDepartment("child-2", "VoiceAgent", "parent"),
    ];

    expect(buildDepartmentNames(departments)).toEqual([
      "AI Shift",
      "AI Worker",
      "VoiceAgent",
    ]);
  });

  it("[正常系] ルートのみの部門が存在する場合も部門名を返す", () => {
    const departments = [createDepartment("parent", "AI Shift")];

    expect(buildDepartmentNames(departments)).toEqual(["AI Shift"]);
  });

  it("[正常系] 部門が存在しない場合は空配列を返す", () => {
    const departments: Department[] = [];

    expect(buildDepartmentNames(departments)).toEqual([]);
  });

  it("[正常系] 親部門が存在しない場合は末端部門名のみを返す", () => {
    const departments = [
      createDepartment("child-1", "AI Worker", "parent"),
      createDepartment("child-2", "VoiceAgent", "child-1"),
    ];

    expect(buildDepartmentNames(departments)).toEqual([
      "AI Worker",
      "VoiceAgent",
    ]);
  });

  it("[正常系] 部門が循環参照している場合は空配列を返す", () => {
    const departments = [
      createDepartment("parent", "AI Shift", "child-3"),
      createDepartment("child-1", "AI Worker", "parent"),
      createDepartment("child-2", "VoiceAgent", "child-1"),
      createDepartment("child-3", "AI Shift", "child-2"),
    ];

    expect(buildDepartmentNames(departments)).toEqual([]);
  });
});
