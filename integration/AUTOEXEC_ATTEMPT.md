# Auto-execute attempt

The workflow copies the same payload into these candidate locations inside the
rebuilt APK:

- `assets/autoexec/TvMenu.lua`
- `assets/AutoExec/TvMenu.lua`
- `assets/AutoExecute/TvMenu.lua`
- `assets/autorun/TvMenu.lua`
- `assets/scripts/autoexec/TvMenu.lua`
- `assets/TvMenu/TvMenu.lua`

These are compatibility guesses, not documented paths for this client. The APK
build log reports each path. Automatic execution occurs only if the client has
an existing loader that scans one of them.
