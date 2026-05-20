from __future__ import annotations

import os
from functools import lru_cache
from pathlib import Path

import pandas as pd
from pandas import DataFrame

from YujiResearchStrategies import YujiPivotBreakoutStrategy


PIVOT_GATE_MODES = {
    "off",
    "annotation_only",
    "state_block_only",
    "state_block_plus_proxy_danger",
}

STATE_DIMENSIONS = [
    "trend_vs_range",
    "volatility_compression_expansion",
    "relative_strength_vs_btc_eth",
    "reclaim_breakdown",
    "liquidity_sweep_fakeout_proxy",
]

STATE_BLOCK_DECISION = "block_research_candidate"

GATE_ARTIFACT_COLUMNS = [
    "pivot_gate_mode",
    "pivot_gate_join_ok",
    "pivot_gate_state_decision",
    "pivot_gate_state_block",
    "pivot_gate_proxy_filtered",
    "pivot_gate_proxy_confirmed",
    "pivot_gate_proxy_confirmation_count",
    "pivot_gate_proxy_filter_count",
    "pivot_gate_reason_codes",
]

GATE_DERIVED_COLUMNS = [
    "pivot_gate_would_block_state_only",
    "pivot_gate_would_block_state_plus_proxy_danger",
]


class YujiPivotBreakoutBacktestGateStrategy(YujiPivotBreakoutStrategy):
    """Research-only PivotBreakout backtest gate.

    Default mode is inert/off.  Non-off modes annotate or block baseline
    PivotBreakout entries using local historical market-state and local
    OHLCV-derived proxy artifacts only.  This class is intentionally separate
    from YujiPivotBreakoutStrategy so the active/baseline strategy remains
    unchanged.
    """

    @property
    def pivot_gate_mode(self) -> str:
        mode = os.environ.get("YUJI_PIVOT_GATE_MODE", "off").strip().lower() or "off"
        if mode not in PIVOT_GATE_MODES:
            raise ValueError(
                "Invalid YUJI_PIVOT_GATE_MODE "
                f"{mode!r}; expected one of {sorted(PIVOT_GATE_MODES)}"
            )
        return mode

    def _runmode_value(self) -> str:
        data_provider = getattr(self, "dp", None)
        runmode = getattr(data_provider, "runmode", None)
        value = getattr(runmode, "value", runmode)
        return str(value or "unknown").lower()

    def _assert_research_backtest_only(self) -> None:
        mode = self.pivot_gate_mode
        if mode == "off":
            return

        if os.environ.get("YUJI_PIVOT_GATE_BACKTEST_ONLY", "").strip() != "1":
            raise RuntimeError(
                "Pivot gate non-off modes require "
                "YUJI_PIVOT_GATE_BACKTEST_ONLY=1 and are research/backtest-only."
            )

        runmode = self._runmode_value()
        if runmode in {"live", "dry_run", "dry-run", "dryrun"}:
            raise RuntimeError(
                "Pivot gate refused to run in live/dry-run mode. "
                "This wrapper is not approved for paper or live trading."
            )

    def populate_indicators(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        dataframe = super().populate_indicators(dataframe, metadata)
        if self.pivot_gate_mode == "off":
            return dataframe
        self._assert_research_backtest_only()
        return self._annotate_gate_context(dataframe, metadata)

    def populate_entry_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        dataframe = super().populate_entry_trend(dataframe, metadata)
        mode = self.pivot_gate_mode
        if mode == "off":
            return dataframe

        self._assert_research_backtest_only()
        dataframe = self._ensure_gate_columns(dataframe)

        baseline_entry = dataframe.get("enter_long", 0).fillna(0).astype(int) == 1
        state_block = dataframe["pivot_gate_state_block"].fillna(False).astype(bool)
        proxy_danger = dataframe["pivot_gate_proxy_filtered"].fillna(False).astype(bool)

        would_block_state = baseline_entry & state_block
        would_block_state_plus_proxy = baseline_entry & (state_block | proxy_danger)
        dataframe["pivot_gate_would_block_state_only"] = would_block_state
        dataframe["pivot_gate_would_block_state_plus_proxy_danger"] = would_block_state_plus_proxy

        if mode == "state_block_only":
            dataframe.loc[would_block_state, "enter_long"] = 0
        elif mode == "state_block_plus_proxy_danger":
            dataframe.loc[would_block_state_plus_proxy, "enter_long"] = 0
        elif mode != "annotation_only":
            raise ValueError(f"Unhandled pivot gate mode: {mode}")

        self._append_gate_entry_tags(dataframe, baseline_entry)
        return dataframe

    def _annotate_gate_context(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        dataframe = dataframe.copy()
        pair = metadata.get("pair", "")
        context = _load_gate_context()

        # Freqtrade can pass dataframes through indicator population more than once.
        # Drop any prior/default gate columns before joining so artifact columns are
        # always the unsuffixed source of truth read by populate_entry_trend.
        stale_gate_columns = [
            column
            for column in [*GATE_ARTIFACT_COLUMNS, *GATE_DERIVED_COLUMNS]
            if column in dataframe.columns
        ]
        if stale_gate_columns:
            dataframe = dataframe.drop(columns=stale_gate_columns)
        suffixed_gate_columns = [
            column
            for column in dataframe.columns
            if column.startswith("pivot_gate_") and column.endswith(("_state_gate", "_proxy_gate"))
        ]
        if suffixed_gate_columns:
            dataframe = dataframe.drop(columns=suffixed_gate_columns)

        key = _normalise_datetime_series(dataframe["date"])
        dataframe["pivot_gate_join_key"] = key.dt.strftime("%Y-%m-%dT%H:%M:%SZ")

        state = context.state_for_pair(pair)
        proxy = context.proxy_for_pair(pair)

        if state is not None and not state.empty:
            dataframe = dataframe.merge(
                state,
                how="left",
                left_on="pivot_gate_join_key",
                right_index=True,
                validate="many_to_one",
            )
        if proxy is not None and not proxy.empty:
            dataframe = dataframe.merge(
                proxy,
                how="left",
                left_on="pivot_gate_join_key",
                right_index=True,
                validate="many_to_one",
            )

        unexpected_suffixes = [
            column
            for column in dataframe.columns
            if column.startswith("pivot_gate_") and column.endswith(("_x", "_y", "_state_gate", "_proxy_gate"))
        ]
        if unexpected_suffixes:
            raise RuntimeError(
                "Pivot gate artifact merge produced suffixed columns; refusing to use defaults "
                f"that could mask joined artifact values: {unexpected_suffixes}"
            )

        return self._ensure_gate_columns(dataframe)

    def _ensure_gate_columns(self, dataframe: DataFrame) -> DataFrame:
        defaults = {
            "pivot_gate_mode": self.pivot_gate_mode,
            "pivot_gate_join_ok": False,
            "pivot_gate_state_decision": "missing_state_artifact_row",
            "pivot_gate_state_block": False,
            "pivot_gate_proxy_filtered": False,
            "pivot_gate_proxy_confirmed": False,
            "pivot_gate_proxy_confirmation_count": 0,
            "pivot_gate_proxy_filter_count": 0,
            "pivot_gate_reason_codes": "",
            "pivot_gate_would_block_state_only": False,
            "pivot_gate_would_block_state_plus_proxy_danger": False,
        }
        for column, default in defaults.items():
            if column not in dataframe.columns:
                dataframe[column] = default
            else:
                dataframe[column] = dataframe[column].fillna(default)
        dataframe["pivot_gate_join_ok"] = dataframe["pivot_gate_join_ok"].astype(bool)
        dataframe["pivot_gate_state_block"] = dataframe["pivot_gate_state_block"].astype(bool)
        dataframe["pivot_gate_proxy_filtered"] = dataframe["pivot_gate_proxy_filtered"].astype(bool)
        dataframe["pivot_gate_proxy_confirmed"] = dataframe["pivot_gate_proxy_confirmed"].astype(bool)
        return dataframe

    def _append_gate_entry_tags(self, dataframe: DataFrame, baseline_entry) -> None:
        if "enter_tag" not in dataframe.columns:
            dataframe["enter_tag"] = ""
        tags = (
            "pb_gate="
            + dataframe["pivot_gate_mode"].astype(str)
            + " state="
            + dataframe["pivot_gate_state_decision"].astype(str)
            + " state_block="
            + dataframe["pivot_gate_state_block"].astype(int).astype(str)
            + " proxy_danger="
            + dataframe["pivot_gate_proxy_filtered"].astype(int).astype(str)
            + " proxy_confirmed="
            + dataframe["pivot_gate_proxy_confirmed"].astype(int).astype(str)
        )
        existing = dataframe.loc[baseline_entry, "enter_tag"].fillna("").astype(str)
        dataframe.loc[baseline_entry, "enter_tag"] = (existing + " " + tags.loc[baseline_entry]).str.strip()


class _GateContext:
    def __init__(self, state: pd.DataFrame, proxy: pd.DataFrame):
        self.state = state
        self.proxy = proxy

    def state_for_pair(self, pair: str) -> pd.DataFrame | None:
        if self.state.empty:
            return None
        rows = self.state[self.state["pair"] == pair]
        return rows.drop(columns=["pair"]).set_index("pivot_gate_join_key")

    def proxy_for_pair(self, pair: str) -> pd.DataFrame | None:
        if self.proxy.empty:
            return None
        rows = self.proxy[self.proxy["pair"] == pair]
        return rows.drop(columns=["pair"]).set_index("pivot_gate_join_key")


@lru_cache(maxsize=4)
def _load_gate_context() -> _GateContext:
    state_path = _local_csv_path("YUJI_PIVOT_GATE_STATE_CSV")
    proxy_path = _local_csv_path("YUJI_PIVOT_GATE_PROXY_CSV")
    return _GateContext(_load_state_csv(state_path), _load_proxy_csv(proxy_path))


def _local_csv_path(env_name: str) -> Path:
    value = os.environ.get(env_name, "").strip()
    if not value:
        raise RuntimeError(f"{env_name} is required for non-off pivot gate modes.")
    path = Path(value).expanduser()
    if not path.exists() or not path.is_file():
        raise FileNotFoundError(f"{env_name} must point to an existing local CSV file: {path}")
    if path.suffix.lower() != ".csv":
        raise ValueError(f"{env_name} must point to a local CSV artifact, got: {path}")
    return path


def _normalise_datetime_series(series: pd.Series) -> pd.Series:
    return pd.to_datetime(series, utc=True).dt.floor("s")


def _load_state_csv(path: Path) -> pd.DataFrame:
    state = pd.read_csv(path)
    required = {"date", "pair", "timeframe", *STATE_DIMENSIONS}
    missing = required - set(state.columns)
    if missing:
        raise ValueError(f"State CSV missing required columns: {sorted(missing)}")

    state = state[state["timeframe"].astype(str) == "4h"].copy()
    state["pivot_gate_join_key"] = _normalise_datetime_series(state["date"]).dt.strftime("%Y-%m-%dT%H:%M:%SZ")
    decisions = state.apply(_state_decision, axis=1, result_type="expand")
    state = pd.concat([state, decisions], axis=1)
    state["pivot_gate_mode"] = os.environ.get("YUJI_PIVOT_GATE_MODE", "off").strip().lower() or "off"
    state["pivot_gate_join_ok"] = True
    return state[
        [
            "pair",
            "pivot_gate_join_key",
            "pivot_gate_mode",
            "pivot_gate_join_ok",
            "pivot_gate_state_decision",
            "pivot_gate_state_block",
        ]
    ].drop_duplicates(["pair", "pivot_gate_join_key"], keep="last")


def _state_decision(row: pd.Series) -> dict[str, object]:
    state = {dimension: str(row.get(dimension, "unknown") or "unknown") for dimension in STATE_DIMENSIONS}
    if any(value == "unknown" for value in state.values()):
        decision = "research_only_hold"
    else:
        filter_count = 0
        filter_count += int(state["volatility_compression_expansion"] in {"compression", "expansion"})
        filter_count += int(state["relative_strength_vs_btc_eth"] == "underperform")
        filter_count += int(state["liquidity_sweep_fakeout_proxy"] == "none")

        boost_count = 0
        boost_count += int(state["trend_vs_range"] == "trend_up")
        boost_count += int(state["volatility_compression_expansion"] == "normal_vol")
        boost_count += int(state["liquidity_sweep_fakeout_proxy"] == "upside_breakout")
        boost_count += int(state["relative_strength_vs_btc_eth"] in {"inline", "outperform", "strong_underperform"})

        if filter_count >= 2:
            decision = STATE_BLOCK_DECISION
        elif filter_count:
            decision = "down_weight_research_candidate"
        elif boost_count >= 2:
            decision = "eligible_boost_research_candidate"
        elif boost_count:
            decision = "allow_research_candidate"
        else:
            decision = "research_only_neutral"
    return {
        "pivot_gate_state_decision": decision,
        "pivot_gate_state_block": decision == STATE_BLOCK_DECISION,
    }


def _load_proxy_csv(path: Path) -> pd.DataFrame:
    proxy = pd.read_csv(path)
    if "orderflow_proxy_filtered" in proxy.columns:
        return _load_proxy_replay_like_csv(proxy)
    return _load_proxy_feature_csv(proxy)


def _load_proxy_replay_like_csv(proxy: pd.DataFrame) -> pd.DataFrame:
    required = {"pair", "candle_open_ts", "orderflow_proxy_filtered", "orderflow_proxy_confirmed"}
    missing = required - set(proxy.columns)
    if missing:
        raise ValueError(f"Proxy replay CSV missing required non-outcome columns: {sorted(missing)}")
    proxy = proxy.copy()
    proxy["pivot_gate_join_key"] = _normalise_datetime_series(proxy["candle_open_ts"]).dt.strftime("%Y-%m-%dT%H:%M:%SZ")
    proxy["pivot_gate_proxy_filtered"] = proxy["orderflow_proxy_filtered"].map(_as_bool)
    proxy["pivot_gate_proxy_confirmed"] = proxy["orderflow_proxy_confirmed"].map(_as_bool)
    confirmation_count = proxy["orderflow_confirmation_count"] if "orderflow_confirmation_count" in proxy else pd.Series(0, index=proxy.index)
    filter_count = proxy["orderflow_filter_count"] if "orderflow_filter_count" in proxy else pd.Series(0, index=proxy.index)
    reason_codes = proxy["orderflow_proxy_reason_codes"] if "orderflow_proxy_reason_codes" in proxy else pd.Series("", index=proxy.index)
    proxy["pivot_gate_proxy_confirmation_count"] = pd.to_numeric(
        confirmation_count, errors="coerce"
    ).fillna(0).astype(int)
    proxy["pivot_gate_proxy_filter_count"] = pd.to_numeric(
        filter_count, errors="coerce"
    ).fillna(0).astype(int)
    proxy["pivot_gate_reason_codes"] = reason_codes.fillna("").astype(str)
    return proxy[
        [
            "pair",
            "pivot_gate_join_key",
            "pivot_gate_proxy_filtered",
            "pivot_gate_proxy_confirmed",
            "pivot_gate_proxy_confirmation_count",
            "pivot_gate_proxy_filter_count",
            "pivot_gate_reason_codes",
        ]
    ].drop_duplicates(["pair", "pivot_gate_join_key"], keep="last")


def _load_proxy_feature_csv(proxy: pd.DataFrame) -> pd.DataFrame:
    required = {"pair", "timeframe", "candle_open_ts", "feature_role", "feature_value", "feature_direction", "reason_codes"}
    missing = required - set(proxy.columns)
    if missing:
        raise ValueError(f"Proxy feature CSV missing required columns: {sorted(missing)}")

    proxy = proxy[proxy["timeframe"].astype(str) == "4h"].copy()
    proxy["pivot_gate_join_key"] = _normalise_datetime_series(proxy["candle_open_ts"]).dt.strftime("%Y-%m-%dT%H:%M:%SZ")
    proxy["_feature_active"] = pd.to_numeric(proxy["feature_value"], errors="coerce").fillna(0) != 0
    interaction = proxy.get("interaction_type", pd.Series("", index=proxy.index)).fillna("").astype(str)
    direction = proxy["feature_direction"].fillna("").astype(str)
    role = proxy["feature_role"].fillna("").astype(str)

    proxy["_danger"] = (interaction == "danger") | (
        (role == "filter") & proxy["_feature_active"] & direction.isin(["bearish", "risk_off"])
    )
    proxy["_confirmation"] = (interaction == "best_case") | (
        (role == "confirmation")
        & proxy["_feature_active"]
        & direction.isin(["bullish", "confirming"])
    )

    def join_codes(values: pd.Series) -> str:
        codes: list[str] = []
        for value in values.fillna("").astype(str):
            for code in value.replace("|", ";").split(";"):
                code = code.strip()
                if code and code not in codes:
                    codes.append(code)
        return ";".join(codes)

    grouped = proxy.groupby(["pair", "pivot_gate_join_key"], as_index=False).agg(
        pivot_gate_proxy_filtered=("_danger", "any"),
        pivot_gate_proxy_confirmed=("_confirmation", "any"),
        pivot_gate_proxy_confirmation_count=("_confirmation", "sum"),
        pivot_gate_proxy_filter_count=("_danger", "sum"),
        pivot_gate_reason_codes=("reason_codes", join_codes),
    )
    grouped["pivot_gate_proxy_confirmation_count"] = grouped["pivot_gate_proxy_confirmation_count"].astype(int)
    grouped["pivot_gate_proxy_filter_count"] = grouped["pivot_gate_proxy_filter_count"].astype(int)
    return grouped


def _as_bool(value: object) -> bool:
    return str(value).strip().lower() in {"1", "true", "yes", "y"}
