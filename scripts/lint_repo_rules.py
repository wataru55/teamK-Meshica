#!/usr/bin/env python3
"""
Repository architecture linter — hackathon / team-dev edition.

参考:
  - https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents
  - https://openai.com/zh-Hans-CN/index/harness-engineering/
  両記事の共通メッセージ: 「境界を強制し、実装の詳細は微管理しない」
"""

from __future__ import annotations

import ast
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent

# ────────────────────────────────────────────────────────────
# このリポジトリは mobile / backend / ml の3領域で構成される。
# 各領域は独立して開発し、他領域の内部実装に直接依存しない。
# ────────────────────────────────────────────────────────────
AREAS = ["backend", "ml", "mobile"]

# 各領域の src/ と providers/ パス
AREA_SRC: dict[str, Path] = {a: ROOT / a / "src" for a in AREAS}
AREA_PROVIDERS: dict[str, Path] = {a: ROOT / a / "src" / "providers" for a in AREAS}

# ────────────────────────────────────────────────────────────
# Rule 1: Provider-only ライブラリ
#
# 外部のベンダー SDK は各領域の src/providers/ に集約する。
# ドメインコードが直接 import すると、将来ライブラリを差し替える
# ときに変更箇所が散らばってしまう。
# providers/ に閉じ込めることで、差し替えコストを最小化する。
# ────────────────────────────────────────────────────────────
PROVIDER_ONLY_LIBRARIES = {
    "openai",
    "anthropic",
    "requests",
    "httpx",
    "sqlalchemy",
    "psycopg",
    "redis",
    "boto3",
    "structlog",
    "loguru",
    "prometheus_client",
    "opentelemetry",
}

PYTHON_SUFFIX = ".py"


def main() -> int:
    errors: list[str] = []

    # 各領域の src/ を個別にスキャンする
    any_src_found = False
    for area in AREAS:
        src = AREA_SRC[area]
        if not src.exists():
            continue
        any_src_found = True
        providers = AREA_PROVIDERS[area]
        python_files = sorted(src.rglob(f"*{PYTHON_SUFFIX}"))

        for file_path in python_files:
            imports = parse_imports(file_path, errors)
            for imported_module in imports:
                top_level = imported_module.split(".")[0]

                # ── Rule 1: provider-only ライブラリの直接 import を禁止 ──
                # providers/ 以外で vendor SDK を直接 import していたらエラー
                if top_level in PROVIDER_ONLY_LIBRARIES:
                    if not providers.exists() or not file_path.is_relative_to(providers):
                        errors.append(
                            f"{rel(file_path)} imports provider-only library "
                            f"'{top_level}' outside {area}/src/providers/"
                        )

                # ── Rule 2: 他領域の内部 import を禁止 ──
                # backend のコードが ml.src.* や mobile.src.* を
                # 直接 import するのは領域境界の侵犯。
                # 領域間のやりとりは API 契約 (docs) を通じて行う。
                check_cross_area_import(file_path, area, imported_module, errors)

    if not any_src_found:
        print("lint_repo_rules: no src/ directory found in any area, nothing to lint")
        return 0

    if errors:
        for error in errors:
            print(f"ERROR: {error}")
        return 1

    print("lint_repo_rules: OK")
    return 0


# ────────────────────────────────────────────────────────────
# Rule 2: 領域間の直接 import 禁止
#
# mobile/ backend/ ml/ は独立した領域。
# 他領域の Python モジュールを直接 import してはいけない。
# 例: backend のファイルが "from ml.src.xxx import yyy" → NG
#
# ハッカソンでもこの境界だけは守る。
# 境界を壊すと、3人で並行開発するときに衝突が爆発する。
# ────────────────────────────────────────────────────────────
def check_cross_area_import(
    file_path: Path,
    current_area: str,
    imported_module: str,
    errors: list[str],
) -> None:
    parts = imported_module.split(".")
    if len(parts) < 2:
        return

    for other_area in AREAS:
        if other_area == current_area:
            continue
        # "backend.src.xxx" or "backend.xxx" のような import を検出
        if parts[0] == other_area:
            errors.append(
                f"{rel(file_path)} in '{current_area}' imports "
                f"another area '{other_area}' via '{imported_module}'. "
                f"Cross-area imports are not allowed — use API contracts instead."
            )
            return


def parse_imports(file_path: Path, errors: list[str]) -> list[str]:
    try:
        tree = ast.parse(file_path.read_text(), filename=str(file_path))
    except SyntaxError as exc:
        errors.append(f"{rel(file_path)} has invalid Python syntax: {exc.msg}")
        return []

    imports: list[str] = []
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                imports.append(alias.name)
        elif isinstance(node, ast.ImportFrom):
            module = resolve_import_from(file_path, node)
            if module:
                imports.append(module)
    return imports


def resolve_import_from(file_path: Path, node: ast.ImportFrom) -> str | None:
    module = node.module or ""
    if node.level == 0:
        return module

    current_parts = module_path_parts(file_path)
    if not current_parts:
        return module

    if node.level > len(current_parts):
        return module

    prefix = current_parts[:-node.level]
    if module:
        return ".".join(prefix + module.split("."))
    return ".".join(prefix)


def module_path_parts(file_path: Path) -> list[str]:
    relative = file_path.relative_to(ROOT)
    without_suffix = relative.with_suffix("")
    return list(without_suffix.parts)


def rel(path: Path) -> str:
    return str(path.relative_to(ROOT))


if __name__ == "__main__":
    sys.exit(main())
