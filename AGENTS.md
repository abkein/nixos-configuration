# Repository guide

The flake defines three `x86_64-linux` NixOS hosts with integrated Home Manager for `kein` (UID 1000).

- `jeta` is the current Redmi Book laptop. Start in `hosts/jeta/home-modules/` for Hyprland, desktop apps and VS Code.
  See `system-modules/wayland/` for session integration and Stylix, and `home-manager.nix` for MinerU user settings.
- `topc` is the local mini-PC and home server. See `hosts/topc/system-modules/mineru.nix` for MinerU service settings
  and `hosts/topc/hardware-modules/` for the Zenpower and IT87 drivers.
- `yun` is the remote proxy/VPN VPS. Its Xray entry point is `hosts/yun/system-modules/xray.nix`.
  On `jeta` and `topc`, start in the host's `system-modules/xray/` directory instead.

## Where to make changes

Use `rg --files` for the current inventory. Follow active imports from `flake.nix` before editing a module.

| Path | Responsibility |
| ---- | -------------- |
| `flake.nix` | Inputs, host construction, module arguments, overlays, exported packages, development shells and formatter. |
| `hosts/<host>/configuration.nix` | NixOS imports and settings loaded through the host's `default.nix`. |
| `hosts/<host>/home-manager.nix` | Host's Home Manager imports and general user configuration. |
| `hosts/<host>/system-modules/` | Host-specific services and settings listed in `default.nix`. |
| `hosts/jeta/home-modules/` | Laptop applications and settings. Only `jeta` imports a host-specific Home Manager module directory. |
| `hosts/<host>/hardware-configuration.nix` | Imports `hardware-modules/` for facter data and host-specific drivers or workarounds. |
| `universal/{system-modules,home-modules}/` | Shared modules selected explicitly by each host. |
| `devices/` | Shared hardware definitions. Both `jeta` and `topc` import `disk-samsung-9100-pro.nix` for the encrypted `/mnt/sms` mount. |
| `options/{nixos,home-manager}/` | Reusable option/module implementations, including `better-code` and Zotero. Host configuration selects and configures them. |
| `mylib/` | Custom Nix helpers. `default.nix` discovers sibling `.nix` files and assembles the library. |
| `pkgs/overlay.nix` | Local package overrides and additions, applied to all three hosts and the flake's package set. |
| `pkgs/` | Package expressions and patches. Check overlay wiring before assuming an expression is used. |
| `shells/` | Named shells in `default.nix`, shared constructors in `shell-collection.nix` and helpers in `shell-tools.nix`. |
| `treefmt.nix`, `.editorconfig`, `.rumdl.toml` | Formatting, diagnostics and Markdown rules. |
| `hosts/<host>/secrets/`, `devices/secrets/` | Agenix rules and encrypted `.age` files for each host or shared device. |
| `registry.nix`, `secrets/` | User and host public key inventory and standalone public key files. |
| `.gitattributes`, `git-agecrypt.toml` | Git encryption filters and configuration. |

## Module and package conventions

- Put host-specific changes under that host. Use `universal/` for intentionally shared configuration and `options/` for
  reusable module behavior.
- New host modules generally need an explicit import in the relevant `default.nix` or host entry point. Check the
  complete import chain, including commented-out imports.
- All three hosts pass `cfg` (host and user metadata), `ipkgs` (input packages) and `mylib` through NixOS `specialArgs`
  and Home Manager `extraSpecialArgs`. Check the host block in `flake.nix` for external modules and overlays.
- All three import Disko and agenix. The host disk layouts live in `system-modules/disko.nix`. Only `jeta` and `topc`
  import Lanzaboote, set `nixpkgs.config.rocmSupport` and include the MinerU Home Manager module. Only `topc` imports
  the MinerU NixOS module. The NUR and nix4vscode overlays are specific to `jeta`.
- Home Manager is integrated into NixOS with `useGlobalPkgs = true` and `useUserPackages = true`. Its changes are
  included in the host's system build.
- For a local package, check `pkgs/overlay.nix` and add it to the per-system `packages` in `flake.nix` if it needs
  a direct `.#<package>` build. The flake also merges `_ipkgs system` into `packages`, including MinerU packages.
  Development shells use their own overlay arguments.
- Follow surrounding Nix style and `.editorconfig` (two-space indentation for Nix). Keep unrelated formatting changes
  out of the patch.

## Dependencies and local sources

- Local upstream clones are available at `/home/kein/repos/nixpkgs` and `/home/kein/repos/home-manager`. Use them to
  inspect implementations and options, but compare their revisions with the pins in `flake.lock`.

- For new inputs in this flake, make their nixpkgs input follow this flake's `nixpkgs` where supported. Preserve the
  existing lock file unless the task requires a dependency update. Update only the relevant inputs.

## Validation

Choose checks appropriate to the change. Documentation-only edits do not require Nix builds.

- Run `nix fmt -- <file> ...` on changed files. Treefmt runs rumdl formatting and checks for Markdown, including
  configured code block checks. See `treefmt.nix` for other formatters, diagnostics and exclusions. Keep the scope
  narrow.

- Use the following command to evaluate a host without building or activating it.

  ```sh
  nix eval --raw .#nixosConfigurations.jeta.config.system.build.toplevel.drvPath
  ```

  Replace `jeta` with `topc` or `yun` as appropriate. Evaluate every host that imports a changed shared module.
  For example, check `jeta` and `topc` for the Samsung disk module and all three for shared core or overlay changes.

- Build an exported package with `nix build --no-link .#<package>`.

- When a system build is warranted, use `nix build --no-link .#nixosConfigurations.jeta.config.system.build.toplevel`
  with the affected host name. Evaluation checks configuration construction. A build also checks realization.
  Neither proves runtime behavior.

- `nix flake check --no-build` is a broader evaluation check. The explicit formatting check in `flake.nix` is currently
  commented out, so this does not replace formatting checks.

- Builds and experiments are allowed. For resource-intensive builds expected to take over five minutes, ask the user
  to build the derivation and report the result. If Nix fails to fetch a derivation or source, stop and report it.

- Report what was actually checked, any failures, and whether the result was evaluated, built, or activated. Follow the
  user's requested scope for activation or deployment.

- Git-backed flakes omit untracked files. When evaluation cannot find a newly created module, check its Git tracking
  status before changing the Nix expression.

## Git and sensitive files

- Preserve existing working-tree changes by inspecting the starting state before editing.
- Each host loads `./secrets/agenix-rules.nix` through `mylib.loadAgenixRules` in `configuration.nix`.
  Check the rules for recipients and secret names. The Samsung disk module references its device secret directly.
- Check `.gitattributes` for `git-agecrypt` coverage. It protects selected files in `hosts/{jeta,yun}/shadow/`
  and `hosts/topc/system-modules/xray/xray.json`. Treefmt's `shadow/` exclusion does not cover that JSON file.
- Locally readable protected files can contain private configuration. Avoid reproducing their contents in logs, reports
  or commits outside their protected paths.
- If Git diff or staging fails because the configured `git-agecrypt` executable is missing, report the failure. Do not
  disable or bypass the clean filter to stage or commit plaintext. Local file editing remains possible. Review against a
  local pre-edit copy if needed.
