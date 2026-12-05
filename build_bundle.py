#!/usr/bin/env python3
"""Build standalone Bundle.lua from the modular TestLib Luau source files.

Preserves each module's lexical scope, return value, singleton caching, and
virtual Roblox ModuleScript hierarchy (`script` / `script.Parent` / `require`)
without modifying the original source files.

Usage:
    python3 build_bundle.py          # Generate Bundle.lua
    python3 build_bundle.py --check  # Verify Bundle.lua matches source modules
"""

from __future__ import annotations

import argparse
import hashlib
import re
import sys
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class ModuleSpec:
    module_id: str
    name: str
    filename: str
    parent_id: str | None


ENTRY_MODULE_ID = "Library"
DEFAULT_OUTPUT = "Bundle.lua"

# Module hierarchy matching the Roblox Studio ModuleScript layout:
#   Library (Library.lua)
#   ├── Theme (Theme.lua)
#   ├── Util (Util.lua)
#   ├── Icons (Icons.lua)
#   ├── Elements (Elements.lua)
#   ├── Highlighter (Highlighter.lua)
#   ├── Templates (Templates.lua)
#   ├── Storage (Storage.lua)
#   ├── Charts (Charts.lua)
#   ├── Editor (Editor.lua)
#   └── Dashboard (Dashboard.lua)
MODULE_SPECS: tuple[ModuleSpec, ...] = (
    ModuleSpec(module_id="Library", name="Library", filename="Library.lua", parent_id=None),
    ModuleSpec(module_id="Library.Theme", name="Theme", filename="Theme.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Util", name="Util", filename="Util.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Icons", name="Icons", filename="Icons.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Elements", name="Elements", filename="Elements.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Highlighter", name="Highlighter", filename="Highlighter.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Templates", name="Templates", filename="Templates.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Storage", name="Storage", filename="Storage.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Charts", name="Charts", filename="Charts.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Editor", name="Editor", filename="Editor.lua", parent_id="Library"),
    ModuleSpec(module_id="Library.Dashboard", name="Dashboard", filename="Dashboard.lua", parent_id="Library"),
)

_REQUIRE_START_RE = re.compile(r"\brequire\s*\(")
_SEGMENT_RE = re.compile(
    r"""
    \s*(?:
        \.\s*([A-Za-z_][A-Za-z0-9_]*)
      | :\s*(?:WaitForChild|FindFirstChild)\s*\(\s*(["'])([A-Za-z_][A-Za-z0-9_]*)\2\s*\)
    )
    """,
    re.VERBOSE,
)


def _iter_require_args(cleaned: str):
    """Yield (start_pos, arg_expr) for each balanced `require(...)` call."""
    n = len(cleaned)
    for match in _REQUIRE_START_RE.finditer(cleaned):
        # Skip method definitions/calls like `foo:require(...)` or `foo.require(...)`
        prefix = cleaned[: match.start()].rstrip()
        if prefix.endswith(".") or prefix.endswith(":"):
            continue
        depth = 1
        i = match.end()
        while i < n and depth > 0:
            ch = cleaned[i]
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
            i += 1
        if depth == 0:
            yield match.start(), cleaned[match.end() : i - 1].strip()


def _match_long_bracket(source: str, pos: int) -> int | None:
    """If source[pos:] starts with `[=[`, return the number of `=` characters."""
    if pos >= len(source) or source[pos] != "[":
        return None
    i = pos + 1
    while i < len(source) and source[i] == "=":
        i += 1
    if i < len(source) and source[i] == "[":
        return i - pos - 1
    return None


def strip_comments_and_strings(source: str) -> str:
    """Replace Luau comments and non-require string bodies with spaces, preserving newlines."""
    out: list[str] = []
    i = 0
    n = len(source)

    while i < n:
        ch = source[i]

        # Line or block comment
        if ch == "-" and i + 1 < n and source[i + 1] == "-":
            eq_count = _match_long_bracket(source, i + 2)
            if eq_count is not None:
                close_seq = "]" + ("=" * eq_count) + "]"
                end = source.find(close_seq, i + 4 + eq_count)
                end = n if end == -1 else end + len(close_seq)
                out.extend("\n" if c == "\n" else " " for c in source[i:end])
                i = end
            else:
                end = source.find("\n", i + 2)
                end = n if end == -1 else end
                out.append(" " * (end - i))
                i = end
            continue

        # Long bracket string literal
        eq_count = _match_long_bracket(source, i)
        if eq_count is not None:
            close_seq = "]" + ("=" * eq_count) + "]"
            end = source.find(close_seq, i + 2 + eq_count)
            end = n if end == -1 else end + len(close_seq)
            out.extend("\n" if c == "\n" else " " for c in source[i:end])
            i = end
            continue

        # Quoted or interpolated string literal (keep WaitForChild/FindFirstChild args short & simple)
        if ch in ('"', "'", "`"):
            quote = ch
            j = i + 1
            while j < n:
                c = source[j]
                if c == "\\" and j + 1 < n:
                    j += 2
                    continue
                if c == quote:
                    j += 1
                    break
                j += 1
            literal = source[i:j]
            # Preserve simple single-line identifier literals so WaitForChild("Name") parses.
            if quote in ('"', "'") and re.fullmatch(r"""["'][A-Za-z_][A-Za-z0-9_]*["']""", literal):
                out.append(literal)
            else:
                out.extend("\n" if c == "\n" else " " for c in literal)
            i = j
            continue

        out.append(ch)
        i += 1

    return "".join(out)


def resolve_script_path(
    origin: ModuleSpec,
    expr: str,
    specs_by_id: dict[str, ModuleSpec],
    children_map: dict[str, dict[str, str]],
    line_no: int,
) -> str | None:
    """Resolve a `script...` require expression to a bundled module_id."""
    expr = expr.strip()
    if expr == "script":
        return origin.module_id
    if not re.match(r"^script\s*(?:\.|:)", expr):
        return None

    pos = len("script")
    current_id = origin.module_id

    while pos < len(expr):
        match = _SEGMENT_RE.match(expr, pos)
        if not match:
            raise ValueError(
                f"{origin.filename}:{line_no}: unsupported script require expression: require({expr})"
            )
        segment = match.group(1) or match.group(3)
        pos = match.end()

        if segment == "Parent":
            parent_id = specs_by_id[current_id].parent_id
            if parent_id is None:
                raise ValueError(
                    f"{origin.filename}:{line_no}: require({expr}) escapes root module '{current_id}'"
                )
            current_id = parent_id
        else:
            kids = children_map.get(current_id, {})
            if segment not in kids:
                raise ValueError(
                    f"{origin.filename}:{line_no}: missing bundled module '{segment}' "
                    f"under '{current_id}' in require({expr})"
                )
            current_id = kids[segment]

    return current_id


def extract_dependencies(
    specs: tuple[ModuleSpec, ...],
    sources: dict[str, str],
) -> dict[str, list[str]]:
    """Inspect every module's require() calls and validate internal references."""
    specs_by_id = {s.module_id: s for s in specs}
    children_map: dict[str, dict[str, str]] = {s.module_id: {} for s in specs}
    for s in specs:
        if s.parent_id is not None:
            if s.parent_id not in specs_by_id:
                raise ValueError(f"Module '{s.module_id}' references unknown parent '{s.parent_id}'")
            children_map[s.parent_id][s.name] = s.module_id

    deps: dict[str, list[str]] = {}
    for spec in specs:
        cleaned = strip_comments_and_strings(sources[spec.module_id])
        found: list[str] = []
        seen: set[str] = set()
        for start_pos, expr in _iter_require_args(cleaned):
            line_no = cleaned.count("\n", 0, start_pos) + 1
            target_id = resolve_script_path(spec, expr, specs_by_id, children_map, line_no)
            if target_id is not None and target_id not in seen:
                seen.add(target_id)
                found.append(target_id)
        deps[spec.module_id] = found

    return deps


def topological_sort(specs: tuple[ModuleSpec, ...], deps: dict[str, list[str]]) -> list[str]:
    """Return module IDs ordered so dependencies appear before dependents."""
    state: dict[str, int] = {}  # 0/absent = unvisited, 1 = visiting, 2 = visited
    order: list[str] = []
    stack: list[str] = []

    def visit(module_id: str) -> None:
        status = state.get(module_id, 0)
        if status == 2:
            return
        if status == 1:
            cycle_start = stack.index(module_id)
            cycle = " -> ".join(stack[cycle_start:] + [module_id])
            raise ValueError(f"Circular module dependency detected: {cycle}")
        state[module_id] = 1
        stack.append(module_id)
        for dep_id in deps[module_id]:
            visit(dep_id)
        stack.pop()
        state[module_id] = 2
        order.append(module_id)

    for spec in specs:
        visit(spec.module_id)

    return order


def load_sources(root: Path, specs: tuple[ModuleSpec, ...]) -> dict[str, str]:
    """Read source files normalized to LF line endings with a single trailing newline."""
    sources: dict[str, str] = {}
    for spec in specs:
        path = root / spec.filename
        if not path.is_file():
            raise FileNotFoundError(f"Required module file not found: {path}")
        raw = path.read_bytes()
        if raw.startswith(b"\xef\xbb\xbf"):
            raw = raw[3:]
        text = raw.decode("utf-8").replace("\r\n", "\n").replace("\r", "\n")
        if not text.endswith("\n"):
            text += "\n"
        sources[spec.module_id] = text
    return sources


def short_sha256(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:12]


def generate_bundle(root: Path) -> tuple[str, list[str], dict[str, list[str]]]:
    """Build the complete Bundle.lua source text and return it with metadata."""
    specs_by_id = {s.module_id: s for s in MODULE_SPECS}
    sources = load_sources(root, MODULE_SPECS)
    deps = extract_dependencies(MODULE_SPECS, sources)
    init_order = topological_sort(MODULE_SPECS, deps)

    order_lines = []
    for idx, module_id in enumerate(init_order, start=1):
        spec = specs_by_id[module_id]
        dep_names = [specs_by_id[d].name for d in deps[module_id]]
        dep_note = ", ".join(dep_names) if dep_names else "none"
        digest = short_sha256(sources[module_id])
        order_lines.append(
            f"\t\t{idx}. {spec.name} ({spec.filename}) [sha256:{digest}] — deps: {dep_note}"
        )

    node_lines = []
    for spec in MODULE_SPECS:
        parent_literal = f'"{spec.parent_id}"' if spec.parent_id is not None else "nil"
        node_lines.append(f'\t__createNode("{spec.module_id}", "{spec.name}", {parent_literal})')

    module_blocks = []
    total = len(init_order)
    for idx, module_id in enumerate(init_order, start=1):
        spec = specs_by_id[module_id]
        body = sources[module_id]
        block = (
            f"-- ============================================================================\n"
            f"-- [{idx}/{total}] Module: {spec.module_id} (source: {spec.filename})\n"
            f"-- ============================================================================\n"
            f'__register("{spec.module_id}", function(script, require)\n'
            f"{body}"
            f"end)\n"
        )
        module_blocks.append(block)

    child_specs = [s for s in MODULE_SPECS if s.parent_id == ENTRY_MODULE_ID]
    tree_lines = [f"\t\t{ENTRY_MODULE_ID} ({specs_by_id[ENTRY_MODULE_ID].filename})"]
    for idx, child in enumerate(child_specs):
        branch = "└──" if idx == len(child_specs) - 1 else "├──"
        tree_lines.append(f"\t\t{branch} {child.name} ({child.filename})")

    header = (
        "--[[\n"
        "\tLunor Hub (TestLib) — Standalone Bundled Library\n"
        "\tRepository: https://github.com/z-7z/TestLib\n"
        "\tRaw URL:    https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua\n"
        "\n"
        "\tAUTO-GENERATED FILE — Do not edit directly.\n"
        "\tRegenerate from the modular source files with:\n"
        "\t\tpython3 build_bundle.py\n"
        "\tVerify synchronization with:\n"
        "\t\tpython3 build_bundle.py --check\n"
        "\n"
        "\tModule hierarchy:\n"
        + "\n".join(tree_lines)
        + "\n\n"
        "\tTopological module order:\n"
        + "\n".join(order_lines)
        + "\n]]\n\n"
    )

    runtime = (
        "local __nativeRequire = require\n"
        "local __factories = {}\n"
        "local __cache = {}\n"
        "local __loaded = {}\n"
        "local __loading = {}\n"
        "local __nodes = {}\n"
        "local __nodeIds = {}\n"
        "local __children = {}\n"
        "\n"
        "local function __createNode(id, name, parentId)\n"
        "\tlocal kids = {}\n"
        "\t__children[id] = kids\n"
        "\n"
        "\tlocal node = {}\n"
        "\t__nodes[id] = node\n"
        "\t__nodeIds[node] = id\n"
        "\n"
        "\tsetmetatable(node, {\n"
        "\t\t__index = function(_, key)\n"
        '\t\t\tif key == "Name" then\n'
        "\t\t\t\treturn name\n"
        '\t\t\telseif key == "Parent" then\n'
        "\t\t\t\treturn parentId and __nodes[parentId] or nil\n"
        '\t\t\telseif key == "ClassName" then\n'
        '\t\t\t\treturn "ModuleScript"\n'
        '\t\t\telseif key == "FindFirstChild" then\n'
        "\t\t\t\treturn function(_, childName)\n"
        "\t\t\t\t\treturn kids[childName]\n"
        "\t\t\t\tend\n"
        '\t\t\telseif key == "WaitForChild" then\n'
        "\t\t\t\treturn function(_, childName)\n"
        "\t\t\t\t\tlocal child = kids[childName]\n"
        "\t\t\t\t\tif not child then\n"
        '\t\t\t\t\t\terror("[TestLib Bundle] Missing module \'" .. tostring(childName) .. "\' inside \'" .. id .. "\'", 2)\n'
        "\t\t\t\t\tend\n"
        "\t\t\t\t\treturn child\n"
        "\t\t\t\tend\n"
        '\t\t\telseif key == "GetFullName" then\n'
        "\t\t\t\treturn function()\n"
        "\t\t\t\t\treturn id\n"
        "\t\t\t\tend\n"
        '\t\t\telseif key == "IsA" then\n'
        "\t\t\t\treturn function(_, className)\n"
        '\t\t\t\t\treturn className == "ModuleScript"\n'
        '\t\t\t\t\t\tor className == "LuaSourceContainer"\n'
        '\t\t\t\t\t\tor className == "Instance"\n'
        "\t\t\t\tend\n"
        "\t\t\tend\n"
        "\n"
        "\t\t\tlocal child = kids[key]\n"
        "\t\t\tif child then\n"
        "\t\t\t\treturn child\n"
        "\t\t\tend\n"
        "\n"
        '\t\t\terror("[TestLib Bundle] \'" .. tostring(key) .. "\' is not a valid member of bundled module \'" .. id .. "\'", 2)\n'
        "\t\tend,\n"
        "\t\t__newindex = function(_, key)\n"
        '\t\t\terror("[TestLib Bundle] Cannot assign property \'" .. tostring(key) .. "\' on bundled module \'" .. id .. "\'", 2)\n'
        "\t\tend,\n"
        "\t\t__tostring = function()\n"
        "\t\t\treturn name\n"
        "\t\tend,\n"
        "\t})\n"
        "\n"
        "\tif parentId then\n"
        "\t\tlocal parentKids = __children[parentId]\n"
        "\t\tif not parentKids then\n"
        '\t\t\terror("[TestLib Bundle] Parent module \'" .. tostring(parentId) .. "\' must be created before \'" .. id .. "\'", 2)\n'
        "\t\tend\n"
        "\t\tparentKids[name] = node\n"
        "\tend\n"
        "\n"
        "\treturn node\n"
        "end\n"
        "\n"
        "local function __require(target)\n"
        "\tlocal id = __nodeIds[target]\n"
        "\tif not id then\n"
        '\t\tif type(__nativeRequire) == "function" then\n'
        "\t\t\treturn __nativeRequire(target)\n"
        "\t\tend\n"
        '\t\terror("[TestLib Bundle] Cannot require unknown module: " .. tostring(target), 2)\n'
        "\tend\n"
        "\n"
        "\tif __loaded[id] then\n"
        "\t\treturn __cache[id]\n"
        "\tend\n"
        "\n"
        "\tif __loading[id] then\n"
        '\t\terror("[TestLib Bundle] Circular dependency detected while loading module \'" .. id .. "\'", 2)\n'
        "\tend\n"
        "\n"
        "\tlocal factory = __factories[id]\n"
        "\tif not factory then\n"
        '\t\terror("[TestLib Bundle] No module factory registered for \'" .. id .. "\'", 2)\n'
        "\tend\n"
        "\n"
        "\t__loading[id] = true\n"
        "\tlocal results = table.pack(pcall(factory, target, __require))\n"
        "\t__loading[id] = false\n"
        "\n"
        "\tif not results[1] then\n"
        '\t\terror("[TestLib Bundle] Failed to initialize module \'" .. id .. "\': " .. tostring(results[2]), 0)\n'
        "\tend\n"
        "\n"
        "\tlocal returnCount = results.n - 1\n"
        "\tif returnCount ~= 1 then\n"
        '\t\terror("[TestLib Bundle] Module \'" .. id .. "\' must return exactly one value (got " .. tostring(returnCount) .. ")", 0)\n'
        "\tend\n"
        "\n"
        "\tlocal exported = results[2]\n"
        "\t__cache[id] = exported\n"
        "\t__loaded[id] = true\n"
        "\treturn exported\n"
        "end\n"
        "\n"
        "local function __register(id, factory)\n"
        "\t__factories[id] = factory\n"
        "end\n"
        "\n"
        "-- Declare virtual ModuleScript hierarchy\n"
        "do\n"
        + "\n".join(node_lines)
        + "\nend\n\n"
    )

    footer = (
        "-- Entry point: resolve and return the Library module API\n"
        f'return __require(__nodes["{ENTRY_MODULE_ID}"])\n'
    )

    bundle = header + runtime + "\n".join(module_blocks) + "\n" + footer
    return bundle, init_order, deps


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Build or verify standalone Bundle.lua for TestLib."
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Check that Bundle.lua is synchronized with source modules without writing.",
    )
    parser.add_argument(
        "--output",
        default=DEFAULT_OUTPUT,
        help=f"Output bundle path relative to repository root (default: {DEFAULT_OUTPUT}).",
    )
    args = parser.parse_args(argv)

    root = Path(__file__).resolve().parent
    output_path = Path(args.output)
    if not output_path.is_absolute():
        output_path = root / output_path

    try:
        bundle, init_order, deps = generate_bundle(root)
    except (FileNotFoundError, ValueError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1

    if args.check:
        if not output_path.is_file():
            print(f"Out of sync: {output_path.name} does not exist. Run `python3 build_bundle.py`.", file=sys.stderr)
            return 1
        existing = output_path.read_bytes().decode("utf-8")
        if existing != bundle:
            print(f"Out of sync: {output_path.name} differs from generated output. Run `python3 build_bundle.py`.", file=sys.stderr)
            return 1
        byte_count = len(bundle.encode("utf-8"))
        print(f"OK: {output_path.name} is up to date ({byte_count} bytes, {bundle.count(chr(10))} lines).")
        return 0

    output_path.write_text(bundle, encoding="utf-8", newline="\n")
    byte_count = len(bundle.encode("utf-8"))
    print(f"Generated {output_path.name} ({byte_count} bytes, {bundle.count(chr(10))} lines)")
    print("Topological module order:")
    for idx, module_id in enumerate(init_order, start=1):
        dep_list = ", ".join(deps[module_id]) if deps[module_id] else "none"
        print(f"  {idx}. {module_id} (deps: {dep_list})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
