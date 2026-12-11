# Repository guide

This repository contains the Nix flake for the current system and related packages and development shells.

- `jeta`: current laptop, `x86_64-linux`, user `kein`.
- `yun`: remote VPS used as a proxy/VPN, also `x86_64-linux`, user `kein`.
- `topc`: local mini-PC, used as a home-server, also `x86_64-linux`, user `kein`.

## Where to make changes

Keep this map focused on responsibilities and entry points. Use `rg --files` for the current file inventory and follow
`imports` to determine which modules are active; a file's presence does not mean it is enabled.

| Path | Responsibility |
| ---- | -------------- |
| `flake.nix` | Inputs, host construction, module arguments, overlays, exported packages, development shells and formatter. |
| `hosts/<host>/configuration.nix` | Host's NixOS imports and general system configuration; reached through `default.nix`. |
| `hosts/<host>/home-manager.nix` | Host's Home Manager imports and general user configuration. |
| `hosts/<host>/system-modules/` | Host-specific NixOS services and settings; `default.nix` lists imports. |
| `hosts/<host>/home-modules/` | Host-specific user applications and settings; `default.nix` lists imports. |
| `hosts/jeta/hardware-modules/` | Laptop hardware workarounds, kernel/ACPI patches and facter data; also inspect `hardware-configuration.nix`. |
| `universal/{system-modules,home-modules}/` | Shared configurations, explicitly imported by hosts. Changes may affect both hosts. |
| `options/{nixos,home-manager}/` | Reusable option/module implementations, including `better-code` and Zotero. Host configuration selects and configures them. |
| `mylib/` | Custom Nix helpers. `default.nix` discovers sibling `.nix` files and assembles the library. |
| `pkgs/overlay.nix` | Local package overrides and additions, applied to both hosts and the flake's package set. |
| `pkgs/` | Package expressions and patches. Check overlay wiring before assuming an expression is used. |
| `shells/` | Development shell definitions and shared constructors; `default.nix` exports the named shells. |
| `treefmt.nix`, `.editorconfig` | Formatting and static diagnostic configuration. |
| `hosts/<host>/shadow/` | Sensitive configuration, including locally readable files protected by Git encryption filters. |
| `secrets/agenix/`, `secrets/keys/` | Agenix recipient declarations and encrypted secrets; public keys. |

Useful starting points on `jeta`: `home-modules/hypr/` for Hyprland, `home-modules/desktop-utils/` for desktop
applications, `system-modules/wayland/` for session integration and Stylix, `home-modules/vscode/` for editor profiles,
and `system-modules/xray/` for proxy configuration.

## Module and package conventions

- Put host-specific changes under that host. Use `universal/` for intentionally shared configuration and `options/` for
  reusable module behavior.
- New host modules generally need an explicit import in the relevant `default.nix` or host entry point. Check the
  complete import chain, including commented-out imports.
- Both hosts receive `cfg` (host/user metadata) and `ipkgs` (packages from flake inputs) through `specialArgs`; Home
  Manager receives the same arguments through `extraSpecialArgs`. Only `jeta` currently receives `mylib` as a module
  argument. Inspect `flake.nix` before relying on additional arguments.
- Home Manager is integrated into NixOS with `useGlobalPkgs = true` and `useUserPackages = true`. Its changes are
  included in the host's system build.
- Adding a package to the overlay does not automatically expose it as `.#<package>`. Add it to `outputs.packages` in
  `flake.nix` when direct flake builds are needed.
- Follow surrounding Nix style and `.editorconfig` (two-space indentation for Nix). Keep unrelated formatting changes
  out of the patch.

## Dependencies and local sources

- Local upstream clones are available at `/home/kein/repos/nixpkgs` and `/home/kein/repos/home-manager`. Use them to
  inspect implementations and options, but check `flake.lock`: their checkout revisions may differ from this flake's
  pinned versions.

- For new inputs in this flake, make their nixpkgs input follow this flake's `nixpkgs` where supported. Preserve the
  existing lock file unless the task requires a dependency update; update only the relevant inputs.

## Validation

Choose checks appropriate to the change. Documentation-only edits do not require Nix builds.

- Format changed files with `nix fmt -- <file> ...`. The formatter runs treefmt, including Nix/JSON formatting,
  `nixf-diagnose`, and an EditorConfig fixer. Avoid a repository-wide formatting pass for a narrow change.

- Evaluate an affected host without building or activating it:

  ```sh
  nix eval --raw .#nixosConfigurations.jeta.config.system.build.toplevel.drvPath
  ```

  Substitute `yun` for VPS changes; evaluate both hosts when changing shared modules or overlay behavior used by both.

- Build an exported package with `nix build --no-link .#<package>`.

- When a system build is warranted, use `nix build --no-link .#nixosConfigurations.jeta.config.system.build.toplevel`
  (or `yun`). Evaluation checks configuration construction; a build also checks realization. Neither proves runtime
  behavior.

- `nix flake check --no-build` is a broader evaluation check. The explicit formatting check in `flake.nix` is currently
  commented out, so this does not replace formatting checks.

- Builds and experiments are allowed. Ask before an optional, auxiliary build expected to exceed 15 minutes.

- Report what was actually checked, any failures, and whether the result was evaluated, built, or activated. Follow the
  user's requested scope for activation or deployment.

- Git-backed flakes omit untracked files. When evaluation cannot find a newly created module, check its Git tracking
  status before changing the Nix expression.

## Git and sensitive files

- Preserve existing working-tree changes; inspect the starting state before editing.
- `.gitattributes` is the source of truth for `git-agecrypt` protection. It covers selected files
  under `shadow/`; do not assume every file in that directory is encrypted.
- Locally readable protected files can contain private configuration. Avoid reproducing their contents in logs, reports
  or commits outside their protected paths.
- If Git diff or staging fails because the configured `git-agecrypt` executable is missing, report the failure. Do not
  disable or bypass the clean filter to stage or commit plaintext. Local file editing remains possible; review against a
  local pre-edit copy if needed.
