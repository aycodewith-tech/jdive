# Jdive

**A local-first AI agent harness for macOS — with a notch.**

Jdive drives your Mac the way you would: it reads the screen, clicks, types, runs
shell commands, browses the web, writes files, schedules work, learns from what
worked, and repairs itself. It lives in a pill-shaped window that hangs from the
top of the display, like a notch. Talk to it with your voice, watch it work on
your screen, and stop it with one hotkey.

Unlike cloud assistants, nothing leaves your machine except the model calls you
configure. Your data, your history and your learnings stay in `~/.jmak5`.

[![Release](https://img.shields.io/badge/release-5.0.1-blue)](https://github.com/aycodewith-tech/jdive/releases)
[![Platform](https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey)](https://www.apple.com/macos)
[![Python](https://img.shields.io/badge/python-3.9%2B-3776AB?logo=python&logoColor=white)](https://www.python.org)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Selftest](https://img.shields.io/badge/selftest-19%2F19%20passing-brightgreen)]()

---

## Table of contents

- [Highlights](#highlights)
- [The notch window](#the-notch-window)
- [Installation](#installation)
- [Quick start](#quick-start)
- [Features](#features)
- [Built-in tools](#built-in-tools)
- [Project structure](#project-structure)
- [Configuration and data](#configuration-and-data)
- [Keyboard shortcuts](#keyboard-shortcuts)
- [Security and permissions](#security-and-permissions)
- [Self-repair](#self-repair)
- [Verification](#verification)
- [Requirements](#requirements)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

---

## Highlights

**Notch-native interface.**
A 330 × 40 pill at the top centre of the display, above the menu bar. Click it
and it opens into the full app. Drag it anywhere. The whole interface is one
window that changes size, not three separate windows.

**83 tools out of the box.**
Screen reading, accessibility-tree inspection, mouse and keyboard control, shell
access, file management, web search and fetch, HTTP requests, scheduling,
subagents, attachments, charts, diagrams and more.

**18 feature modules.**
Multi-agent collaboration, workflow automation, long-term memory, project
workspaces, encrypted vault, audit log with undo, task replay, a code editor, an
agent browser, a dashboard, and a voice-only floating bar.

**Self-repair.**
Tell Jdive to fix what is broken on your machine and it will diagnose the
install, repair corrupt state, and report exactly what it changed.

**It shows you what it is doing.**
A red line traces the edge of the screen while the agent controls the computer.
No surprise clicks, no invisible automation.

**Everything is local.**
Conversations, learnings, profiles, keys and knowledge live in `~/.jmak5` on
your disk. The only network calls are the model requests you configure.

---

## The notch window

Jdive's window is borderless, transparent and always on top. It anchors itself
to the top-centre of the main display and animates between three sizes with an
ease-out curve at 90 fps.

| State | Size | What it shows |
| --- | --- | --- |
| **Pill** | 330 × 40 | The brand, a live status orb and the current state: idle, working, listening or needs-you |
| **Panel** | 470 × 640 | The full app, compact, hanging from the notch |
| **Wide** | 940 × 784 | The app with room to breathe |

- Click the pill to expand it. Click the collapse control to return to the pill.
- Drag the window to move it anywhere on the display.
- Drag a corner to resize it.
- The window sits at `NSPopUpMenuWindowLevel`, joins all Spaces and is visible
  over full-screen apps.
- It re-anchors to the top centre of the main display on every launch.

The notch is a shell around the same server the app has always run: the panel
loads `/` in an iframe, so the entire interface, every route and every tool is
the one and the same. A compact skin tightens the geometry for the smaller
widths. No agent logic, tool logic or computation lives in the notch layer.

---

## Installation

### Option 1 — the installer (recommended)

1. Download `Jdive-5.0.1.dmg` from the
   [releases page](https://github.com/aycodewith-tech/jdive/releases).
2. Open the DMG and drag **Jdive** onto **Applications**.
3. Open Jdive from Applications or Launchpad.

The app opens in its own window — no Terminal, no browser tab.

> **First launch on another Mac.** The build is signed with a local
> *Jdive Local Signing* certificate — it is not notarised by Apple, and the
> certificate does not exist on any other machine. If the DMG travelled
> through a download or AirDrop, macOS will refuse the first open.
> Right-click the app and choose **Open** once, or run:
>
> ```bash
> xattr -dr com.apple.quarantine /Applications/Jdive.app
> ```

### Option 2 — run from source

```bash
git clone https://github.com/aycodewith-tech/jdive.git
cd jdive
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python3 app.py
```

You can also double-click `run.command`, which uses `.venv/bin/python` when a
virtual environment is present.

### Option 3 — build the app yourself

```bash
./build_mac.sh
```

The script runs five steps and stops on the first failure:

1. `python3 app.py --selftest` — the source selftest, 19 sections
2. PyInstaller to `dist/Jdive.app`, from `Jdive.spec`
3. Bundle checks — executable present, `plutil -lint`, `codesign --verify --deep --strict`
4. **The selftest again, inside the frozen bundle** — the verdict is the exit code
5. The installer `dist/Jdive-5.0.1.dmg`, verified with `hdiutil verify`

---

## Quick start

1. **Launch Jdive.** The pill appears at the top centre of the display.
2. **Add a model.** Open **Settings** and enter an API key for any supported
   provider: OpenAI, Anthropic, Gemini, DeepSeek, Groq, Mistral, OpenRouter or a
   local Ollama server.
3. **Grant permissions.** The first time a feature needs Accessibility, Screen
   Recording or the Microphone, macOS asks. Grant it in
   **System Settings ▸ Privacy & Security**.
4. **Ask for something.** Type in the composer, or hold **Option + F8** and talk.

Try: *"What is on my screen?"*, *"Open Firefox and search for the weather in
my city"*, *"Find every file over 100 MB in my Downloads folder"*.

---

## Features

Every module lives in `j4/`. `j4/__init__.py` is the hub: it imports each
module, collects its `GET` and `POST` routes, mounts them under
`/api/j4/<route>`, and hands every module the live app handles at boot
(`run_agent`, `call_tool`, `cancel_run`, the event bus). A module that fails to
import is skipped and reported by `/api/j4/health` — it can never take the app
down.

| # | Feature | Module |
| --- | --- | --- |
| 1 | Multi-agent system, personalities and collaboration | `j4/agents.py` |
| 2 | Context awareness, self-correction, planning, long-term memory | `j4/cognition.py` |
| 3 | Knowledge base and personal memory | `j4/knowledge.py` |
| 4 | Agent skills — the step-by-step procedures Jdive follows | `j4/skills.py` |
| 5 | Workflow automation engine | `j4/workflow.py` |
| 6 | System intelligence and monitoring | `j4/sysmon.py` |
| 7 | Security, permissions, encrypted vault, audit, undo | `j4/security.py` |
| 8 | Agent activity warning, visual mouse, global overlay, background mode | `j4/overlay.py` |
| 9 | Agent browser, code editor, local AI models | `j4/devenv.py` |
| 10 | Web app integrations | `j4/integration.py` |
| 11 | Jdive App Store — build, install and import web apps | `j4/appstore.py` |
| 12 | Task replay and project workspaces | `j4/workspaces.py` |
| 13 | Brain Box and continuous mode | `j4/brainbox.py` |
| 14 | Dashboard, notifications and panel layout | `j4/dashboard.py` |
| 15 | Appearance and performance modes | `j4/appearance.py` |
| 16 | Sky voice bar — voice-only floating window | `j4/skyvoice.py` |
| 17 | Three-tier prompt builder | `j4/prompt.py` |
| 18 | Shared store helpers | `j4/store.py` |

### Workflow automation

IF / ELSE branching, three-attempt retry, inbound webhooks, eight templates, AI
generation, run history, file watching and website watching.

### Multi-agent collaboration

Review pipelines (`work → review → fix`) and debates
(`advocate → critic → judge`), with every session kept for inspection.

### Security

Catastrophic commands refused, `sudo` refused, blocked apps, protected system
paths, confirmation before deleting files or anything financial, a Fernet
encryption vault for credentials, secret detection in outgoing text, an undo
journal and an emergency stop that gates everything. Every area can be set to
`allow`, `ask` or `deny` in **Settings ▸ Security ▸ Permissions**.

### Sky voice bar

A small always-on-top glass bar with one control: the microphone. Tap it, speak,
and Jdive answers in the bar and out loud. It is a native `NSPanel` drawn
entirely in `drawRect:` — no subviews, no web view — and the microphone is kept
warm so the first tap responds in under 2 milliseconds.

---

## Built-in tools

Jdive exposes **83 tools** to the agent. They are grouped here by what they do.

| Group | Tools |
| --- | --- |
| **Screen and UI** | `screenshot`, `read_screen`, `see_screen`, `view_image`, `ui_dump`, `find_element`, `wait_for_element`, `click_text`, `click_element`, `screen_size` |
| **Input** | `tap`, `swipe`, `scroll`, `long_press`, `type_text`, `press_key`, `clipboard_get`, `clipboard_set`, `wake_screen`, `lock_screen` |
| **System** | `shell`, `device_info`, `battery_status`, `wifi_status`, `volume_set`, `brightness_get`, `brightness_set`, `wifi_toggle`, `airplane_toggle`, `reboot`, `notify`, `toast`, `tts_speak` |
| **Apps** | `launch_app`, `list_apps`, `force_stop`, `install_app`, `uninstall_app`, `clear_app_data`, `open_url` |
| **Files** | `read_file`, `write_file`, `list_dir`, `search_files`, `home` |
| **Web** | `web_search`, `web_fetch`, `http_request` |
| **Comms** | `send_sms`, `send_whatsapp`, `send_email`, `call_number`, `share_text` |
| **Scheduling** | `schedule_add`, `schedule_list`, `schedule_remove` |
| **Agent control** | `plan_task`, `update_step`, `get_plan`, `task_complete`, `ask_user`, `wait`, `spawn_subagent`, `spawn_subagent_batch` |
| **Memory** | `recall_similar_tasks`, `journal_note`, `journal_read`, `skill_get`, `skill_feedback` |
| **Extensibility** | `write_plugin`, `reload_plugins`, `list_app_connectors`, `open_app_connector` |
| **Attachments** | `list_attachments`, `read_attachment`, `view_attachment` |
| **Views** | `create_chart`, `create_diagram`, `create_html_view` |

Tools that can change your machine are marked as mutating, and go through the
security gate before they run and through the replay recorder after.

---

## Project structure

```
jdive/
├── app.py                  the server: the web UI, the API, the native window
├── brain.py                the agent loop, tool dispatch, system prompt
├── tools.py                83 tool implementations and their schemas
├── j4/                     the 18 feature modules
│   ├── __init__.py         the hub: route collection and boot handles
│   ├── agents.py           multi-agent system, personalities, collaboration
│   ├── cognition.py        context, self-correction, planning, memory
│   ├── knowledge.py        knowledge base and personal memory
│   ├── skills.py           agent skills
│   ├── workflow.py         workflow automation engine
│   ├── sysmon.py           system intelligence and monitoring
│   ├── security.py         permissions, vault, audit, undo
│   ├── overlay.py          activity warning, visual mouse, overlay, background
│   ├── devenv.py           agent browser, code editor, local models
│   ├── integration.py      web app integrations
│   ├── appstore.py         the Jdive App Store
│   ├── workspaces.py       task replay and project workspaces
│   ├── brainbox.py         Brain Box and continuous mode
│   ├── dashboard.py        dashboard, notifications, layout
│   ├── appearance.py       appearance and performance modes
│   ├── skyvoice.py         the Sky voice bar
│   ├── prompt.py           three-tier prompt builder
│   └── store.py            shared helpers
├── j4_ui.py                the CSS and JS for the feature modules
├── jdive_notch.py          the notch window: sizing, animation, anchoring
├── jdive_launcher.py       the frozen entry point for the .app bundle
├── ptt.py                  hold-to-talk: global hotkey and speech recognition
├── voice.py                speech capture and synthesis
├── profiles.py             user profiles: create, switch, back up, restore
├── journal.py              the agent's journal
├── selfrepair.py           self diagnosis and repair
├── Jdive.spec              the PyInstaller specification
├── build_mac.sh            build the app bundle and the installer
├── jdive_icon.icns         the app icon
├── requirements.txt        dependencies
├── run.command             double-click launcher for a source checkout
└── LICENSE                 MIT
```

### Where the features hook into the agent

| Hook | File | What it does |
| --- | --- | --- |
| System prompt | `brain.py` | Context, memory, personal profile, knowledge, project and integration blocks |
| Tool dispatch | `brain.py` | `security.gate_tool()` before, `workspaces.record_action()` after |
| Run start and end | `brain.py` | Overlay activity and replay begin and end |
| `/api/run` | `app.py` | `brainbox.build_prefix()` appended to the message |
| Hard Stop | `app.py` | Stops the module workers, continuous mode and the overlay |
| `/api/j4/*` | `app.py` | 65 GET and 144 POST routes |

Every hook is wrapped in `try` and `except`, so a failure in one of them leaves
the original behaviour intact.

---

## Configuration and data

| Path | What it holds |
| --- | --- |
| `~/.jmak5` | All app data. Override with `JMAK5_HOME` or `JMAK_HOME` |
| `~/.jmak5/settings.json` | Provider, key, model, reasoning effort and preferences |
| `~/.jmak5/sessions.json` | Chat history |
| `~/.jmak5/learnings.json` | Learned approaches from past tasks |
| `~/.jmak5/schedules.json` | Scheduled tasks |
| `~/.jmak5/skills/` | Tools and skills you wrote for yourself (`plugins/` holds migrated legacy entries) |
| `~/Library/Logs/Jdive/jdive.log` | The log file when running as the bundled app |
| `http://127.0.0.1:8791` | The local server. If 8791 is busy, the next free port is used and logged |

Set your model in **Settings**, or with the `API_KEY` and `MODEL` environment
variables. Supported providers: OpenAI, Anthropic, Gemini, DeepSeek, Groq,
Mistral, OpenRouter and Ollama for local models.

---

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| **Option + F8** | Hold to talk (push to talk). Configurable in Settings |
| **⌥ Space** | Show or hide the Sky voice bar |
| **⌘ ⇧ Space** | Show or hide the global overlay |
| **Hard Stop** button | Force-stop the agent immediately, whatever it is doing |
| **Disconnect** button | Stop the server and close the app |

Global shortcuts need **Accessibility** permission. Until it is granted, the
buttons inside the app do the same thing, and the API reports the exact reason.

---

## Security and permissions

Jdive is designed to be useful first, and careful where it matters most.

- Security is **permissive by default**, so the app behaves as expected, with
  these exceptions: catastrophic commands (`rm -rf /`, `sudo`, `curl | sh`),
  protected system paths (`/System`, `/usr/bin`, `~/.ssh`), blocked apps
  (Terminal, Keychain, 1Password) and confirmation before deleting files or
  anything financial.
- Flip any area to `ask` or `deny` in **Settings ▸ Security ▸ Permissions**.
- Jdive's own data folder is always writable, whatever `allowed_roots` says.
- Credentials are stored in an encrypted vault, not in plain JSON.
- A red line traces the screen edge while the agent controls the computer.
- Push-to-talk, the Sky bar and the overlay hotkeys each need macOS
  Accessibility permission. The app reports precisely which permission is
  missing and why, rather than failing silently.
- Continuous mode, collaborations, workflows and background tasks need a model
  runner. Without an API key they are planned and saved, and say so honestly
  instead of pretending to have run.

---

## Self-repair

Jdive can diagnose and repair its own installation.

Open **Self Diagnosis** in the sidebar, or ask the agent to *"fix every broken
tool on this machine"*. It checks dependencies, routes, modules, the data folder
and the configuration, repairs what it can, and keeps a `.broken` copy of
anything it replaces.

The selftest includes a self-repair case: it reports 92% healthy, corrupts a
file, repairs it with four fixes, and confirms the backup was kept.

---

## Verification

Jdive ships with its own test suite. Run it yourself:

```bash
python3 app.py --selftest
```

The suite runs **19 sections** against a temporary data folder with real HTTP
calls, real file writes, real rollbacks and real vault encryption. It ends with:

```
Jdive selftest complete.
```

Covered, among much else: 83 unique tools; the learning store; profiles; self
repair; themes; all 18 feature modules; 65 GET and 144 POST routes; agent
collaboration executing two real turns; workflow branching, retry, webhooks and
sanitisers; system monitoring; security refusals and undo; the agent browser
fetching a live page; the code editor writing, checking and running a file;
local model discovery; the app store; replay; workspaces; the Brain Box; the
dashboard; and the served page's own UI.

To verify a built app, run the selftest inside the bundle:

```bash
/Applications/Jdive.app/Contents/MacOS/Jdive --selftest
echo $?          # 0 = every section passed
tail -3 ~/Library/Logs/Jdive/jdive.log
```

---

## Requirements

| | |
| --- | --- |
| **OS** | macOS 12 Monterey or later. Built and tested on macOS 15.7.9 |
| **Python** | 3.9 or later (for running from source) |
| **Disk** | About 4 MB for the source; 149 MB for the app bundle; 209 MB with the installer |
| **Model** | An API key for a supported provider, or a local Ollama server |
| **Mouse and keyboard** | `cliclick` via Homebrew: `brew install cliclick` |

Core dependencies: `requests`, `Pillow`, `psutil`, `cryptography`, `pywebview`,
`pyobjc` (Cocoa, Quartz, AVFoundation, Speech) and `pynput`. The optional
`sounddevice` package enables the Whisper fallback for speech recognition.

The macOS app bundle additionally ships: `pyobjc` bindings for AppKit, WebKit,
Quartz, Vision, Speech and AVFoundation, plus `numpy`, `audioop`, `bottle` and
`cryptography`.

**When the app is packaged:** the launcher adds the standard Homebrew
locations to `PATH`, because an app opened from Finder only gets
`/usr/bin:/bin:/usr/sbin:/sbin`. Without that, `cliclick`, `node`, `ollama` and
`brew` would look missing in the GUI although they work in a terminal.

---

## Troubleshooting

**The app will not open, with a message that it cannot be verified.**
Locally signed, not notarised. Jdive is signed with the builder's own
certificate, which macOS on a different machine has no reason to trust.
Right-click the app and choose **Open** once, or run
`xattr -dr com.apple.quarantine /Applications/Jdive.app`.

**A hotkey or voice feature does nothing.**
Open **System Settings ▸ Privacy & Security** and enable Jdive under
**Accessibility** and **Screen Recording**. macOS pins such a grant to the
app's code signature. Builds from this repo are signed with a fixed local
identity (*Jdive Local Signing*), so the grant survives rebuilds — as long as
that certificate stays in your login keychain. If the identity is missing the
build falls back to ad-hoc signing, which pins the grant to the exact binary
and forces you to enable the permissions again after every rebuild.

**The port is in use.**
The default is 8791. If it is taken, Jdive picks the next free port and logs
it. The address is shown in the log file and in the sidebar tooltip.

**A tool reports that a dependency is missing.**
Run **Self Diagnosis**, or install it — for example `brew install cliclick`.
Jdive tells you exactly which dependency a tool needs and whether the rest of
the app is unaffected.

**The window is off screen.**
Quit Jdive and open it again. The notch re-anchors to the top centre of the
main display on every launch, so a window that ended up on a disconnected
display comes back where it belongs.

---

## Contributing

Issues and pull requests are welcome.

```bash
git clone https://github.com/aycodewith-tech/jdive.git
cd jdive
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python3 app.py --selftest        # should exit 0 before you change anything
```

Please run the selftest before opening a pull request, and describe which
section you added or changed. If you are adding a feature module, follow the
pattern in `j4/`: expose `GET` and `POST` dicts, keep every hook wrapped in
`try` and `except`, and add a selftest section that proves it works against real
files and real HTTP calls.

---

## License

Released under the [MIT License](LICENSE).

Copyright © 2025 aycodewith-tech.

---

*Jdive is a local automation harness. It can read your screen, control your
mouse and keyboard, and run commands on your machine. Read the security
permissions before you hand it a task you would not want to go wrong, and keep
the Hard Stop button within reach.*
