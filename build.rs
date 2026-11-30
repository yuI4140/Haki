use std::fs;
use std::path::{Path, PathBuf};
use std::process::{exit, Command};

fn find_protocol(protocol: &str) -> Result<PathBuf, String> {
    let filename = format!("{protocol}.xml");
    let mut roots = vec![
        PathBuf::from("src/backends/wayland/wayland-protocols"),
        PathBuf::from("src/backends/wayland/wlr-protocols"),
    ];

    // Optional additional roots; use ":" between paths on Unix.
    if let Some(dirs) = std::env::var_os("WAYLAND_PROTOCOL_DIRS") {
        roots.extend(std::env::split_paths(&dirs));
    }

    roots.extend([
        PathBuf::from("/usr/share/wayland-protocols"),
        PathBuf::from("/usr/share/wlr-protocols"),
        PathBuf::from("/usr/local/share/wayland-protocols"),
        PathBuf::from("/usr/local/share/wlr-protocols"),
    ]);

    for root in roots {
        if !root.is_dir() {
            continue;
        }

        let mut matches = Vec::new();
        collect_named_files(&root, &filename, &mut matches)
            .map_err(|e| format!("searching {}: {e}", root.display()))?;

        matches.sort();
        matches.dedup();

        match matches.as_slice() {
            [path] => return Ok(path.clone()),
            [] => continue,
            _ => {
                return Err(format!(
                    "found multiple {filename} files under {}: {}",
                    root.display(),
                    matches
                        .iter()
                        .map(|p| p.display().to_string())
                        .collect::<Vec<_>>()
                        .join(", ")
                ));
            }
        }
    }

    Err(format!(
        "could not find {filename}; checked the vendored protocol directory, WAYLAND_PROTOCOL_DIRS, and standard system directories"
    ))
}

fn collect_named_files(
    dir: &Path,
    filename: &str,
    matches: &mut Vec<PathBuf>,
) -> std::io::Result<()> {
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let path = entry.path();
        let file_type = entry.file_type()?;

        if file_type.is_dir() {
            collect_named_files(&path, filename, matches)?;
        } else if file_type.is_file()
            && path.file_name().is_some_and(|name| name == filename)
        {
            matches.push(path);
        }
    }

    Ok(())
}

fn gen_protocol(out_dir: &str, protocol: &str) -> bool {
    let protocol_name = protocol.replace('-', "_");
    let out_dir = Path::new(out_dir);

    if let Err(e) = fs::create_dir_all(out_dir) {
        eprintln!("cannot create {}: {e}", out_dir.display());
        return false;
    }

    let protocol_xml = match find_protocol(protocol) {
        Ok(path) => path,
        Err(e) => {
            eprintln!("{e}");
            return false;
        }
    };

    let outpath_h = out_dir.join(format!("{protocol_name}.h"));
    let outpath_c = out_dir.join(format!("{protocol_name}.c"));

    let header = Command::new("wayland-scanner")
        .arg("client-header")
        .arg(&protocol_xml)
        .arg(&outpath_h)
        .output();

    let code = Command::new("wayland-scanner")
        .arg("private-code")
        .arg(&protocol_xml)
        .arg(&outpath_c)
        .output();

    match (header, code) {
        (Ok(header), Ok(code)) if header.status.success() && code.status.success() => {
            println!("{protocol}: generated in {}", out_dir.display());
            true
        }
        (header, code) => {
            if let Ok(output) = header {
                if !output.status.success() {
                    eprintln!(
                        "wayland-scanner client-header failed for {protocol}:\n{}",
                        String::from_utf8_lossy(&output.stderr)
                    );
                }
            }

            if let Ok(output) = code {
                if !output.status.success() {
                    eprintln!(
                        "wayland-scanner private-code failed for {protocol}:\n{}",
                        String::from_utf8_lossy(&output.stderr)
                    );
                }
            }

            false
        }
    }
}

fn main() {
    let out_dir = "src/backends/wayland";

    for protocol in [
        "xdg-shell",
        "wlr-screencopy-unstable-v1",
        "wlr-layer-shell-unstable-v1",
        "wlr-foreign-toplevel-management-unstable-v1",
    ] {
        if !gen_protocol(out_dir, protocol) {
            exit(1);
        }
    }
}
