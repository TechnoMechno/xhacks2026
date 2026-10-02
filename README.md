<p align="center">
  <img src="docs/images/title.jpg" alt="Angry Girlfriend title card" width="600">
</p>

<p align="center">
  <b>A top-down pixel-art narrative game where you talk your way out of trouble — with an LLM on the other side.</b><br>
  Built in Godot 4 for <b>xHacks 2026</b>.
</p>

---

## The premise

It's 2 AM. You just walked through the door. Your phone shows **100 missed calls**.

Penny is waiting for you — and she is *not* happy.

There's no dialogue tree and no multiple-choice answers. You type (or speak) whatever you want, Penny answers in her own words with a voice of her own, and her mood shifts based on how sincere you actually sound. Get her mood up to **80** and she forgives you. Let it hit **0** and it's over.

<p align="center">
  <img src="docs/images/apartment.jpg" alt="Apartment concept art" width="700"><br>
  <sub>The apartment — concept art for the playable room</sub>
</p>

## Features

- **Free-form conversation** — type anything, or hold the mic button and talk (speech-to-text).
- **LLM-voiced NPC** — Penny's replies are generated live and read aloud with text-to-speech.
- **Sincerity-based mood scoring** — a second model judges each thing you say (genuine, neutral, excuse/lie, or antagonistic) and updates a 0–100 relationship score. Consecutive genuine messages compound; repeated hostility compounds the other way.
- **Personality that tracks the score** — Penny's system prompt changes as her mood changes, from "reality-TV villain" fury to reluctant, teasing forgiveness.
- **Reactive portraits and heart meter** — seven hand-picked expressions cross-fade as her mood changes, and the heart bar animates to the new score.
- **Cinematic intro and endings** — a click-through intro cutscene, plus win and lose video endings.

### Penny's moods

| Furious | Angry | Crying | Sad | Neutral | Soft Smile | Happy |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/images/portrait_furious.jpg" width="100"> | <img src="docs/images/portrait_angry.jpg" width="100"> | <img src="docs/images/portrait_crying.jpg" width="100"> | <img src="docs/images/portrait_sad.jpg" width="100"> | <img src="docs/images/portrait_neutral.jpg" width="100"> | <img src="docs/images/portrait_soft_smile.jpg" width="100"> | <img src="docs/images/portrait_happy.jpg" width="100"> |

### Endings

Click a thumbnail to watch the cutscene.

| Win — she forgives you | Lose — you're sleeping outside |
|:---:|:---:|
| [<img src="docs/images/win_poster.jpg" width="380" alt="Win cutscene">](videos/win.MP4) | [<img src="docs/images/lose_poster.jpg" width="380" alt="Lose cutscene">](videos/lose.mp4) |

## How it works

```
 Player types / speaks
        │
        ▼
 DialogueUI ──► Girlfriend (NPC brain)
                   │  1. pick system prompt for current mood tier
                   │  2. silently inject world state (mood description, actions taken)
                   │  3. Player2AINPC.chat(text) ───────────► Player2 LLM ──┐
                   │                                                        │ reply
                   │  4. hold reply, send PLAYER'S message to ◄─────────────┘
                   │     MoodAnalyzer ─────────────► OpenAI Chat Completions
                   │                                   returns JSON:
                   │                                   {mood, score, interaction_type, streaks}
                   ▼
              GameState.set_mood(score) ──► mood_changed signal
                   │                          ├─► MoodBar animates
                   │                          └─► portrait cross-fades
                   │
                   ├─► reply released to DialogueUI + spoken via TTS
                   │
                   └─► score ≥ 80 → game_won → win cutscene
                       score ≤ 0  → game_lost → lose cutscene
```

**Game flow:** `Menu → Intro cutscene → Apartment (gameplay) → Win / Lose cutscene → Menu`

### Key pieces

| Component | File | What it does |
|---|---|---|
| **GameState** (autoload) | [`autoload/game_state.gd`](autoload/game_state.gd) | Single source of truth for mood (0–100), action flags and game phase. Broadcasts `mood_changed`, `game_won`, `game_lost`. |
| **Girlfriend brain** | [`Scenes/npc/girlfriend.gd`](Scenes/npc/girlfriend.gd) | Orchestrates each turn: mood-tier prompts, world-state injection, the Player2 chat call, and syncing the reply with the mood update. |
| **Mood analyzer** | [`systems/mood_analyzer.gd`](systems/mood_analyzer.gd) | Async `HTTPRequest` to OpenAI with a scoring rubric prompt; parses the JSON result. Fails gracefully (the reply is still shown). |
| **LLM tools** | [`Scenes/npc/girlfriend_tools.gd`](Scenes/npc/girlfriend_tools.gd) | Functions exposed to the LLM via tool calling (e.g. `get_world_status`). |
| **Dialogue UI** | [`Scenes/ui/dialogue_ui.gd`](Scenes/ui/dialogue_ui.gd) | Chat box, send/mic buttons, speech-to-text, mood portraits. |
| **Mood bar** | [`Scenes/ui/mood_bar.gd`](Scenes/ui/mood_bar.gd) | Heart meter that tweens to the new score on every `mood_changed`. |
| **Player** | [`Scenes/player/player.gd`](Scenes/player/player.gd) | 8-way movement, directional animation, proximity-based interaction via `Area2D`. |
| **Main scene** | [`Scenes/main/main.gd`](Scenes/main/main.gd) | Wires signals together, loops music, triggers endings. |
| **Cutscenes** | [`Scenes/intro_cutscene.gd`](Scenes/intro_cutscene.gd), [`Scenes/ui/win_cutscene.gd`](Scenes/ui/win_cutscene.gd), [`Scenes/ui/lose_cutscene.gd`](Scenes/ui/lose_cutscene.gd) | AnimationPlayer-driven intro; `VideoStreamPlayer` endings (skippable). |
| **Player2 plugin** | [`addons/player2/`](addons/player2/) | Third-party SDK providing LLM chat, TTS and STT. |

Also in the repo: a keyword-based [`IntentClassifier`](systems/intent_classifier.gd) and a pluggable [`AIProvider`](systems/ai_provider.gd) interface (Player2 + offline mock), from the original deterministic design, plus a console test harness in [`Scenes/testing/`](Scenes/testing/).

## Getting started

### Requirements

- [Godot 4.6](https://godotengine.org/download)
- A [Player2](https://player2.game) account (powers Penny's dialogue, voice and speech-to-text — you'll be prompted to sign in on first run)
- An [OpenAI API key](https://platform.openai.com/api-keys) (powers mood scoring)

### Setup

1. Clone the repo:
   ```bash
   git clone https://github.com/TechnoMechno/xhacks2026.git
   ```
2. Provide your OpenAI key — either copy the example env file into the project root:
   ```bash
   cp .env.example .env   # then edit OPENAI_API_KEY
   ```
   or export it before launching Godot:
   ```bash
   export OPENAI_API_KEY="sk-..."
   ```
   `.env` is git-ignored — never commit your key.
3. Open `project.godot` in Godot 4.6 and press **F5**.

Without an OpenAI key the game still runs and Penny still talks — her mood just won't change.

### Controls

| Action | Input |
|---|---|
| Move | Arrow keys / WASD |
| Talk to Penny | Walk up to her, press **Enter** or **Space** |
| Send a message | Type and press **Enter**, or click send |
| Voice input | Hold the mic button |
| Close dialogue | **Esc** |
| Skip cutscene | **Space** or left click |

## Known limitations

This was built in a weekend, so some edges are rough:

- Each message is dispatched twice (once directly from `dialogue_ui.gd`, once via `main.gd`'s `message_sent` handler), causing a duplicate LLM call per turn.
- The mood-tier prompt lookup only matches tiers 0, 10 and 20, so most mood levels fall back to the same prompt.
- The OpenAI key is read on the client — fine for local play, but a shipped build should route scoring through a small proxy server.
- The sink, broom and food-delivery interactables are scripted but not yet placed in the apartment scene.

## Team

Built at xHacks 2026 by **An B. Luu**, **Caiden**, **matthew8573**, and **Kimchhorn Sambath**.

## Credits

- LLM dialogue, TTS and STT: [Player2 AI NPC plugin for Godot](https://github.com/elefant-ai/player2-ai-npc-godot)
- Mood scoring: OpenAI Chat Completions API
- Interior tiles: *Pixel Lands Interiors* (see `Assets/Pixel Lands Interiors/INFO.txt`)
- Expression icons in the plugin template: SVG Repo (see `addons/player2/templates/chat/expressions/CREDITS.txt`)
