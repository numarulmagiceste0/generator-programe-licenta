from __future__ import annotations

import os
import platform
import queue
import subprocess
import sys
import threading
from datetime import datetime
from pathlib import Path
import tkinter as tk
import tkinter.font as tkfont
from tkinter import messagebox
from tkinter import ttk
from tkinter.scrolledtext import ScrolledText

APP_TITLE = "Demonstrator de teoreme în Haskell"

FORMULAS = {
    "1": "Formula 1 — ∀x∀y(P(x) ∧ ¬P(y))",
    "2": "Formula 2 — ∀x∃y∀z(x∈z ↔ ¬(y∈z))",
    "3": "Formula 3 — (axioma intersecției ∧ axioma complementului) ⊨ ∃e∀x¬(x∈e)",
    "4": "Formula 4 — ∀x∃y∀z(x∈z ↔ ¬(z∈y))",
    "5": "Formula 5 — paradoxul lui Russell: ∃R∀X(X∈R ↔ ¬(X∈X))",
}

METHOD_NAMES = {
    "robinson": "Rezoluția Robinson",
    "proprietara": "Rezoluția proprietară",
    "hibrida": "Rezoluția hibridă",
}


class DemonstratorApp:
    def __init__(self, root: tk.Tk) -> None:
        self.root = root
        self.root.title(APP_TITLE)
        self.root.geometry("980x660")
        self.root.minsize(720, 500)
        self.process: subprocess.Popen[str] | None = None
        self.output_queue: queue.Queue[tuple[str, str]] = queue.Queue()
        self.current_report_path: Path | None = None
        self.max_lines_per_tick = 120
        self.max_log_lines = 12000
        self._font_widgets: list[tuple[tk.Widget, str, int, str, str, int]] = []
        self._wrap_widgets: list[tuple[tk.Widget, int]] = []

        self.app_dir = self._application_directory()
        self.workspace_dir = self._workspace_directory()
        self.workspace_dir.mkdir(parents=True, exist_ok=True)

        self.colors = {
            "background": "#071f4a",
            "panel": "#0b2b60",
            "panel_alt": "#0d376f",
            "gold": "#f2c74e",
            "text": "#ffffff",
            "muted": "#c8d4ea",
            "success": "#69e0a8",
            "warning": "#ffd166",
            "danger": "#ff7b7b",
            "button": "#1266c8",
            "button_hover": "#1877e8",
        }

        self._build_ui()
        self._capture_responsive_widgets()
        self.root.bind("<Configure>", self._on_window_resize)
        self._set_icon()
        self.root.after(80, self._drain_queue)
        self.root.protocol("WM_DELETE_WINDOW", self._on_close)

    @staticmethod
    def _application_directory() -> Path:
        if getattr(sys, "frozen", False):
            return Path(sys.executable).resolve().parent
        return Path(__file__).resolve().parent

    @staticmethod
    def _workspace_directory() -> Path:
        documents = Path.home() / "Documents"
        base = documents if documents.exists() else Path.home()
        return base / "DemonstratorTeoremeLicenta"

    def _build_ui(self) -> None:
        c = self.colors
        self.root.configure(bg=c["background"])

        header = tk.Frame(self.root, bg=c["background"], padx=20, pady=10)
        header.pack(fill="x")

        tk.Label(
            header,
            text="Rezoluție Robinson, rezoluție proprietară și rezoluție hibridă",
            font=("Segoe UI", 18, "bold"),
            fg=c["text"],
            bg=c["background"],
        ).pack(anchor="w", pady=(2, 0))

        chooser = tk.Frame(self.root, bg=c["panel"], padx=12, pady=8)
        chooser.pack(fill="x", padx=20, pady=(0, 8))
        chooser.columnconfigure(1, weight=1)

        tk.Label(chooser, text="Formula testată:", font=("Segoe UI", 11, "bold"), fg=c["gold"], bg=c["panel"]).grid(row=0, column=0, sticky="w", padx=(0, 12))

        self.formula_var = tk.StringVar(value="3")
        self.formula_combo = ttk.Combobox(
            chooser,
            state="readonly",
            values=[f"{key}: {value}" for key, value in FORMULAS.items()],
            font=("Segoe UI", 10),
        )
        self.formula_combo.current(2)
        self.formula_combo.grid(row=0, column=1, sticky="ew")
        self.formula_combo.bind("<<ComboboxSelected>>", self._on_formula_change)

        self.negate_var = tk.BooleanVar(value=False)
        self.negate_check = tk.Checkbutton(
            chooser,
            text="Testează negata formulei / conjecturii selectate",
            variable=self.negate_var,
            command=self._on_negate_change,
            font=("Segoe UI", 9, "bold"),
            fg=c["text"],
            bg=c["panel"],
            selectcolor=c["panel_alt"],
            activebackground=c["panel"],
            activeforeground=c["text"],
        )
        self.negate_check.grid(row=1, column=1, sticky="w", pady=(8, 0))

        params = tk.Frame(chooser, bg=c["panel"])
        params.grid(row=2, column=1, sticky="w", pady=(8, 0))

        tk.Label(params, text="Pași Robinson/hibridă:", font=("Segoe UI", 10), fg=c["muted"], bg=c["panel"]).pack(side="left")
        self.steps_var = tk.StringVar(value="30")
        self.steps_entry = tk.Entry(params, textvariable=self.steps_var, width=8, font=("Segoe UI", 10))
        self.steps_entry.pack(side="left", padx=(6, 18))

        tk.Label(params, text="Timp maxim (secunde):", font=("Segoe UI", 10), fg=c["muted"], bg=c["panel"]).pack(side="left")
        self.timeout_var = tk.StringVar(value="100000")
        self.timeout_entry = tk.Entry(params, textvariable=self.timeout_var, width=10, font=("Segoe UI", 10))
        self.timeout_entry.pack(side="left", padx=(6, 0))

        actions = tk.Frame(self.root, bg=c["background"], padx=20)
        actions.pack(fill="x", pady=(0, 8))
        for i in range(3):
            actions.columnconfigure(i, weight=1)

        self.robinson_button = self._make_action_card(
            actions,
            0,
            "Rezoluția Robinson",
            "Transformă formula în clauze și aplică rezoluția Robinson.",
            lambda: self.start_test("robinson"),
        )
        self.proprietary_button = self._make_action_card(
            actions,
            1,
            "Rezoluția proprietară",
            "Uniformizează formula și verifică prin componente FND.",
            lambda: self.start_test("proprietara"),
        )
        self.hybrid_button = self._make_action_card(
            actions,
            2,
            "Rezoluția hibridă",
            "Aplică rezoluția Robinson după negare, skolemizare și uniformizare.",
            lambda: self.start_test("hibrida"),
        )

        status_frame = tk.Frame(self.root, bg=c["panel"], padx=14, pady=8)
        status_frame.pack(fill="x", padx=20, pady=(0, 8))
        for i in range(6):
            status_frame.columnconfigure(i, weight=1)

        self.status_formula = self._status_cell(status_frame, 0, "FORMULA", "3")
        self.status_method = self._status_cell(status_frame, 1, "METODA", "—")
        self.status_start = self._status_cell(status_frame, 2, "START", "—")
        self.status_stop = self._status_cell(status_frame, 3, "STOP", "—")
        self.status_cause = self._status_cell(status_frame, 4, "MOTIV", "—")
        self.status_result = self._status_cell(status_frame, 5, "REZULTAT", "—")

        log_header = tk.Frame(self.root, bg=c["background"], padx=20)
        log_header.pack(fill="x")

        tk.Label(log_header, text="Jurnalul execuției", font=("Segoe UI", 12, "bold"), fg=c["text"], bg=c["background"]).pack(side="left")

        button_bar = tk.Frame(log_header, bg=c["background"])
        button_bar.pack(side="right")

        self.stop_button = tk.Button(
            button_bar,
            text="Oprește testul",
            command=self.stop_test,
            state="disabled",
            font=("Segoe UI", 9, "bold"),
            bg="#8f2d3f",
            fg="white",
            activebackground="#b83a50",
            activeforeground="white",
            relief="flat",
            padx=10,
            pady=4,
            cursor="hand2",
        )
        self.stop_button.pack(side="left", padx=(0, 8))

        self.open_report_button = tk.Button(
            button_bar,
            text="Deschide folderul rapoarte",
            command=self.open_report_folder,
            state="disabled",
            font=("Segoe UI", 10),
            bg=c["panel_alt"],
            fg="white",
            activebackground=c["button"],
            activeforeground="white",
            disabledforeground="#d0d9e4",
            relief="flat",
            padx=14,
            pady=6,
            cursor="hand2",
        )
        self.open_report_button.pack(side="left", padx=(0, 8))

        tk.Button(
            button_bar,
            text="Curăță jurnalul",
            command=lambda: self.log.delete("1.0", "end"),
            font=("Segoe UI", 10),
            bg=c["panel_alt"],
            fg="white",
            activebackground=c["button"],
            activeforeground="white",
            relief="flat",
            padx=14,
            pady=6,
            cursor="hand2",
        ).pack(side="left")

        self.log = ScrolledText(
            self.root,
            height=22,
            font=("Consolas", 9),
            bg="#03142f",
            fg="#e8f0ff",
            insertbackground="white",
            selectbackground="#1d5eaa",
            relief="flat",
            padx=14,
            pady=12,
            wrap="word",
        )
        self.log.pack(fill="both", expand=True, padx=20, pady=(5, 14))
        self.log.tag_configure("title", foreground=c["gold"])
        self.log.tag_configure("success", foreground=c["success"])
        self.log.tag_configure("warning", foreground=c["warning"])
        self.log.tag_configure("error", foreground=c["danger"])
        self.log.tag_configure("muted", foreground=c["muted"])

    def _make_action_card(self, parent: tk.Widget, column: int, title: str, detail: str, command) -> tk.Button:
        c = self.colors
        frame = tk.Frame(parent, bg=c["panel_alt"], highlightbackground="#6ea8ff", highlightthickness=1, padx=12, pady=9)
        pad = (0, 8) if column == 0 else ((8, 8) if column == 1 else (8, 0))
        frame.grid(row=0, column=column, sticky="nsew", padx=pad)
        tk.Label(frame, text=title, font=("Segoe UI", 13, "bold"), fg=c["text"], bg=c["panel_alt"]).pack(anchor="w")
        tk.Label(frame, text=detail, font=("Segoe UI", 8), fg=c["muted"], bg=c["panel_alt"], wraplength=280, justify="left").pack(anchor="w", pady=(4, 8))
        button = tk.Button(
            frame,
            text="Pornește testul",
            command=command,
            font=("Segoe UI", 9, "bold"),
            bg=c["button"],
            fg="white",
            activebackground=c["button_hover"],
            activeforeground="white",
            disabledforeground="#d0d9e4",
            relief="flat",
            padx=12,
            pady=5,
            cursor="hand2",
        )
        button.pack(anchor="w")
        return button

    def _status_cell(self, parent: tk.Widget, column: int, title: str, value: str) -> tk.Label:
        c = self.colors
        frame = tk.Frame(parent, bg=c["panel"])
        frame.grid(row=0, column=column, sticky="nsew", padx=7)
        tk.Label(frame, text=title, font=("Segoe UI", 8, "bold"), fg=c["gold"], bg=c["panel"]).pack(anchor="w")
        label = tk.Label(frame, text=value, font=("Segoe UI", 9, "bold"), fg=c["text"], bg=c["panel"], wraplength=220, justify="left")
        label.pack(anchor="w", pady=(3, 0))
        return label

    def _capture_responsive_widgets(self) -> None:
        self._font_widgets.clear()
        self._wrap_widgets.clear()

        def walk(widget: tk.Widget) -> None:
            try:
                font_name = widget.cget("font")
                font_info = tkfont.Font(font=font_name).actual()
                base_size = abs(int(font_info.get("size", 9)))
                minimum_size = 7 if base_size <= 10 else 8
                self._font_widgets.append(
                    (
                        widget,
                        str(font_info.get("family", "Segoe UI")),
                        base_size,
                        str(font_info.get("weight", "normal")),
                        str(font_info.get("slant", "roman")),
                        minimum_size,
                    )
                )
            except Exception:
                pass

            try:
                wrap = int(float(widget.cget("wraplength")))
                if wrap > 0:
                    self._wrap_widgets.append((widget, wrap))
            except Exception:
                pass

            for child in widget.winfo_children():
                walk(child)

        walk(self.root)
        self._on_window_resize()

    def _on_window_resize(self, event=None) -> None:
        if event is not None and event.widget is not self.root:
            return

        width = max(self.root.winfo_width(), 1)
        height = max(self.root.winfo_height(), 1)
        scale = min(width / 980.0, height / 660.0)
        scale = max(0.70, min(1.05, scale))

        for widget, family, base_size, weight, slant, minimum_size in self._font_widgets:
            try:
                new_size = max(minimum_size, int(round(base_size * scale)))
                widget.configure(font=(family, new_size, weight, slant))
            except Exception:
                pass

        wrap_scale = max(0.45, min(1.10, width / 980.0))
        for widget, base_wrap in self._wrap_widgets:
            try:
                widget.configure(wraplength=max(80, int(base_wrap * wrap_scale)))
            except Exception:
                pass

    def _set_icon(self) -> None:
        for path in [self.app_dir / "assets" / "icon.png", self.app_dir / "icon.png"]:
            if path.exists():
                try:
                    image = tk.PhotoImage(file=str(path))
                    self.root.iconphoto(True, image)
                    self._icon_reference = image
                    break
                except tk.TclError:
                    pass

    def _on_formula_change(self, _event=None) -> None:
        selected = self.formula_combo.get()
        formula_id = selected.split(":", 1)[0].strip()
        self.formula_var.set(formula_id)
        self._update_formula_status()

    def _on_negate_change(self) -> None:
        self._update_formula_status()

    def _update_formula_status(self) -> None:
        suffix = " negată" if self.negate_var.get() else ""
        self.status_formula.config(text=f"{self.formula_var.get()}{suffix}")

    def _backend_path(self) -> Path | None:
        system = platform.system().lower()
        names = ["test_multime_vida_backend.exe"] if system == "windows" else ["test_multime_vida_backend"]
        candidates: list[Path] = []
        for name in names:
            candidates.extend([self.app_dir / name, self.app_dir / "backend" / name, self.app_dir / "src" / name])
        for candidate in candidates:
            if candidate.exists():
                return candidate
        return None

    def _positive_int_from_entry(self, value: str, label: str) -> int | None:
        text = value.strip()
        if not text.isdigit() or int(text) <= 0:
            messagebox.showerror("Parametru invalid", f"{label} trebuie să fie un număr întreg pozitiv.")
            return None
        return int(text)

    def start_test(self, method: str) -> None:
        if self.process is not None:
            messagebox.showinfo("Test în desfășurare", "Așteaptă terminarea testului curent sau oprește-l.")
            return

        backend = self._backend_path()
        if backend is None:
            messagebox.showerror(
                "Motorul Haskell lipsește",
                "Nu am găsit executabilul test_multime_vida_backend.\n\nRulează build.py sau descarcă arhiva construită de GitHub Actions.",
            )
            return

        formula_id = self.formula_var.get()
        negated = self.negate_var.get()
        steps = self._positive_int_from_entry(self.steps_var.get(), "Numărul de pași")
        if steps is None:
            return
        timeout_seconds = self._positive_int_from_entry(self.timeout_var.get(), "Timpul maxim")
        if timeout_seconds is None:
            return
        method_name = METHOD_NAMES.get(method, method)
        start_text = datetime.now().strftime("%d.%m.%Y %H:%M:%S")

        self.current_report_path = None
        self.open_report_button.config(state="disabled")
        self.status_formula.config(text=f"{formula_id}{' negată' if negated else ''}")
        self.status_method.config(text=method_name)
        self.status_start.config(text=start_text)
        self.status_stop.config(text="—")
        self.status_cause.config(text="În execuție", fg=self.colors["warning"])
        self.status_result.config(text="—", fg=self.colors["text"])
        self._set_buttons_running(True)

        self._append_log("\n" + "=" * 78 + "\n", "muted")
        self._append_log(f"Pornire: {method_name}\n", "title")
        self._append_log(f"Formula: {FORMULAS.get(formula_id, formula_id)}\n", "muted")
        self._append_log(f"Negată înainte de test: {'DA' if negated else 'NU'}\n", "muted")
        self._append_log(f"Pași: {steps}; timp maxim: {timeout_seconds} secunde\n", "muted")
        self._append_log(f"Ora locală start: {start_text}\n", "muted")

        thread = threading.Thread(target=self._run_backend, args=(backend, formula_id, method, negated, steps, timeout_seconds), daemon=True)
        thread.start()

    def _run_backend(self, backend: Path, formula_id: str, method: str, negated: bool, steps: int, timeout_seconds: int) -> None:
        creationflags = 0
        startupinfo = None
        if os.name == "nt":
            creationflags = getattr(subprocess, "CREATE_NO_WINDOW", 0)
            startupinfo = subprocess.STARTUPINFO()
            startupinfo.dwFlags |= subprocess.STARTF_USESHOWWINDOW

        args = [str(backend), "--formula", formula_id, "--metoda", method, "--pasi", str(steps), "--timeout", str(timeout_seconds)]
        if negated:
            args.append("--negata")

        try:
            self.process = subprocess.Popen(
                args,
                cwd=str(self.workspace_dir),
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                encoding="utf-8",
                errors="replace",
                bufsize=1,
                creationflags=creationflags,
                startupinfo=startupinfo,
            )
            assert self.process.stdout is not None
            for raw_line in self.process.stdout:
                self.output_queue.put(("line", raw_line.rstrip("\r\n")))
            return_code = self.process.wait()
            self.output_queue.put(("finished", str(return_code)))
        except Exception as exc:
            self.output_queue.put(("launch_error", str(exc)))
        finally:
            self.process = None

    def _drain_queue(self) -> None:
        processed = 0
        try:
            while processed < self.max_lines_per_tick:
                kind, payload = self.output_queue.get_nowait()
                processed += 1
                if kind == "line":
                    self._handle_backend_line(payload)
                elif kind == "finished":
                    self._finish_gui_run(int(payload))
                elif kind == "launch_error":
                    self._append_log(f"Eroare la pornirea motorului: {payload}\n", "error")
                    self.status_cause.config(text="Eroare de pornire", fg=self.colors["danger"])
                    self._finish_gui_run(-1)
        except queue.Empty:
            pass
        self.root.after(20 if processed == self.max_lines_per_tick else 80, self._drain_queue)

    def _handle_backend_line(self, line: str) -> None:
        tag = ""
        text = line
        if line.startswith("EVENIMENT|"):
            parts = line.split("|", 3)
            if len(parts) == 4:
                _, event_type, method, message = parts
                if event_type in {"START", "START_TOTAL"}:
                    tag = "title"
                elif event_type in {"FINAL", "FINAL_TOTAL", "RELATIE", "RAPORT", "RAPORT_FINAL"}:
                    tag = "success"
                elif event_type == "PAS":
                    tag = "warning"
                self._parse_event(event_type, message)
                text = self._format_event(event_type, method, message)
        elif "STACK_OVERFLOW" in line or "EROARE" in line:
            tag = "error"
        elif "TIMEOUT" in line or "LIMITA_PASI" in line:
            tag = "warning"
        self._append_log(text + "\n", tag)

    @staticmethod
    def _display_method(method: str) -> str:
        return {
            "ROBINSON": "Rezoluția Robinson",
            "PROPRIETARA": "Rezoluția proprietară",
            "HIBRIDA": "Rezoluția hibridă",
            "TOTAL": "Total",
        }.get(method, method)

    @staticmethod
    def _format_event(event_type: str, method: str, message: str) -> str:
        if event_type in {"RAPORT", "RAPORT_FINAL"}:
            return message
        if event_type == "PAS":
            return f"[{DemonstratorApp._display_method(method)}] {message}"
        if event_type in {"START", "START_TOTAL"}:
            return f"[{DemonstratorApp._display_method(method)}] START: {message}"
        if event_type in {"FINAL", "FINAL_TOTAL"}:
            return f"[{DemonstratorApp._display_method(method)}] FINAL: {message}"
        if event_type == "RELATIE":
            return f"[{DemonstratorApp._display_method(method)}] {message}"
        return f"[{event_type} | {DemonstratorApp._display_method(method)}] {message}"

    def _parse_event(self, event_type: str, message: str) -> None:
        if event_type in {"RAPORT", "RAPORT_FINAL"}:
            path_text = message.split(":", 1)[1].strip() if ":" in message else message.strip()
            self.current_report_path = Path(path_text)
            self.open_report_button.config(state="normal")
            return

        if event_type in {"FINAL", "FINAL_TOTAL"}:
            cause = message.split(";", 1)[0].strip()
            stop = self._field(message, "stop")
            result = self._field(message, "rezultat")
            if stop:
                self.status_stop.config(text=stop)
            self.status_cause.config(text=self._human_cause(cause), fg=self._cause_color(cause))
            if result:
                self.status_result.config(text=self._shorten_result(result), fg=self._cause_color(cause) if cause != "REZULTAT" else self.colors["success"])
        elif event_type == "RELATIE":
            self.status_result.config(text=self._shorten_result(message), fg=self.colors["success"])

    @staticmethod
    def _field(message: str, name: str) -> str | None:
        prefix = name + "="
        parts = [part.strip() for part in message.split(";")]
        for part in parts:
            if part.startswith(prefix):
                return part[len(prefix):].strip()
        return None

    @staticmethod
    def _shorten_result(text: str) -> str:
        text = " ".join(text.split())
        return text if len(text) <= 140 else text[:137] + "..."

    @staticmethod
    def _human_cause(cause: str) -> str:
        return {
            "REZULTAT": "Rezultat obținut",
            "LIMITA_PASI": "Limită de pași",
            "TIMEOUT": "Timeout",
            "STACK_OVERFLOW": "Stack overflow",
            "EROARE": "Eroare",
        }.get(cause, cause)

    def _cause_color(self, cause: str) -> str:
        if cause == "REZULTAT":
            return self.colors["success"]
        if cause in {"LIMITA_PASI", "TIMEOUT"}:
            return self.colors["warning"]
        return self.colors["danger"]

    def _append_log(self, text: str, tag: str = "") -> None:
        self.log.insert("end", text, tag)
        self._trim_log_if_needed()
        self.log.see("end")

    def _trim_log_if_needed(self) -> None:
        try:
            line_count = int(self.log.index("end-1c").split(".", 1)[0])
        except Exception:
            return
        if line_count > self.max_log_lines:
            delete_until = line_count - self.max_log_lines
            self.log.delete("1.0", f"{delete_until}.0")

    def _set_buttons_running(self, running: bool) -> None:
        state = "disabled" if running else "normal"
        self.robinson_button.config(state=state)
        self.proprietary_button.config(state=state)
        self.hybrid_button.config(state=state)
        self.formula_combo.config(state="disabled" if running else "readonly")
        self.negate_check.config(state="disabled" if running else "normal")
        self.stop_button.config(state="normal" if running else "disabled")

    def _finish_gui_run(self, return_code: int) -> None:
        self._set_buttons_running(False)
        if return_code == 0:
            self._append_log("\nProces terminat normal.\n", "success")
            if self.status_cause.cget("text") == "În execuție":
                self.status_cause.config(text="Terminat", fg=self.colors["success"])
        else:
            self._append_log(f"\nProces terminat cu codul {return_code}.\n", "error")
            self.status_cause.config(text=f"Cod {return_code}", fg=self.colors["danger"])

    def stop_test(self) -> None:
        if self.process is None:
            return
        try:
            self.process.terminate()
            self._append_log("\nOprire cerută de utilizator.\n", "warning")
            self.status_stop.config(text=datetime.now().strftime("%d.%m.%Y %H:%M:%S"))
            self.status_cause.config(text="Oprit manual", fg=self.colors["warning"])
        except Exception as exc:
            self._append_log(f"Nu am putut opri procesul: {exc}\n", "error")

    def open_report_folder(self) -> None:
        target = None
        if self.current_report_path is not None:
            target = self.current_report_path.parent
        else:
            backend = self._backend_path()
            if backend is not None:
                target = backend.parent / "rapoarte_demonstrator"
        if target is None:
            messagebox.showinfo("Folder rapoarte", "Încă nu există un raport pentru această rulare.")
            return
        target.mkdir(parents=True, exist_ok=True)
        try:
            if os.name == "nt":
                os.startfile(str(target))  # type: ignore[attr-defined]
            elif sys.platform == "darwin":
                subprocess.Popen(["open", str(target)])
            else:
                subprocess.Popen(["xdg-open", str(target)])
        except Exception as exc:
            messagebox.showerror("Nu pot deschide folderul", str(exc))

    def _on_close(self) -> None:
        if self.process is not None:
            if not messagebox.askyesno("Test în desfășurare", "Există un test în rulare. Îl opresc și închid aplicația?"):
                return
            try:
                self.process.terminate()
            except Exception:
                pass
        self.root.destroy()


def main() -> None:
    root = tk.Tk()
    DemonstratorApp(root)
    root.mainloop()


if __name__ == "__main__":
    main()
