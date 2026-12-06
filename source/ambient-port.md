# Porting two blocks from bymsec/victory-rx580 into this fork's ambient.rs

Source of both blocks: `crates/victory-gpu/src/ambient.rs`, HLSL `raise()` / `mean()`,
bymsec/victory-rx580 @ main (ambient.rs 28,247 bytes). GPL-3.0-or-later, same licence as this fork.

Apply in this order, one at a time, so each change can be judged on screen:

1. magenta filter (fixes the purple/magenta patches)
2. per-role log line (tells you whether `Resolve` runs at all)
3. fresh-room bound (fixes a room keeping its old light)

---

## 1. Magenta filter

In the HLSL `raise()` kernel, immediately after the title's own light is read back:

```hlsl
    float3 was = unpack(light[p]);
```

insert:

```hlsl
    // Filter magenta garbage probes left by uninitialized/corrupted memory on AMD.
    if (was.g < 0.5 * min(was.r, was.b) && max(was.r, was.b) > 0.02) was = 0.0;
```

Placement rules:

- It must come **before** `float left = dot(was, LUMA);` and before `was *= min(1.0, top / ...)`.
  A filtered probe then counts as zero instead of being clamped up to a non-zero bound.
- If this fork already clamps `was` upward (to a `least`/floor value) before that line, move the
  filter **above** that clamp, otherwise the clamp re-introduces the magenta.
- Uses no registers and no branches beyond the two compares; no root-constant change.

## 2. Fresh-room bound

bymsec bounds what the title's own resolve left, right after the light level jumps
(walking into a new room), to **1x** the estimate, rising back to the normal multiple:

```hlsl
    float bound = fresh > 0.0 ? lerp(1.0, most, saturate(cells[CELLS].a / fresh)) : most;
    float top = max(dot(found, LUMA) * bound, 1e-6);
    float has = dot(was, LUMA);
    was *= min(1.0, top / max(has, 1e-6));
```

`cells[CELLS].a` is *seconds since the light around last jumped*, maintained in `mean()`:

```hlsl
    float a = max(dot(now, LUMA), 1e-5), b = max(dot(was.rgb, LUMA), 1e-5);
    bool jumped = jump > 0.0 && max(a / b, b / a) > jump;
    float age = was.a > 0.0 && !jumped ? was.a + dt : 0.001;
    cells[CELLS] = float4(was.a > 0.0 ? lerp(was.rgb, now, jumped ? 1.0 : follow) : now, age);
```

bymsec passes `fresh` as root constant 13 (`words[13]`), default `0` (off) via
`VICTORY_AMBIENT_SETTLE=<ms>,<jump>,<fresh seconds>`.

### Variant A - this fork has a spare root constant

Add the parameter exactly as bymsec does: one float in the cbuffer, one `words[n] = fresh.to_bits()`,
one env field. Cleanest and matches upstream.

### Variant B - no spare constant (recommended for a first try)

Hardcode the window to 1.5 s and reuse the existing `bounce` multiple as the upper limit:

```hlsl
    float bound = lerp(1.0, bounce, saturate(cells[CELLS].a / 1.5));
```

This needs `cells[CELLS].a` to already hold the age in seconds. If it holds something else
(or nothing), add the `jumped`/`age` lines from `mean()` above. If `mean()` has no `dt`
available, a fixed `0.033` still works but the window stretches at low frame rates:
at ~12 fps the age advances ~0.4 s per real second, so 1.5 "seconds" becomes ~3.7 real ones.
If that is too slow, use `0.083` (one frame at 12 fps).

### If the constant layout is full

`bymsec` moved from 15 to 16 root constants when it added the floor (toast in commit
`339b2b0`, "root constants 15 -> 16"), so a 16th is known to fit the root signature
(`RootConstants(num32BitConstants=16, b0)`). Do not exceed 16.

---

## 3. Per-role log line (so `Resolve` is visible)

bymsec's current limiter is global, so `Radiance` (always first in a frame) uses it up and
`Resolve` is never printed. Replace the limiter with one bit per role:

```rust
static SAID: Mutex<u32> = Mutex::new(0);
{
    let mut said = SAID.lock().unwrap_or_else(|e| e.into_inner());
    let bit = match role {
        Role::Resolve => 1,
        Role::Radiance => 2,
        Role::Air => 4,
    };
    if *said & bit == 0 {
        *said |= bit;
        tracing::info!(
            ?role,
            size = ?views.size,
            level,
            constant,
            "a stand-in for the indirect light"
        );
    }
}
```

Then in `run.log` look for one line per role:

```
a stand-in for the indirect light role=Resolve ...
a stand-in for the indirect light role=Radiance ...
```

- `Resolve` present -> the wall light is being written; the remaining dark is level/floor/air tuning.
- `Resolve` missing -> the pass never matches (`role()` looks for `CS_ScreenProbes_TemporalResolve`
  in the container bytes) or `after()` returns early (`KEPT` false / `Set::Off`). That is the
  black-interior cause, and no tuning of `_AIR`/`_FLOOR` will fix it.

---

## Test protocol

Baseline (current build), then one change at a time, same save, same time of day:

| run | change | look for |
|---|---|---|
| 0 | none | note interiors, magenta panels, doorway blow-out |
| 1 | magenta filter only | purple/magenta gone, interiors unchanged |
| 2 | + per-role log | `role=Resolve` line present? |
| 3 | + fresh bound | interior corrects within ~1 s of entering, not minutes |

Keep `VICTORY_AMBIENT=1` for these runs, not `1.1`, so a bright doorway does not hide a dark wall.
`_AIR=0.15` caps the inscattered volume at 15% of the room; test one run with `_AIR=1` as well,
separately, so its effect is not confused with the bound.

## Not verified

Neither block has been compiled or run here: this machine is Linux with no Windows SDK, no GPU,
and no copy of this fork's source. Both are taken from a build that ships and is tested on RX 580;
the RDNA1 path is unproven.
