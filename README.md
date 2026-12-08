# TvMenu — Monkey Tag
> Roblox mod menu for **Monkey Tag** (Gorilla Tag-inspired VR game)
> Made by **Tvmanlol**

---

## Features

| Tab | Feature | What it does |
|---|---|---|
| Movement | **Speed Hack** | Multiplies your walk speed (1x–20x slider) |
| Movement | **Fly** | Full 6-DOF fly — WASD + Space/Ctrl to move |
| Movement | **Noclip** | Walk through all walls and parts |
| Movement | **Infinite Jump** | Jump as many times as you want mid-air |
| Combat | **Auto Tag** | Teleports you to the nearest player on a timer |
| Combat | **Auto Tag Delay** | Controls how fast auto-tag fires (0.1s–3s) |
| Combat | **Anti-Tag** | Flings you away when another player touches you |
| Combat | **Long Arms** | Stretches your arm parts way out (10–100 studs) |
| Visuals | **ESP** | Red name labels + box highlights + distance on all players |
| Misc | **Teleport to Spawn** | Teleports you to the spawn location |
| Misc | **Reset Character** | Resets your character |
| Misc | **Rejoin Server** | Rejoins the current game |

---

## Requirements

- A working **Roblox executor** that supports `loadstring` and `HttpGet`
- Tested executors: **Synapse X**, **KRNL**, **Solara**, **Wave**, **Fluxus**
- Must have **HTTP requests enabled** in your executor settings

---

## How to Execute

### Step 1 — Open Monkey Tag
Launch Roblox and join **Monkey Tag**:
```
https://www.roblox.com/share?code=f7b858e9ddec354ca01a1275504f1b5f&type=ExperienceDetails
```

### Step 2 — Open your executor
Attach your executor to Roblox **after** the game has fully loaded.

> Most executors have an **Inject** or **Attach** button — click it and wait for it to say "Injected" or similar.

### Step 3 — Paste and execute the script

**Option A — Loadstring (easiest, always up to date):**
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Tvmanlol/TvMenu-Monkey-Tag/main/TvMenu.lua"))()
```
Paste this single line into your executor's script box and hit **Execute**.

**Option B — Paste the full script:**
1. Open `TvMenu.lua` from this repo
2. Copy the entire file
3. Paste into your executor
4. Hit **Execute**

### Step 4 — Use the menu
- The **TvMenu** window will appear on screen
- Click the tabs (**Movement / Combat / Visuals / Misc**) to find features
- Toggle features on/off with the switches
- Adjust sliders for speed, arm reach, auto-tag delay, etc.

---

## Feature Notes

### Fly Controls
| Key | Action |
|---|---|
| W / A / S / D | Move forward/left/back/right |
| Space | Fly up |
| Left Ctrl | Fly down |

### Long Arms
- Stretches the arm mesh parts of your character
- Works best on R15 characters
- If arms look weird after toggling off, reset your character (Misc tab)

### Anti-Tag
- When another player physically touches your character, you get teleported away
- Useful for escaping the tagger

### Auto Tag
- Teleports you directly to the nearest player every X seconds
- Adjust the delay slider — lower = more aggressive

### ESP
- Shows a red name label + selection box around every player
- Label updates with distance in studs in real time

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Menu doesn't appear | Make sure you're injected and HTTP requests are on in executor settings |
| Fly doesn't work | Try toggling off then back on after respawning |
| Long Arms look broken | Reset character from Misc tab |
| Auto Tag not working | Make sure other players are in the server |
| Script errors on execute | Make sure your executor supports `loadstring` and `game:HttpGet` |

---

## Disclaimer
This script is for **educational and personal use** only. Use in public servers may result in a Roblox ban. Use at your own risk.
