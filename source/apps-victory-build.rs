//! Exports `D3D12SDKVersion` and `D3D12SDKPath` (main.rs) so Windows 10 loads
//! the Agility SDK from `D3D12\` beside victory.exe (root signature flags and
//! shader model 6.6 need it there). Ported from the VIctory-NVIDIA fork.
fn main() {
    if std::env::var("CARGO_CFG_TARGET_ENV").as_deref() == Ok("msvc") {
        println!("cargo:rustc-link-arg-bins=/EXPORT:D3D12SDKVersion,DATA");
        println!("cargo:rustc-link-arg-bins=/EXPORT:D3D12SDKPath,DATA");
    }
}
