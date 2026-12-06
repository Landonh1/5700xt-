// VICTORY_HDR_CLAMP - extracted from bymsec/victory-rx580 dc6412f
// crates/victory-shader/src/emit/lower.rs (source lines shown as comments)

// --- lower.rs:14-24 -------------------------------------------------
use super::shader::{Shader, flags};
use crate::ShaderError;

/// Whether pixel float colour outputs are held to the console's HDR range
/// (`VICTORY_HDR_CLAMP=1`; off by default so the shader cache keeps its key,
/// see `victory-gpu` shader_cache.rs).
pub fn hdr_clamp() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| std::env::var_os("VICTORY_HDR_CLAMP").is_some_and(|v| v == "1"))
}


// --- lower.rs:5974-6000 (fn clamp_hdr) -----------------------------
    }

    /// Holds a pixel float colour output to the console's HDR range
    /// `[-65024, 65024]`, a NaN to the top (`VICTORY_HDR_CLAMP=1`). Values
    /// above 65504 become +Inf in the host's 16-bit float targets, which the
    /// title's temporal passes keep and its tonemap turns into coloured
    /// glitter that builds up (car glass, lamps). Ported from
    /// Marvisak/VIctory 1aa3c0fe (trustno1-coder/VIctory-NVIDIA 2e855b0,
    /// aki-gta6/aki-runtime 01f6f31 via ProjectLeonida/mandy 1411b6c).
    fn clamp_hdr(&mut self, f: V) -> V {
        if !hdr_clamp() {
            return f;
        }
        let c = self.cur;
        let min = self.s.m.f32((-HDR_MAX).to_bits());
        let max = self.s.m.f32(HDR_MAX.to_bits());
        let lo = self.binary(35, f, min); // FMax
        let hi = self.binary(36, lo, max); // FMin
        let nan = self.is_nan_f32(f);
        self.s.m.select(c, nan, max, hi)
    }

    /// `a - floor(a)`, which on the hardware never reaches 1.0: where it
    /// would round to it (a tiny negative `a`), the result is `below_one`,
    /// the largest value under 1.0 in the operation's width. Hosts differ
    /// here (some give 1.0). Comparing against a `threshold` distinct from
    /// `below_one` prevents drivers (observed on NVIDIA) from folding

// --- victory-gpu/src/shader_cache.rs:383-389 (cache key) -----------
        }
        // Pixel colour outputs held to the HDR range (`VICTORY_HDR_CLAMP=1`);
        // only when on, for the same reason.
        if victory_shader::emit::hdr_clamp() {
            bytes.extend_from_slice(b"VICTORY_HDR_CLAMP=1");
        }
        // `VICTORY_TABLE_SLOT_WORDS=1` (frozen faces, Drumroll): 16-bit typed
