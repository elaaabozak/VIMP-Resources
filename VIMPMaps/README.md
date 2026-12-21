# VIMPMaps

The server's own map, drawn in the middle of VIMP's pause menu (**SESSION** tab; **M** opens the pause menu
on it). There is no separate full-screen map any more. It shows every player (and their name once zoomed in),
your position and the server's icons from `Config.Blips`. It replaces the game's pause map, whose icons cannot be
hidden online (`Config.DisableGamePauseMenu = true` keeps the game's one closed). The pause menu itself is part
of VIMP; this resource gives it the server's icons; the map itself is the engine's.

In the map: **drag with the mouse** to move it, the **mouse wheel** or **+ / -** zoom, **Home** goes back to you,
**Esc** resumes the game. The buttons at its top left (zoom in, zoom out, you) can be clicked. The map always
fills its frame: it cannot be zoomed out or moved past the edges of the world (no black around it).
`Config.StartZoom` (3) is the zoom when it opens, `Config.MaxZoom` (16) the closest.

**The map is the engine's own.** VI-Engine carries the full map (`Content\App\maps\tiles`): nothing of it is in this
resource, nothing is downloaded. A server turns it off with `engine_map = off` in `server.cfg` (then this resource draws nothing: no
map, no minimap, and the game's own pause menu and map stay as the server's `game_map` rule says). A map sent by another
resource of the server is not used any more.

`Config.Calibration` in `config.lua` tells where the game's positions fall on the picture. The values given
fit a 1240 x 1640 picture of the whole of Leonida (north up, 12.0 game units per pixel). For another picture,
find two places on it and in the game (`/pos`) and work out `OriginX`, `OriginY` and `UnitsPerPixel`:

    px = OriginX + x / UnitsPerPixel
    py = OriginY - y / UnitsPerPixel

## Icons

Small pictures for the map: put `.png` files (transparent background, about 64 x 64) in the `icons` folder and
name them in `Config.Icons` (`spawn = 'icons/spawn.png'`). The point is the picture's bottom centre (a pin's tip).
`Config.Maps.SpawnIcon` shows VIMPFreeroam’s points with one; an icon line of `Config.Blips` can use one with
`mapIcon = 'name'`. Without an icon, a small mark is drawn instead. `icons/spawn.png` (a pink pin) comes with this resource.
