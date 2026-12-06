# Night rendering from bymsec/victory-rx580, staged for this build

Provenance: `https://github.com/bymsec/victory-rx580`, commit
`dc6412f433dd0ed338914201f8ff9cda6c2041ac` (2026-12-04 01:02:39 +0300,
"modmenu: World probes: gather on by default ..."), GPL-3.0-or-later.
The `LICENSE` in that repository is byte-identical to this one
(sha256 `3972dc97...b36986`), so the files below stay under the same licence.

These files are **staged, not integrated**. Nothing here is compiled, and no
tracked file in this repository has been changed.

## What is here

| file | size | lines | sha256 (first 12) | what it is |
|---|---|---|---|---|
| `ambient.rs` | 28,247 | 697 | `4b91e54a1e05` | The night/shade renderer. A stand-in for the indirect light the title traces rays for: follows `CS_ScreenProbes_TemporalResolve`, estimates the light from the frame in a 64x36 grid, and raises the title's own output to it. Contains the magenta filter, the floor, the air cap and the settle/fresh-room bound. |
| `lightprobe.rs` | 12,669 | 311 | `fc4633988b08` | `VICTORY_LIGHT_PROBE=<file.csv>` diagnostics: per-frame exposure, lux factor, and the title's-resolve / stand-in / written means. `ambient.rs` links against it (`words[11]`), so it cannot be left out. |
| `skip_clear.rs` | 6,406 | 157 | `8d4d8e6bb706` | Clears the **3D volumes** a skipped compute dispatch would have written to neutral, so a skipped pass does not show as RGB garbage (car glass at night). 2D images are left alone. |
| `hdr-clamp-reference.rs` | small | - | - | The `VICTORY_HDR_CLAMP` hunk from `crates/victory-shader/src/emit/lower.rs` plus its shader-cache key line: pixel colour outputs held to `[-65024, 65024]`, NaN to the top, so the title's temporal passes cannot turn out-of-range values into coloured glitter. |

`ambient.rs` switches: `VICTORY_AMBIENT` (`1` = full estimate, `constant:<level>` = upstream
behaviour, off = the title's own output), `VICTORY_AMBIENT_FLOOR`, `VICTORY_AMBIENT_AIR`,
`VICTORY_AMBIENT_SHADE=<strength>,<radius>`, `VICTORY_AMBIENT_SETTLE=<ms>,<jump>[,<fresh s>]`.

## What a real merge has to reproduce

These are the touch points in the 580 tree; the same five places exist in this fork,
at different line numbers:

| where (580 tree) | what it does |
|---|---|
| `crates/victory-gpu/src/lib.rs:19,21,110` | `mod ambient; mod lightprobe; mod skip_clear;` |
| `pipeline.rs:66` | pipeline field `ambient: Option<crate::ambient::Role>` |
| `pipeline.rs:128` | `ambient: (stage == "compute").then(\|\| crate::ambient::role(bytes)).flatten()` |
| `pipeline.rs:586` | `ambient::read_live(text)` - the `@ambient=`/`@shade=` lines of the skip file |
| `pipeline.rs:69,130` | `probe: Option<crate::lightprobe::Role>` and its `role(bytes)` |
| `draw.rs:4425` | gate on `crate::ambient::on()` |
| `draw.rs:4438-4465` | `fn ambient(...)`: builds `Views` from the four descriptor locations and calls `ambient::after(list, role, &views)` |
| `draw.rs:4601-4621` | `lightprobe::after_exposure` / `after_lux` |
| `draw.rs:4342,4504-4514` | `skip_clear::on()` / `value` / `first_this_frame` / `cpu_view` |

Title-specific constants in `ambient.rs` that must be checked against this build, not copied
blindly - they are a root-parameter index and a dword offset in the descriptor table:

```rust
pub(crate) const LIGHT:    (u8, u32) = (1, 176); // Resolve's diffuse-light output
pub(crate) const DEPTH:    (u8, u32) = (0, 464); // Resolve's scene depth
pub(crate) const RADIANCE: (u8, u32) = (1, 16);  // visible surfaces' light
pub(crate) const AIR:      (u8, u32) = (1, 32);  // inscattered volume
```

The root signature is `RootConstants(num32BitConstants=16, b0)`; the 16th constant is the
floor (bymsec moved 15 -> 16 in commit `339b2b0`).

## Why this cannot simply be dropped in

This fork's `ambient.rs` has at least 908 lines (its highest source position in
`source/fingerprint.txt` is `ambient.rs:908`); the staged file is 697 lines. They are the same
idea at different generations: this fork's log line reads
`a stand-in for the indirect light active role=Radiance level=1.1 floor=0.6 bounce=3.6`,
which is not the string in this file (`... light role=... level=...`), and `bounce` is not a
switch here (`most` is). Replacing the file wholesale would compile only if every internal
gizmo matches, and would throw away this fork's own tuning.

Port the blocks, judged one at a time - see `../ambient-port.md` for the three smallest
ones (magenta filter, fresh-room bound, per-role logging).

## Not done

- No build, no `cargo check`, no compiler on this machine, and the crate is Windows/D3D12-only.
- Nothing merged into `victory.exe`; that is a 10 MB prebuilt binary and cannot take Rust/HLSL.
- Nothing committed or pushed. These files are untracked.
