---
name: godot-genres
description: "Comprehensive 2D & 3D blueprints, architecture, and mechanics for 27 Godot game genres: Action RPG, Battle Royale, Card Game/Deckbuilder, Educational, Fighting, Horror, Idle Clicker, Metroidvania, MOBA, Open World, Party, Platformer, Puzzle, Racing, Rhythm, Roguelike, Romance, RTS, Sandbox, Shooter (TPS/2D), Shooter FPS (3D), Simulation, Sports, Stealth, Survival, Tower Defense, and Visual Novel. Use whenever building genre-specific game loops, controller feel, combat logic, or specialized subsystem architectures in Godot 4.8+."
---

# Godot 2D & 3D Game Genre Master Blueprints

Comprehensive architectural blueprints and production-ready 2D and 3D implementations for 27 distinct game genres in Godot 4.8+.

## 🎮 Available Genre Blueprints (27 Genres)

Every genre below includes expert 2D/3D patterns, anti-pattern rules (NEVER lists), and production GDScript implementations located in its reference directory:

| Genre | Key Focus & Mechanics | Guide Path |
| :--- | :--- | :--- |
| **Action RPG** | Stat resources, combat event bus, leveling curves, Area2D/3D hitboxes | [guide.md](references/genres/action-rpg/guide.md) |
| **Battle Royale** | Shrinking zone, authoritative looting, tick optimization, headless servers | [guide.md](references/genres/battle-royale/guide.md) |
| **Card Game** | Card data resources, deck shuffle bags, hand management, tweening | [guide.md](references/genres/card-game/guide.md) |
| **Educational** | Adaptive difficulty, spaced repetition, student progress, TTS | [guide.md](references/genres/educational/guide.md) |
| **Fighting** | Input buffering (5-10 frames), hit-stop, rollback serialization, frame data | [guide.md](references/genres/fighting/guide.md) |
| **Horror** | Lighting/volumetric fog tension, light flicker, stalking AI, sanity FX | [guide.md](references/genres/horror/guide.md) |
| **Idle Clicker** | BigNumber math, offline progression, automated generation, milestone unlocks | [guide.md](references/genres/idle-clicker/guide.md) |
| **Metroidvania** | Ability gating, room transitions, TileMapLayer map revelation, backtracking | [guide.md](references/genres/metroidvania/guide.md) |
| **MOBA** | Minion waves, tower aggro priority, click-to-move navigation, authoritative damage | [guide.md](references/genres/moba/guide.md) |
| **Open World** | Chunk streaming, floating origin, HLOD visibility ranges, persistent world state | [guide.md](references/genres/open-world/guide.md) |
| **Party** | Minigame resource cycle, 4-player local input, asymmetric scoring, split-screen | [guide.md](references/genres/party/guide.md) |
| **Platformer** | Coyote time, jump buffering, variable height, squash & stretch, game feel | [guide.md](references/genres/platformer/guide.md) |
| **Puzzle** | Undo systems (Command pattern), grid logic, non-verbal tutorial cues | [guide.md](references/genres/puzzle/guide.md) |
| **Racing** | VehicleBody3D / 2D vehicle physics, drift grip, checkpoints, rubber-banding AI | [guide.md](references/genres/racing/guide.md) |
| **Rhythm** | Audio sync (AudioServer mix timing), note highway, judgment scoring windows | [guide.md](references/genres/rhythm/guide.md) |
| **Roguelike** | Procedural dungeon generation, seeded RNG, meta-progression, relic systems | [guide.md](references/genres/roguelike/guide.md) |
| **Romance** | Affection systems, multi-stat relationships, dated events, route branching | [guide.md](references/genres/romance/guide.md) |
| **RTS** | 2D/3D marquee & raycast selection, flowfield/RVO pathfinding, fog of war, economy | [guide.md](references/genres/rts/guide.md) |
| **Sandbox** | Cellular automata / voxels, chunk management, block placement, physics | [guide.md](references/genres/sandbox/guide.md) |
| **Shooter (TPS / 2D)** | Twin-stick / TPS SpringArm3D aim, cover rays, recoil, hitscan/projectiles | [guide.md](references/genres/shooter/guide.md) |
| **Shooter FPS (3D)** | Raw mouse look, air control, viewmodel bob/sway, 3D hitscan, procedural recoil | [guide.md](references/genres/shooter-fps/guide.md) |
| **Simulation** | Economy graphs, customer demand, facility management, simulation ticks | [guide.md](references/genres/simulation/guide.md) |
| **Sports** | 2D/3D ball physics, Magnus spin/curve, formation AI, pass prediction, umpire logic | [guide.md](references/genres/sports/guide.md) |
| **Stealth** | 2D/3D vision cones, sound propagation, alert states, light detection | [guide.md](references/genres/stealth/guide.md) |
| **Survival** | Status depletion (hunger/thirst), modular inventory, crafting, base building | [guide.md](references/genres/survival/guide.md) |
| **Tower Defense** | Wave spawning, 2D/3D targeting & homing projectiles, path grid validation | [guide.md](references/genres/tower-defense/guide.md) |
| **Visual Novel** | Branching dialogue graphs, rollback mechanics, typewriter effects, UI themes | [guide.md](references/genres/visual-novel/guide.md) |

## 📖 How to Load a Genre

When designing or implementing a 2D or 3D game in a specific genre, read the respective genre's `guide.md` directly in its reference folder:
`references/genres/<genre_name>/guide.md`
