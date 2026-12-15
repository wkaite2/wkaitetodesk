use std::{env, fs, path::Path};

fn emit_private_server_config() {
    let manifest = Path::new(env!("CARGO_MANIFEST_DIR"));
    let path = manifest.join("../../res/wkaitedesk-server.toml");
    println!("cargo:rerun-if-changed={}", path.display());
    let mut server = String::new();
    let mut key = String::new();
    let mut api = String::new();
    if let Ok(text) = fs::read_to_string(&path) {
        for line in text.lines() {
            let line = line.trim();
            if line.is_empty() || line.starts_with('#') {
                continue;
            }
            let Some((name, value)) = line.split_once('=') else {
                continue;
            };
            let value = value.trim().trim_matches('\'').trim_matches('"');
            match name.trim() {
                "server" => server = value.to_owned(),
                "key" => key = value.to_owned(),
                "api" => api = value.to_owned(),
                _ => {}
            }
        }
    }
    println!("cargo:rustc-env=WKAITE_SERVER={server}");
    println!("cargo:rustc-env=WKAITE_KEY={key}");
    println!("cargo:rustc-env=WKAITE_API={api}");
}

fn main() {
    emit_private_server_config();
    let out_dir = format!("{}/protos", std::env::var("OUT_DIR").unwrap());

    std::fs::create_dir_all(&out_dir).unwrap();

    protobuf_codegen::Codegen::new()
        .pure()
        .out_dir(out_dir)
        .inputs(["protos/rendezvous.proto"])
        .include("protos")
        .customize(protobuf_codegen::Customize::default().tokio_bytes(true))
        .run()
        .expect("Codegen failed.");
}
