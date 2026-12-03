"""Load and validate the sophisticated prim registry.

Usage:
    from prim_registry_loader import load_registry
    prims = load_registry()
"""
from __future__ import annotations

import json
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

REGISTRY_PATH = Path(__file__).parent / "prim_registry.json"


@dataclass(frozen=True)
class PrimSpec:
    name: str
    axis: int | None
    file_path: str
    project: str
    tier: str
    timeframes: list[str] | None
    pairs: list[str] | None
    signal_class: str | None
    activation: dict[str, Any]
    n_eff_correlations: dict[str, Any] | None
    failure_modes: list[dict[str, Any]] | None
    escape_hatches: list[str] | None
    deployment_gates: list[str] | None
    wr_targets_by_tier: dict[str, Any] | None
    confidence_base: float | None
    notes: str | None

    @classmethod
    def from_dict(cls, d: dict[str, Any]) -> "PrimSpec":
        required = {
            "name", "axis", "file_path", "project", "tier", "timeframes", "pairs",
            "signal_class", "activation", "n_eff_correlations", "failure_modes",
            "escape_hatches", "deployment_gates", "wr_targets_by_tier",
            "confidence_base", "notes",
        }
        missing = required - d.keys()
        if missing:
            raise ValueError(f"prim {d.get('name','?')} missing keys: {missing}")
        return cls(**{k: d[k] for k in required})


def load_registry(path: Path | str = REGISTRY_PATH) -> list[PrimSpec]:
    path = Path(path)
    raw = json.loads(path.read_text())
    if not isinstance(raw, list):
        raise ValueError("registry root must be a list")
    specs = [PrimSpec.from_dict(p) for p in raw]
    names = [s.name for s in specs]
    if len(names) != len(set(names)):
        dupes = {n for n in names if names.count(n) > 1}
        raise ValueError(f"duplicate prim names: {dupes}")
    return specs


if __name__ == "__main__":
    specs = load_registry()
    print(f"loaded {len(specs)} prims")
    by_project: dict[str, int] = {}
    for s in specs:
        by_project[s.project] = by_project.get(s.project, 0) + 1
    print("by project:", by_project)
    axes = sorted({s.axis for s in specs if s.axis is not None})
    print(f"axes defined: {len(axes)} -> {axes}")
