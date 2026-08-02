# FiveM Interaction Kit

![FiveM Interaction Kit preview](./web/preview.svg)

A standalone FiveM resource that adds configurable map interaction points: blips, 3D markers, optional NPCs, an in-range prompt, and a small NUI panel that opens on key press. Built as a clean, well-commented starting point for map-based interactions, not as a full gameplay system.

## Features

- Multiple interaction points, each configured independently in `config.lua`.
- Optional blip, optional 3D marker, and optional NPC per point, mix and match freely. Invincible NPCs are also locked from ragdolling, fleeing, or dying, so they stay put and behave predictably.
- Per-point interaction radius, key bind, and prompt message.
- In-range prompt: a floating 3D text label shown above the point while the player is close enough to interact.
- Key binds are registered through `RegisterKeyMapping`, so every interaction key is rebindable from the in-game keybind settings under "FiveM Interaction Kit", no hardcoded control IDs.
- A small, modern NUI panel opens on key press, showing the point's name, description, and two demo actions: "Confirm interaction" and "Close".
- The panel closes on the Close button, the X button, or the Escape key, and always returns input focus to the game.
- Confirming an interaction shows a brief inline "Confirmed" state on the button, round-trips to the server (with a basic distance and payload check), and triggers a native, framework-free notification back to the player.
- Only one panel can be open at a time: pressing another interaction key while a panel is open is ignored until it closes.
- A test command (`/interactionkit_status`) prints every configured point and the player's current distance to it, useful for placing coordinates.
- No spammy logging: everything extra is gated behind `Config.Debug`.

## Requirements

- A working FXServer build (any recent version).
- No other resource, framework, or dependency.

## Installation

1. Copy the `fivem-interaction-kit` folder into your server's `resources` directory.
2. Add the following line to your `server.cfg`:
   ```
   ensure fivem-interaction-kit
   ```
3. Restart the resource (or the server) and start the game.

## Quick configuration guide

1. Open `config.lua`.
2. Duplicate one of the entries inside `Config.Points`.
3. Set `coords` to the target location, and pick a `name`, `description`, `icon`, `radius`, and `key`.
4. Set `blip`, `marker`, and `ped` to `nil` for any of the three you do not want at that point; leave them as tables to enable them.
5. Save, restart the resource, and use `/interactionkit_status` in-game to confirm the new point's distance and settings.

See the full field reference in [Configuration](#configuration) below.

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

`Config.Debug` (boolean) enables extra console logging for development. `Config.CullDistance` controls how far away a point has to be before the client stops polling it every frame; the resource only checks the full point list a few times per second, and only watches nearby points closely, so performance stays flat even with many points configured.

Three example points are included out of the box, demonstrating a full point (blip + marker + NPC), a blip-and-marker-only point, and a point using a different interaction key.

## File structure

```
fivem-interaction-kit/
  fxmanifest.lua      Resource manifest
  config.lua           All interaction points and global settings
  client/
    main.lua           Blips, markers, peds, prompts, key binds, NUI open/close
  server/
    main.lua            Validates confirmed interactions, sends the notification
  web/
    index.html          NUI markup
    style.css            NUI styling (dark, minimal, one accent color)
    script.js            NUI behavior and Lua <-> NUI messaging
    preview.svg          Repository cover image
```

## Testing

- Run `/interactionkit_status` in the client console (F8) to list every configured point and your distance to each one, useful for tuning `coords` and `radius` without guessing.
- Walk into any point's radius: a floating prompt appears, and the marker (if enabled) becomes visible.
- Press the configured key to open the NUI panel.
- Click "Confirm interaction" to see the inline confirmed state, trigger the server round trip, and see the native notification.
- Click "Close", the X button, or press Escape to close the panel; the game regains input focus immediately.
- Set `Config.Debug = true` to see open/close and confirmation events logged to the console while testing.

## Compatibility

This resource is fully standalone. It does not require, check for, or hook into ESX, QBCore, vRP, vRPex, or any other framework. It only uses default FiveM natives and runs on a bare FXServer instance with no extra dependencies.

## Demo version limitations

This is a demonstration kit, not a full interaction framework. It intentionally does not include:

- Persistence: nothing is saved to a database; every interaction is a one-off native notification.
- Permissions or ACE checks: any player who can reach a point can interact with it.
- Inventory, economy, or job systems of any kind.
- Multi-step or branching interactions: the NUI panel only demonstrates a single confirm action.

These are deliberately left out so the kit stays small, readable, and easy to build on top of.

## License

Released under the [MIT License](./LICENSE).
