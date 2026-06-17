//! xtask — Rust-native task runner (build logic written in Rust itself).
//!
//! Standalone surface: every verb is inlined here; this never calls `.bin/*`. The two
//! interfaces are independent on purpose (see ../README.md "standalone contract").
//! Run `cargo xtask <verb>` (the alias lives in `.cargo/config.toml`).
//!
//! Uses only the standard library — no third-party crates — so the example stays
//! dependency-free and green out of the box. This is the Rust analogue of Go's `mage`
//! variant: the runner is part of the project's own source tree.

use std::env;
use std::process::{exit, Command};

fn cargo() -> String {
    env::var("CARGO").unwrap_or_else(|_| "cargo".into())
}

/// Run a command, streaming its output; return the exit code (0 on success).
fn run(program: &str, args: &[&str]) -> i32 {
    eprintln!("\x1b[1;34m==>\x1b[0m {program} {}", args.join(" "));
    let status = Command::new(program)
        .args(args)
        .status()
        .unwrap_or_else(|e| {
            eprintln!("failed to spawn {program}: {e}");
            exit(127);
        });
    status.code().unwrap_or(1)
}

/// Run a command; abort the whole xtask with its code if it failed.
fn must(code: i32) {
    if code != 0 {
        exit(code);
    }
}

fn main() {
    let argv: Vec<String> = env::args().skip(1).collect();
    let verb = argv.first().map(String::as_str).unwrap_or("help");
    let rest: Vec<&str> = argv.iter().skip(1).map(String::as_str).collect();
    let c = cargo();

    match verb {
        "doctor" => {
            must(run(&c, &["--version"]));
            must(run("rustc", &["--version"]));
        }
        "setup" => {
            // rustfmt/clippy ship with rustup's default profile but may be missing.
            if run(&c, &["fmt", "--version"]) != 0 {
                must(run("rustup", &["component", "add", "rustfmt"]));
            }
            if run(&c, &["clippy", "--version"]) != 0 {
                must(run("rustup", &["component", "add", "clippy"]));
            }
            must(run(&c, &["fetch"]));
        }
        "install" => must(run(&c, &["fetch", "--locked"])),
        "lint" => {
            must(run(&c, &["fmt", "--all", "--", "--check"]));
            must(run(
                &c,
                &["clippy", "--all-targets", "--", "-D", "warnings"],
            ));
        }
        "format" => must(run(&c, &["fmt", "--all"])),
        "test" => {
            let mut a = vec!["test"];
            a.extend(rest.iter().copied());
            must(run(&c, &a));
        }
        "build" => {
            must(run(&c, &["clean"]));
            must(run(&c, &["build", "--release"]));
            let _ = std::fs::create_dir_all("dist");
            must(run("cp", &["target/release/demo", "dist/demo"]));
            must(run("ls", &["-la", "dist"]));
        }
        "publish" => {
            // Non-destructive: dry-run packages + verifies but never uploads.
            let _ = run(&c, &["publish", "--dry-run", "--allow-dirty"]);
            println!("crates.io release: bump Cargo.toml, then: git tag v0.1.0 && git push origin v0.1.0");
            println!("CI publishes on the tag via Trusted Publishing (OIDC, no stored token)");
        }
        "clean" => {
            let _ = std::fs::remove_dir_all("dist");
            must(run(&c, &["clean"]));
        }
        "shellrc" => {
            println!("# ===== Rust dev setup =====");
            println!(r#"export PATH="$HOME/.cargo/bin:$PATH""#);
            println!(r#"alias ct="cargo test""#);
            println!(r#"alias cx="cargo xtask""#);
            println!(r#"alias cf="cargo fmt --all""#);
        }
        other => {
            if other != "help" {
                eprintln!("unknown verb: {other}");
            }
            println!("usage: cargo xtask <verb>");
            println!("verbs: doctor setup install lint format test build publish clean shellrc");
            if other != "help" {
                exit(2);
            }
        }
    }
}
