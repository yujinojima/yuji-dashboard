from __future__ import annotations

from functools import reduce

import numpy as np
from pandas import DataFrame

from freqtrade.strategy import IStrategy


def ema(dataframe: DataFrame, period: int):
    return dataframe["close"].ewm(span=period, adjust=False).mean()


def rsi(dataframe: DataFrame, period: int = 14):
    delta = dataframe["close"].diff()
    gain = delta.clip(lower=0).rolling(period).mean()
    loss = -delta.clip(upper=0).rolling(period).mean()
    rs = gain / loss.replace(0, 1e-9)
    return 100 - (100 / (1 + rs))


def atr(dataframe: DataFrame, period: int = 14):
    high_low = dataframe["high"] - dataframe["low"]
    high_close = (dataframe["high"] - dataframe["close"].shift()).abs()
    low_close = (dataframe["low"] - dataframe["close"].shift()).abs()
    ranges = DataFrame({"hl": high_low, "hc": high_close, "lc": low_close})
    return ranges.max(axis=1).rolling(period).mean()


def cci(dataframe: DataFrame, period: int = 20):
    typical = (dataframe["high"] + dataframe["low"] + dataframe["close"]) / 3.0
    mean = typical.rolling(period).mean()
    mean_dev = (typical - mean).abs().rolling(period).mean()
    return (typical - mean) / (0.015 * mean_dev.replace(0, 1e-9))


def adx(dataframe: DataFrame, period: int = 14):
    up_move = dataframe["high"].diff()
    down_move = -dataframe["low"].diff()
    plus_dm = np.where((up_move > down_move) & (up_move > 0), up_move, 0.0)
    minus_dm = np.where((down_move > up_move) & (down_move > 0), down_move, 0.0)
    true_range = atr(dataframe, period)
    plus_di = 100 * DataFrame({"value": plus_dm})["value"].rolling(period).sum() / true_range.replace(0, 1e-9)
    minus_di = 100 * DataFrame({"value": minus_dm})["value"].rolling(period).sum() / true_range.replace(0, 1e-9)
    dx = 100 * (plus_di - minus_di).abs() / (plus_di + minus_di).replace(0, 1e-9)
    return dx.rolling(period).mean()


def wavetrend(dataframe: DataFrame, channel_length: int = 10, average_length: int = 21):
    typical = (dataframe["high"] + dataframe["low"] + dataframe["close"]) / 3.0
    esa = typical.ewm(span=channel_length, adjust=False).mean()
    deviation = (typical - esa).abs().ewm(span=channel_length, adjust=False).mean()
    ci = (typical - esa) / (0.015 * deviation.replace(0, 1e-9))
    return ci.ewm(span=average_length, adjust=False).mean()


def lorentzian_knn_prediction(
    dataframe: DataFrame,
    *,
    horizon: int = 4,
    neighbors: int = 8,
    lookback: int = 1200,
    sample_step: int = 4,
) -> np.ndarray:
    features = DataFrame(
        {
            "rsi": dataframe["rsi"] / 100.0,
            "cci": dataframe["cci"].clip(-300, 300) / 300.0,
            "adx": dataframe["adx"].clip(0, 100) / 100.0,
            "wt": np.tanh(dataframe["wt"] / 100.0),
            "ret": dataframe["close"].pct_change(horizon).clip(-0.2, 0.2) / 0.2,
        },
        index=dataframe.index,
    ).replace([np.inf, -np.inf], np.nan)

    x = features.to_numpy(dtype=float)
    future_return = (dataframe["close"].shift(-horizon) / dataframe["close"] - 1.0).to_numpy(dtype=float)
    labels = np.where(future_return > 0.0025, 1.0, np.where(future_return < -0.0025, -1.0, 0.0))
    predictions = np.zeros(len(dataframe), dtype=float)

    for i in range(lookback, len(dataframe)):
        if np.isnan(x[i]).any():
            continue

        train_end = i - horizon
        if train_end <= 0:
            continue

        train_start = max(0, train_end - lookback)
        train_idx = np.arange(train_start, train_end, sample_step)
        train_idx = train_idx[~np.isnan(x[train_idx]).any(axis=1)]
        train_idx = train_idx[~np.isnan(labels[train_idx])]
        train_idx = train_idx[labels[train_idx] != 0]

        if len(train_idx) < neighbors:
            continue

        distances = np.log1p(np.abs(x[train_idx] - x[i])).sum(axis=1)
        nearest = np.argpartition(distances, neighbors - 1)[:neighbors]
        predictions[i] = labels[train_idx[nearest]].mean()

    return predictions


def crossed_above(series_a, series_b):
    return (series_a > series_b) & (series_a.shift(1) <= series_b.shift(1))


def crossed_below(series_a, series_b):
    return (series_a < series_b) & (series_a.shift(1) >= series_b.shift(1))


class YujiBaseResearchStrategy(IStrategy):
    INTERFACE_VERSION = 3

    timeframe = "1h"
    can_short = False
    startup_candle_count = 240
    process_only_new_candles = True

    minimal_roi = {
        "0": 0.06,
        "240": 0.03,
        "720": 0.01,
    }
    stoploss = -0.04
    trailing_stop = True
    trailing_stop_positive = 0.015
    trailing_stop_positive_offset = 0.03
    trailing_only_offset_is_reached = True

    @property
    def protections(self):
        return [
            {
                "method": "CooldownPeriod",
                "stop_duration_candles": 3,
            },
            {
                "method": "StoplossGuard",
                "lookback_period_candles": 24,
                "trade_limit": 2,
                "stop_duration_candles": 24,
                "only_per_pair": False,
            },
            {
                "method": "MaxDrawdown",
                "lookback_period_candles": 24,
                "trade_limit": 5,
                "stop_duration_candles": 24,
                "max_allowed_drawdown": 0.01,
            },
        ]

    def populate_indicators(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        dataframe["ema20"] = ema(dataframe, 20)
        dataframe["ema50"] = ema(dataframe, 50)
        dataframe["ema200"] = ema(dataframe, 200)
        dataframe["rsi"] = rsi(dataframe, 14)
        dataframe["atr"] = atr(dataframe, 14)
        dataframe["volume_sma20"] = dataframe["volume"].rolling(20).mean()
        dataframe["volume_ratio"] = dataframe["volume"] / dataframe["volume_sma20"].replace(0, 1e-9)
        dataframe["ema200_slope"] = dataframe["ema200"] - dataframe["ema200"].shift(12)
        dataframe["range_pct"] = (dataframe["high"] - dataframe["low"]) / dataframe["close"]
        return dataframe

    def common_exit_conditions(self, dataframe: DataFrame):
        return [
            crossed_below(dataframe["ema20"], dataframe["ema50"]),
            dataframe["rsi"] > 74,
        ]

    def populate_exit_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        dataframe.loc[
            reduce(lambda left, right: left | right, self.common_exit_conditions(dataframe)),
            "exit_long",
        ] = 1
        return dataframe


class YujiFluidStrategy(YujiBaseResearchStrategy):
    """EMA crossover continuation with volume participation."""

    minimal_roi = {
        "0": 0.045,
        "180": 0.02,
        "720": 0.01,
    }

    def populate_entry_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        conditions = [
            crossed_above(dataframe["ema20"], dataframe["ema50"]),
            dataframe["close"] > dataframe["ema200"],
            dataframe["ema200_slope"] > 0,
            dataframe["rsi"].between(45, 68),
            dataframe["volume_ratio"] > 1.1,
        ]
        dataframe.loc[reduce(lambda left, right: left & right, conditions), "enter_long"] = 1
        return dataframe


class YujiSmartMoneyStrategy(YujiBaseResearchStrategy):
    """Liquidity-sweep style reclaim against the prior 20-candle low."""

    minimal_roi = {
        "0": 0.07,
        "360": 0.025,
        "960": 0.01,
    }
    stoploss = -0.035

    def populate_entry_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        prior_low = dataframe["low"].shift(1).rolling(20).min()
        reclaim = (dataframe["low"] < prior_low) & (dataframe["close"] > prior_low)
        conditions = [
            reclaim,
            dataframe["close"] > dataframe["ema50"],
            dataframe["close"] > dataframe["open"],
            dataframe["rsi"].between(35, 62),
            dataframe["volume_ratio"] > 1.15,
        ]
        dataframe.loc[reduce(lambda left, right: left & right, conditions), "enter_long"] = 1
        return dataframe


class YujiBriefRsiReclaimStrategy(YujiBaseResearchStrategy):
    """2026-05-19 TradingView brief RSI-band bullish reclaim hypothesis."""

    minimal_roi = {
        "0": 0.04,
        "360": 0.02,
        "720": 0.01,
    }
    stoploss = -0.02
    trailing_stop = False

    def populate_indicators(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        dataframe = super().populate_indicators(dataframe, metadata)
        dataframe["brief_range_pct"] = dataframe["atr"] / dataframe["close"]
        return dataframe

    def populate_entry_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        conditions = [
            dataframe["rsi"].between(45, 68),
            dataframe["close"] > dataframe["open"],
            dataframe["volume"] > 0,
            dataframe["brief_range_pct"] < 0.08,
        ]
        dataframe.loc[reduce(lambda left, right: left & right, conditions), "enter_long"] = 1
        return dataframe

    def populate_exit_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        conditions = [
            dataframe["rsi"] > 55,
            dataframe["close"] < (dataframe["close"].shift(1) - dataframe["atr"]),
        ]
        dataframe.loc[reduce(lambda left, right: left | right, conditions), "exit_long"] = 1
        return dataframe


class YujiSwarmStrategy(YujiBaseResearchStrategy):
    """Conservative ensemble requiring trend, momentum, and participation agreement."""

    minimal_roi = {
        "0": 0.04,
        "240": 0.02,
        "720": 0.01,
    }
    stoploss = -0.03

    def populate_entry_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        trend_aligned = (dataframe["ema20"] > dataframe["ema50"]) & (dataframe["ema50"] > dataframe["ema200"])
        pullback_reclaim = (dataframe["close"] > dataframe["ema20"]) & (dataframe["close"].shift(1) < dataframe["ema20"].shift(1))
        conditions = [
            trend_aligned,
            pullback_reclaim,
            dataframe["ema200_slope"] > 0,
            dataframe["rsi"].between(48, 66),
            dataframe["volume_ratio"] > 1.0,
            dataframe["range_pct"] < 0.08,
        ]
        dataframe.loc[reduce(lambda left, right: left & right, conditions), "enter_long"] = 1
        return dataframe


class YujiLorentzianKNNStrategy(YujiBaseResearchStrategy):
    """Naive Lorentzian k-NN classifier inspired by jdehorty's ML primitive."""

    timeframe = "4h"
    startup_candle_count = 1400
    minimal_roi = {
        "0": 0.09,
        "720": 0.04,
        "2160": 0.015,
    }
    stoploss = -0.06
    trailing_stop_positive = 0.025
    trailing_stop_positive_offset = 0.055

    def populate_indicators(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        dataframe = super().populate_indicators(dataframe, metadata)
        dataframe["cci"] = cci(dataframe, 20)
        dataframe["adx"] = adx(dataframe, 14)
        dataframe["wt"] = wavetrend(dataframe, 10, 21)
        dataframe["ml_pred"] = lorentzian_knn_prediction(
            dataframe,
            horizon=4,
            neighbors=8,
            lookback=1200,
            sample_step=4,
        )
        dataframe["ema50_slope"] = dataframe["ema50"] - dataframe["ema50"].shift(6)
        return dataframe

    def populate_entry_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        conditions = [
            dataframe["ml_pred"] >= 0.55,
            dataframe["close"] > dataframe["ema200"],
            dataframe["close"] > dataframe["ema50"],
            dataframe["ema50_slope"] > 0,
            dataframe["rsi"].between(42, 65),
            dataframe["adx"] > 15,
            dataframe["volume"] > 0,
        ]
        dataframe.loc[reduce(lambda left, right: left & right, conditions), "enter_long"] = 1
        return dataframe

    def populate_exit_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        conditions = [
            dataframe["ml_pred"] <= -0.65,
            dataframe["close"] < dataframe["ema200"],
            dataframe["rsi"] > 75,
        ]
        dataframe.loc[reduce(lambda left, right: left | right, conditions), "exit_long"] = 1
        return dataframe


class YujiPivotBreakoutStrategy(YujiBaseResearchStrategy):
    """Naive structural pivot breakout after confirmed swing highs."""

    # Bot Lab / paper-observation metadata only.
    # These constants document how the strategy should be observed; they do not
    # change indicators, entries, exits, sizing, or Freqtrade execution behavior.
    OBSERVATION_PROFILE = {
        "profile_id": "pivot_breakout_quality_tier_observation_v1",
        "quality_tiers": ["A+", "A", "B", "C", "D"],
        "tier_usage": "observation_only_not_filtering_or_sizing",
        "paper_pairs": ["BTC/USDT", "ETH/USDT", "SOL/USDT"],
        "paper_timeframe": "4h",
        "requires_explicit_paper_approval": True,
    }

    timeframe = "4h"
    startup_candle_count = 260
    minimal_roi = {
        "0": 0.08,
        "720": 0.035,
        "2160": 0.012,
    }
    stoploss = -0.055
    trailing_stop_positive = 0.025
    trailing_stop_positive_offset = 0.05

    def populate_indicators(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        dataframe = super().populate_indicators(dataframe, metadata)
        left = 4
        right = 4
        pivot_high = dataframe["high"].rolling(left + right + 1, center=True).max() == dataframe["high"]
        pivot_low = dataframe["low"].rolling(left + right + 1, center=True).min() == dataframe["low"]

        confirmed_high = dataframe["high"].where(pivot_high).shift(right)
        confirmed_low = dataframe["low"].where(pivot_low).shift(right)
        dataframe["pivot_high"] = confirmed_high.ffill()
        dataframe["pivot_low"] = confirmed_low.ffill()
        dataframe["pivot_range_pct"] = (dataframe["pivot_high"] - dataframe["pivot_low"]) / dataframe["close"]
        dataframe["breakout_buffer"] = dataframe["atr"] * 0.10
        return dataframe

    def populate_entry_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        breakout = dataframe["close"] > (dataframe["pivot_high"].shift(1) + dataframe["breakout_buffer"])
        prior_below = dataframe["close"].shift(1) <= dataframe["pivot_high"].shift(1)
        conditions = [
            breakout,
            prior_below,
            dataframe["close"] > dataframe["ema200"],
            dataframe["ema200_slope"] > 0,
            dataframe["rsi"].between(45, 70),
            dataframe["volume_ratio"] > 1.05,
            dataframe["pivot_range_pct"].between(0.01, 0.18),
        ]
        dataframe.loc[reduce(lambda left, right: left & right, conditions), "enter_long"] = 1
        return dataframe

    def populate_exit_trend(self, dataframe: DataFrame, metadata: dict) -> DataFrame:
        conditions = [
            dataframe["close"] < dataframe["pivot_low"],
            dataframe["close"] < dataframe["ema200"],
            dataframe["rsi"] > 82,
        ]
        dataframe.loc[reduce(lambda left, right: left | right, conditions), "exit_long"] = 1
        return dataframe
