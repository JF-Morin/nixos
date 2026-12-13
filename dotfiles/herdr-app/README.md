# Herdr setup

What Herdr (`~/.config/herdr-app`) is set up with on this machine. Installed by
`homeManager/modules/apps/herdr-app.nix`, in three ways:

| Here | In Herdr | How |
|---|---|---|
| `themes/*.json` | `themes/` | Linked to this folder: edit here, Herdr follows at once |
| *(none: fetched from GitHub)* | `mods/` | Herdr Power Tools at a pinned commit, copied on every rebuild |
| `settings.json`, `keys.json`, `layouts/my-layout.json` | same names | Copied only when missing (a new machine): Herdr changes these itself |

After changing settings, keys or the layout in Herdr, copy them back here and
commit:

```sh
herdr-config-save
```

Add a mod: add it to `powertoolsMods` in `herdr-app.nix`. Update the mods: change
`rev` and `hash` of `powertools` there.
