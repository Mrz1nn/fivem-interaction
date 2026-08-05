<div align="center">

# FiveM Interaction Kit

Configurable map interaction points for FiveM: blips, 3D markers, optional NPCs, and a lightweight NUI panel.

![FiveM Interaction Kit preview](./web/preview.svg)

</div>

## Overview

FiveM Interaction Kit is a standalone FiveM resource that turns a list of coordinates in `config.lua` into fully working map interaction points. Each point can show a blip, draw a 3D marker, spawn an optional NPC, display an in-range prompt, and open a small NUI panel when the player presses the configured key. It is built as a clean, well-commented starting point for map-based interactions, not a full gameplay system.

## Highlights

- Multiple interaction points, each configured independently in `config.lua`, with no code changes required to add or edit one.
- Optional blip, marker, and NPC per point, mixed and matched freely. Invincible NPCs are locked from ragdolling, fleeing, or dying so they stay put.
- Per-point interaction radius, key bind, and prompt message, with a floating 3D text label shown while the player is in range.
- Key binds are registered through `RegisterKeyMapping`, so every interaction key is rebindable from the in-game keybind settings, with no hardcoded control IDs.
- A small NUI panel opens on key press showing the point's name, description, and a confirm action, and always returns input focus to the game on close.
- Confirming an interaction round-trips to the server with a basic distance and payload check before triggering a native player notification.
- A two-tier update loop keeps per-frame cost tied to nearby points only, so performance stays flat even with many points configured.

## Tech Stack

- Lua 5.4, targeting the `cerulean` FXServer runtime.
- Standard FiveM client and server natives (`AddBlipForCoord`, `DrawMarker`, `CreatePed`, `RegisterKeyMapping`, `RegisterNUICallback`, `TriggerServerEvent` / `TriggerClientEvent`).
- HTML, CSS, and vanilla JavaScript for the NUI panel (`web/index.html`, `web/style.css`, `web/script.js`).

## Installation

1. Copy the `fivem-interaction-kit` folder into your server's `resources` directory.
2. Add the following line to your `server.cfg`:
   ```
   ensure fivem-interaction-kit
   ```
3. Restart the resource (or the server) and start the game.

No framework or additional dependency is required. This resource does not check for, require, or hook into ESX, QBCore, vRP, or any other framework.

## Configuration

All configuration lives in `config.lua`. Each entry in `Config.Points` supports:

| Field | Type | Description |
|---|---|---|
| `name` | string | Point name, shown in the NUI panel. |
| `description` | string | Point description, shown in the NUI panel. |
| `icon` | string | One of `wrench`, `info`, `board`, `star` (built into the NUI). |
| `coords` | vector3 | World coordinates of the point. |
| `radius` | number | Interaction range, in game units. |
| `key` | string | FiveM key name used to interact (for example `E`, `F`, `G`). |
| `message` | string | Prompt text shown above the point while in range. |
| `blip` | table or nil | Optional. `sprite`, `color`, `scale`, `label`. |
| `marker` | table or nil | Optional. `type`, `color = {r,g,b,a}`, `scale = {x,y,z}`. |
| `ped` | table or nil | Optional. `model`, `heading`, `scenario`, `invincible`, `freeze`, `blockEvents`. |

Two global settings are also available: `Config.Debug` (boolean) enables extra console logging for development, and `Config.CullDistance` controls how far away a point has to be before the client stops polling it every frame.

Three example points ship out of the box: a full point with a blip, marker, and NPC; a blip-and-marker-only point; and a point using a different interaction key. Use the `/interactionkit_status` command in-game to list every configured point and your current distance to each one while tuning `coords` and `radius`.

## Project Structure

```
fivem-interaction-kit/
  fxmanifest.lua      Resource manifest
  config.lua           Interaction points and global settings
  client/main.lua      Blips, markers, peds, prompts, key binds, NUI open/close
  server/main.lua      Validates confirmed interactions, sends the notification
  web/                 NUI markup, styling, and behavior
```

## License

Released under the [MIT License](./LICENSE).

---

<div align="center">

Built as a public portfolio project.

</div>
