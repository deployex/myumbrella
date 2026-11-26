# Myumbrella

> Elixir umbrella applications can be smoothly hot-upgraded with [DeployEx][dye].

## Running Locally

To start your Phoenix server:

  * Run `mix setup` to install and setup dependencies
  * Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

## Genreating a hot-upgrade release

1. Build the initial release (e.g., `0.1.0`):
```bash
# Release the version 0.1.0
MIX_ENV=prod mix assets.deploy
MIX_ENV=prod mix release
```

2. Update the version (e.g., from `0.1.0` to `0.1.1`) in `version.txt`
3. Build the new release with forced compilation:
```bash
MIX_ENV=prod mix assets.deploy
MIX_ENV=prod mix compile --force
MIX_ENV=prod mix release
```

## Static Assets and Hot Upgrades

`assets.deploy` runs `phx.digest`, and `cache_static_manifest` is set in `config/prod.exs`, as [deployex's hot-upgrades guide](https://github.com/deployex/deployex/blob/main/guides/docs/hot-upgrades/README.md#phoenix-applications) recommends.
`app_web/lib/app_web/application.ex` already calls `AppWebWeb.Endpoint.config_change/2` from `config_change/3`, which reloads the manifest on every hot upgrade, so a page opened before the upgrade keeps the digested files it loaded while a page rendered after it links to the new ones.
Every release of this app must set `"hot_upgrade_config_change": true` in its `current.json` for that reload to happen.
`Plug.Static`'s `gzip` option is `true` in `app_web_web/endpoint.ex` to serve the pre-gzipped copies `phx.digest` produces.
Build both the version you are upgrading from and the one you are upgrading to in the same `_build` directory without cleaning `priv/static` between them, so the release ships both sets of digested files.

## Continuous Integration

Every pull request is checked by [relup-guard-elixir][rge], which builds the release at the PR's base and head commits and runs a real relup install between them.
This catches hot-upgrade regressions before they merge.

## Observer Web Notes

If using Observer Web, install it in only one app (recommended: the LiveView web app).

[dye]: https://github.com/deployex/deployex
[rge]: https://github.com/deployex/relup-guard-elixir

