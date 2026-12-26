---
name: godot-platforms
description: "Master blueprints for 2D/3D cross-platform deployment and platform adaptations in Godot 4.8+: Console (Nintendo Switch, PS, Xbox), Desktop (Windows, macOS per-arch/universal, Linux, Steam), Mobile (Android automated SDK setup, iOS touch controls, native TextEdit/CodeEdit touch, safe areas), Web (HTML5/Wasm), and VR/XR (OpenXR, Meta Quest, Horizon OS, Pico OS, 90+ FPS, comfort locomotion). Includes desktop-to-mobile UI scaling, mobile-to-desktop adaptation, and single-to-multiplayer netcode migration patterns."
---

# Godot Cross-Platform & Adaptation Master Blueprints

Comprehensive architectural patterns and production-ready guides for 2D and 3D target platforms and architecture conversions in Godot 4.8+.

## 📱 Platforms, Consoles & XR

Detailed guides with platform-specific certification (TRCs/TCRs), safe areas, OpenXR comfort, and input mappings:

| Target Platform | Focus & Capabilities | Guide Path |
| :--- | :--- | :--- |
| **Console** | Switch, PlayStation, Xbox certification compliance, controller-first UI | [guide.md](references/platforms/console/guide.md) |
| **Desktop** | Windows/macOS/Linux, window management, keybinding config, Steamworks | [guide.md](references/platforms/desktop/guide.md) |
| **Mobile** | Virtual joysticks, touch gestures, screen safe-areas, battery optimization | [guide.md](references/platforms/mobile/guide.md) |
| **Web (HTML5)** | WebGL 2.0 / Compatibility mode, JavaScriptBridge, localStorage, loading UI | [guide.md](references/platforms/web/guide.md) |
| **VR / XR (OpenXR)** | Meta Quest, PCVR, OpenXR Action Map, snap turn/teleport comfort, 90+ FPS, passthrough | [guide.md](references/platforms/vr/guide.md) |

## 🔄 Conversions & Architecture Adaptations

| Migration Pattern | Technical Focus | Guide Path |
| :--- | :--- | :--- |
| **Desktop to Mobile** | Virtual joystick injection, gesture detection, touch UI redesign | [guide.md](references/platforms/adapt-desktop-to-mobile/guide.md) |
| **Mobile to Desktop** | Mouse/keyboard mappings, dynamic resolution, expanded menus | [guide.md](references/platforms/adapt-mobile-to-desktop/guide.md) |
| **Single to Multiplayer** | Authority validation, ENetMultiplayerPeer, 2D/3D state replication | [guide.md](references/platforms/adapt-single-to-multiplayer/guide.md) |
| **2D to 3D** | Node/layer conversion, SpringArm3D, metric scale, 2.5D nav bridge | [godot-adapt-2d-to-3d](../godot-adapt-2d-to-3d/SKILL.md) |
| **3D to 2D** | Dimension reduction, fake-depth 2.5D, isometric math, model-to-sprite bake | [godot-adapt-3d-to-2d](../godot-adapt-3d-to-2d/SKILL.md) |
