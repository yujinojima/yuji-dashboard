#!/usr/bin/env python3
"""Small desktop toggle for repeating click/type/Enter or Enter-only actions.

Install the optional automation dependency with:
    python3 -m pip install pyautogui

Run with:
    python3 scripts/perfect_continue_tapper.py
"""

from __future__ import annotations

import tkinter as tk
from dataclasses import dataclass
from tkinter import messagebox

try:
    import pyautogui
except ImportError:  # pragma: no cover - only used for the desktop runtime.
    pyautogui = None


DEFAULT_MESSAGE = "perfect, continue next improvement"
DEFAULT_INTERVAL_SECONDS = 5 * 60


@dataclass
class TapperState:
    running: bool = False
    seconds_left: int = DEFAULT_INTERVAL_SECONDS
    target_position: tuple[int, int] | None = None


class PerfectContinueTapper(tk.Tk):
    def __init__(self) -> None:
        super().__init__()

        self.title("Perfect Continue Tapper")
        self.geometry("460x340")
        self.resizable(False, False)

        self.state = TapperState()
        self.message_var = tk.StringVar(value=DEFAULT_MESSAGE)
        self.interval_var = tk.IntVar(value=DEFAULT_INTERVAL_SECONDS)
        self.enter_only_var = tk.BooleanVar(value=False)
        self.status_var = tk.StringVar(value="Stopped")
        self.target_var = tk.StringVar(value="Target: current cursor position")
        self.countdown_var = tk.StringVar(value="Next send: --:--")
        self.immediate_var = tk.BooleanVar(value=False)

        self._build_ui()
        self._tick()

    def _build_ui(self) -> None:
        outer = tk.Frame(self, padx=16, pady=16)
        outer.pack(fill="both", expand=True)

        tk.Label(outer, text="Message").pack(anchor="w")
        tk.Entry(outer, textvariable=self.message_var).pack(fill="x", pady=(4, 8))

        mode_row = tk.Frame(outer)
        mode_row.pack(fill="x", pady=(0, 12))
        tk.Radiobutton(
            mode_row,
            text="Type message then Enter",
            variable=self.enter_only_var,
            value=False,
        ).pack(side="left")
        tk.Radiobutton(
            mode_row,
            text="Press Enter only",
            variable=self.enter_only_var,
            value=True,
        ).pack(side="left", padx=(12, 0))

        controls = tk.Frame(outer)
        controls.pack(fill="x", pady=(0, 12))

        tk.Label(controls, text="Interval seconds").pack(side="left")
        tk.Spinbox(
            controls,
            from_=1,
            to=86400,
            width=6,
            textvariable=self.interval_var,
            command=self._reset_countdown,
        ).pack(side="left", padx=(8, 16))

        tk.Checkbutton(
            controls,
            text="Send immediately on start",
            variable=self.immediate_var,
        ).pack(side="left")

        target_row = tk.Frame(outer)
        target_row.pack(fill="x", pady=(0, 12))

        tk.Button(target_row, text="Capture Mouse Position", command=self._capture_target).pack(
            side="left"
        )
        tk.Label(target_row, textvariable=self.target_var).pack(side="left", padx=(12, 0))

        button_row = tk.Frame(outer)
        button_row.pack(fill="x", pady=(8, 12))

        self.toggle_button = tk.Button(
            button_row,
            text="Start",
            width=14,
            command=self._toggle_running,
        )
        self.toggle_button.pack(side="left")

        tk.Button(button_row, text="Send Now", width=14, command=self._send_once).pack(
            side="left", padx=(8, 0)
        )

        tk.Label(outer, textvariable=self.status_var).pack(anchor="w", pady=(4, 0))
        tk.Label(outer, textvariable=self.countdown_var).pack(anchor="w", pady=(4, 0))

        hint = (
            "Focus the app/input you want controlled. Move the mouse to a safe corner "
            "to abort PyAutoGUI."
        )
        tk.Label(outer, text=hint, wraplength=380, justify="left", fg="#555").pack(
            anchor="w", pady=(14, 0)
        )

    def _ensure_pyautogui(self) -> bool:
        if pyautogui is not None:
            pyautogui.FAILSAFE = True
            return True

        messagebox.showerror(
            "Missing dependency",
            "Install PyAutoGUI first:\n\npython3 -m pip install pyautogui",
        )
        return False

    def _interval_seconds(self) -> int:
        try:
            seconds = max(1, int(self.interval_var.get()))
        except (tk.TclError, ValueError):
            seconds = DEFAULT_INTERVAL_SECONDS
            self.interval_var.set(seconds)
        return seconds

    def _reset_countdown(self) -> None:
        self.state.seconds_left = self._interval_seconds()
        self._update_countdown_label()

    def _capture_target(self) -> None:
        if not self._ensure_pyautogui():
            return

        x, y = pyautogui.position()
        self.state.target_position = (x, y)
        self.target_var.set(f"Target: {x}, {y}")

    def _toggle_running(self) -> None:
        if self.state.running:
            self.state.running = False
            self.toggle_button.configure(text="Start")
            self.status_var.set("Stopped")
            self.countdown_var.set("Next send: --:--")
            return

        if not self._ensure_pyautogui():
            return

        self.state.running = True
        self.toggle_button.configure(text="Stop")
        self.status_var.set("Running")
        self._reset_countdown()

        if self.immediate_var.get():
            self._send_once()

    def _send_once(self) -> None:
        if not self._ensure_pyautogui():
            return

        message = self.message_var.get().strip() or DEFAULT_MESSAGE

        try:
            if self.state.target_position is not None:
                pyautogui.click(*self.state.target_position)
            else:
                pyautogui.click()

            if self.enter_only_var.get():
                pyautogui.press("enter")
                self.status_var.set("Pressed Enter")
            else:
                pyautogui.write(message, interval=0.01)
                pyautogui.press("enter")
                self.status_var.set("Sent")
        except pyautogui.FailSafeException:
            self.state.running = False
            self.toggle_button.configure(text="Start")
            self.status_var.set("Stopped by fail-safe")
            self.countdown_var.set("Next send: --:--")
        except Exception as exc:  # pragma: no cover - desktop/runtime dependent.
            self.state.running = False
            self.toggle_button.configure(text="Start")
            self.status_var.set("Stopped after error")
            messagebox.showerror("Automation error", str(exc))

    def _tick(self) -> None:
        if self.state.running:
            self.state.seconds_left -= 1

            if self.state.seconds_left <= 0:
                self._send_once()
                self.state.seconds_left = self._interval_seconds()

            self._update_countdown_label()

        self.after(1000, self._tick)

    def _update_countdown_label(self) -> None:
        minutes, seconds = divmod(max(0, self.state.seconds_left), 60)
        self.countdown_var.set(f"Next send: {minutes:02d}:{seconds:02d}")


def main() -> int:
    app = PerfectContinueTapper()
    app.mainloop()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
