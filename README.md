# VIMP Resources

Copy the six VIMP folders into the resources directory next to Launch Server.exe.
Add these lines to server.cfg and restart your server.

```cfg
ensure VIMPServer
ensure VIMPChat
ensure VIMPFreeroam
ensure VIMPHealth
ensure VIMPMaps
ensure VIMPGuard
```

| Resource | Modules |
| --- | --- |
| VIMPServer | Server settings, welcome messages and commands |
| VIMPChat | Chat and command suggestions |
| VIMPFreeroam | Spawn, Freeroam, Vehicle |
| VIMPHealth | Health, Weapons |
| VIMPMaps | Blips, Maps, Icon |
| VIMPGuard | Server moderation |

Each grouped resource has a config.lua. In the relevant section, set Config.Enabled to false to turn off that module. For example, switch off Icon under VIMPMaps to hide the logo while keeping map blips. Restart the resource after editing.

Keep your local map in VIMPMaps/tiles or VIMPMaps/map.jpg. The server logo is VIMPMaps/logo.png.
Back up custom settings and transfer them into the corresponding sections before replacing the old ensure list. Keep the existing Lua event names, including VIMPSpawn and VIMPBlips.

The native client runtime is under development. Starting the resources on the server does not yet enable all in-game features.
