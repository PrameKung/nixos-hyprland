# NixOS Configuration Context

## Goal

Design a modular NixOS configuration that:

- Supports multiple machines/hosts.
- Allows each host to select only the features it needs.
- Keeps modules small and composable.
- Avoids large all-in-one modules such as a single `development.nix`.
- Treats features like Docker, Python, Node.js, Steam, Hyprland, etc. as independent modules.
- Allows reusable profiles as optional bundles.
- Keeps host-specific package selection and configuration in each host's `configuration.nix`.
- Makes the configuration easy for both humans and AI agents to understand and modify.

The overall design principle is:

> Build each host configuration like LEGO: import only the modules/features that the host actually needs.

---

## Recommended Repository Structure

```text
nixos-config/
├── flake.nix
├── flake.lock
│
├── hosts/
│   ├── tuf-a14/
│   │   ├── configuration.nix
│   │   └── hardware-configuration.nix
│   │
│   ├── desktop/
│   │   ├── configuration.nix
│   │   └── hardware-configuration.nix
│   │
│   └── vm/
│       ├── configuration.nix
│       └── hardware-configuration.nix
│
├── modules/
│   ├── system/
│   │   ├── boot.nix
│   │   ├── networking.nix
│   │   ├── locale.nix
│   │   └── security.nix
│   │
│   ├── desktop/
│   │   ├── hyprland.nix
│   │   ├── audio.nix
│   │   ├── bluetooth.nix
│   │   └── fonts.nix
│   │
│   ├── dev/
│   │   ├── git.nix
│   │   ├── python.nix
│   │   ├── nodejs.nix
│   │   ├── rust.nix
│   │   ├── c-cpp.nix
│   │   └── java.nix
│   │
│   ├── virtualisation/
│   │   ├── docker.nix
│   │   ├── podman.nix
│   │   ├── libvirt.nix
│   │   └── virtualbox.nix
│   │
│   ├── gaming/
│   │   ├── steam.nix
│   │   ├── gamemode.nix
│   │   └── gamescope.nix
│   │
│   └── services/
│       ├── ssh.nix
│       ├── tailscale.nix
│       └── syncthing.nix
│
├── profiles/
│   ├── laptop.nix
│   ├── workstation.nix
│   ├── developer.nix
│   └── gaming.nix
│
└── users/
    ├── noravit/
    │   ├── default.nix
    │   ├── shell.nix
    │   └── git.nix
    └── shared.nix
```

---

## Directory Responsibilities

### `hosts/`

Contains machine-specific configuration.

Each machine should have its own directory:

```text
hosts/<hostname>/
├── configuration.nix
└── hardware-configuration.nix
```

Examples:

```text
hosts/tuf-a14/
hosts/desktop/
hosts/vm/
```

`configuration.nix` is the main entry point for that host.

It should decide:

- Which modules are enabled/imported.
- Which profiles are used.
- Which package groups the machine needs.
- Hostname.
- Machine-specific drivers.
- Machine-specific services.
- Hardware-related overrides.

Avoid putting reusable implementation logic here if it can live in a module.

---

## Module Design

Modules should represent one feature or responsibility whenever practical.

Good examples:

```text
dev/python.nix
dev/nodejs.nix
virtualisation/docker.nix
gaming/steam.nix
desktop/hyprland.nix
services/ssh.nix
```

Avoid broad modules such as:

```text
development.nix
everything-desktop.nix
all-services.nix
```

unless they are explicitly intended as optional profiles/bundles.

### Important Rule

Do not assume that enabling development tools means enabling Docker.

For example, this host may need:

```text
git
python
nodejs
```

but not:

```text
docker
```

Therefore Docker belongs in:

```text
modules/virtualisation/docker.nix
```

rather than inside a generic development module.

The same principle applies to other optional technologies.

---

## Profiles

`profiles/` contains optional bundles of modules.

Profiles are convenience layers, not mandatory abstractions.

Example:

```text
profiles/developer.nix
```

may import:

```text
dev/git.nix
dev/python.nix
dev/nodejs.nix
dev/c-cpp.nix
```

but should not automatically import unrelated optional features such as Docker unless that profile is explicitly intended to include it.

Example conceptual structure:

```text
developer
├── git
├── python
├── nodejs
└── c-cpp
```

A host can use a profile and still add individual modules.

Example:

```text
tuf-a14
├── profile: developer
├── virtualisation/docker
├── desktop/hyprland
└── gaming/steam
```

Profiles should remain thin and mostly consist of imports.

---

## Host Composition Model

Think of each host as being composed from reusable features.

Example:

```text
tuf-a14
├── system/boot
├── system/networking
├── desktop/hyprland
├── desktop/audio
├── dev/git
├── dev/python
├── dev/nodejs
├── virtualisation/docker
├── gaming/steam
└── services/ssh
```

Another machine may use:

```text
vm
├── system/boot
├── system/networking
├── dev/git
├── dev/python
└── services/ssh
```

Another desktop may use:

```text
desktop
├── desktop/hyprland
├── dev/git
├── dev/rust
├── dev/c-cpp
├── virtualisation/podman
├── virtualisation/libvirt
└── gaming/steam
```

No machine should be forced to inherit features that it does not need.

---

## Package Management Preference

Package selection should remain visible from the host configuration.

Prefer keeping host-level package sets or package selections in:

```text
hosts/<hostname>/configuration.nix
```

rather than hiding all package choices deep inside modules.

Modules may still require packages internally when those packages are part of the feature itself.

Example:

- `docker.nix` can configure Docker-related system options.
- `hyprland.nix` can configure Hyprland-related options.
- General user/application package selection should remain easy to inspect from the host configuration.

When package sets are used, give them clear names such as:

```text
core
dev
desktop
gaming
media
```

The design should allow modules or host configuration to reference package sets by name if needed.

---

## Users

Reusable user configuration belongs under:

```text
users/
```

Example:

```text
users/noravit/
├── default.nix
├── shell.nix
└── git.nix
```

User modules may configure:

- User account.
- Groups.
- Shell.
- Git defaults.
- User-level tools.
- Home Manager integration if added later.

Avoid duplicating the same user configuration across multiple hosts.

Host-specific user differences should be overridden from the host configuration when necessary.

---

## Design Principles

When modifying this repository, follow these rules:

1. Prefer small composable modules.
2. A module should ideally represent one feature or closely related responsibility.
3. Do not put Docker inside a generic development module.
4. Do not force every host to use the same development stack.
5. Keep hardware-specific configuration under the relevant host.
6. Keep reusable configuration under `modules/`.
7. Use `profiles/` only as optional convenience bundles.
8. Profiles should mainly import modules rather than duplicate configuration.
9. Avoid unnecessary abstraction.
10. Optimize for readability and easy manual editing.
11. Hosts should clearly show which features they enable.
12. Avoid giant `default.nix` files that hide the actual enabled components.
13. Prefer explicit imports over magic auto-discovery unless there is a strong reason.
14. New technologies should normally become their own module if they can be enabled independently.
15. The repository should remain scalable from a few machines to many machines without restructuring everything.

---

## Mental Model

Use this hierarchy:

```text
Flake
  │
  ├── Host
  │    │
  │    ├── Profiles (optional bundles)
  │    │
  │    └── Modules (individual features)
  │
  ├── Shared Modules
  └── Shared Users
```

Or more simply:

```text
Host
 │
 ├── Profiles
 │
 └── Modules
       ├── dev/python
       ├── dev/nodejs
       ├── virtualisation/docker
       ├── desktop/hyprland
       ├── gaming/steam
       └── services/ssh
```

The host decides what it wants.

Modules define how each feature works.

Profiles provide optional presets.

Users define reusable user-level configuration.

---

## Guidance for AI Agents

When adding or changing configuration:

- First determine whether the change is host-specific or reusable.
- If reusable, create or modify a module.
- If it can be enabled independently, prefer its own module.
- If several modules are commonly used together, optionally create a profile.
- Do not move unrelated package choices into feature modules.
- Do not add Docker automatically just because a host is used for development.
- Keep imports explicit and easy to trace.
- Preserve the modular structure.
- Avoid refactoring into a more complex framework unless it provides a clear practical benefit.
- Prefer straightforward Nix over clever abstractions.

If unsure where something belongs:

```text
Machine-specific?      -> hosts/<hostname>/
Reusable feature?      -> modules/<category>/
Reusable bundle?       -> profiles/
Reusable user config?  -> users/
Hardware-generated?    -> hosts/<hostname>/hardware-configuration.nix
```

The primary goal is a clean, modular, multi-host NixOS configuration that remains easy to understand and customize.
