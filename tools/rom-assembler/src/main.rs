// SPDX-License-Identifier: GPL-2.0-only
use std::env;
use std::ffi::OsString;
use std::fs::{self, File};
use std::io::{self, Read, Seek, SeekFrom, Write};
use std::path::{Path, PathBuf};
use std::process::Command;

const STOCK_KERNEL_SHA256: &str =
    "5e39aac02cfabd963371e6749b95d13671e5245831d2aac9bd7bdfa1e51b84a6";
const SPARSE_MAGIC: [u8; 4] = [0x3a, 0xff, 0x26, 0xed];

struct Options {
    backup: PathBuf,
    output: PathBuf,
    build: Option<PathBuf>,
    work: Option<PathBuf>,
    cross: Option<OsString>,
    prepare_only: bool,
}

fn usage() -> &'static str {
    "Usage: xr6p10-rom-assembler --backup DIR --output DIR [--build-root DIR --work-root DIR --cross PREFIX] [--prepare-only]\n\
     Backup names: kernel[.img], boot.img, boot.emmc.win, system.img, system.emmc.win (split .win000 files are supported).\n\
     TWRP system.ext4.win is a filesystem tar archive, not a raw ext4 image; use a raw stock partition backup instead."
}

fn options() -> Result<Option<Options>, String> {
    let mut args = env::args_os().skip(1);
    let mut backup = None;
    let mut output = None;
    let mut build = None;
    let mut work = None;
    let mut cross = None;
    let mut prepare_only = false;
    while let Some(arg) = args.next() {
        match arg.to_str() {
            Some("--help") | Some("-h") => {
                println!("{}", usage());
                return Ok(None);
            }
            Some("--prepare-only") => prepare_only = true,
            Some("--backup") => {
                backup = Some(PathBuf::from(
                    args.next().ok_or("--backup needs a directory")?,
                ))
            }
            Some("--output") => {
                output = Some(PathBuf::from(
                    args.next().ok_or("--output needs a directory")?,
                ))
            }
            Some("--build-root") => {
                build = Some(PathBuf::from(
                    args.next().ok_or("--build-root needs a directory")?,
                ))
            }
            Some("--work-root") => {
                work = Some(PathBuf::from(
                    args.next().ok_or("--work-root needs a directory")?,
                ))
            }
            Some("--cross") => cross = Some(args.next().ok_or("--cross needs a compiler prefix")?),
            _ => return Err(format!("Unknown argument: {}", arg.to_string_lossy())),
        }
    }
    Ok(Some(Options {
        backup: backup.ok_or("--backup is required")?,
        output: output.ok_or("--output is required")?,
        build,
        work,
        cross,
        prepare_only,
    }))
}

fn error(message: impl std::fmt::Display) -> String {
    message.to_string()
}

fn file(path: &Path) -> Result<File, String> {
    File::open(path).map_err(error)
}

fn read_at(path: &Path, offset: u64, size: usize) -> Result<Vec<u8>, String> {
    let mut input = file(path)?;
    input.seek(SeekFrom::Start(offset)).map_err(error)?;
    let mut bytes = vec![0; size];
    let count = input.read(&mut bytes).map_err(error)?;
    bytes.truncate(count);
    Ok(bytes)
}

fn write_new(path: &Path) -> Result<File, String> {
    File::options()
        .write(true)
        .create_new(true)
        .open(path)
        .map_err(error)
}

fn cleanup(path: &Path) -> Result<(), String> {
    match fs::remove_file(path) {
        Ok(()) => Ok(()),
        Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(()),
        Err(error) => Err(format!("Could not clean partial output: {error}")),
    }
}

fn copy_to(input: &Path, output: &Path) -> Result<(), String> {
    let mut source = file(input)?;
    let mut target = write_new(output)?;
    io::copy(&mut source, &mut target).map_err(error)?;
    Ok(())
}

fn sha256(path: &Path) -> Result<String, String> {
    let result = Command::new("sha256sum")
        .arg(path)
        .output()
        .map_err(error)?;
    if !result.status.success() {
        return Err("sha256sum failed".into());
    }
    let text = String::from_utf8(result.stdout).map_err(error)?;
    let hash = text
        .split_whitespace()
        .next()
        .ok_or("sha256sum returned no hash")?;
    if hash.len() != 64 || !hash.bytes().all(|byte| byte.is_ascii_hexdigit()) {
        return Err("sha256sum returned an invalid hash".into());
    }
    Ok(hash.to_ascii_lowercase())
}

fn backup_files(dir: &Path, names: &[&str]) -> Result<Vec<PathBuf>, String> {
    for name in names {
        let direct = dir.join(name);
        if direct.is_file() {
            return Ok(vec![direct]);
        }
        let mut parts = Vec::new();
        for index in 0..1000 {
            let path = dir.join(format!("{name}{index:03}"));
            if path.is_file() {
                parts.push((index, path));
            }
        }
        if !parts.is_empty() {
            if parts
                .iter()
                .enumerate()
                .any(|(expected, (index, _))| *index != expected)
            {
                return Err(format!("Non-contiguous split backup: {name}"));
            }
            return Ok(parts.into_iter().map(|(_, path)| path).collect());
        }
    }
    Err(format!(
        "No raw backup found; expected one of: {}",
        names.join(", ")
    ))
}

fn join_parts(parts: &[PathBuf], output: &Path) -> Result<PathBuf, String> {
    if parts.len() == 1 {
        return Ok(parts[0].clone());
    }
    let mut target = write_new(output)?;
    for part in parts {
        io::copy(&mut file(part)?, &mut target).map_err(error)?;
    }
    Ok(output.to_path_buf())
}

fn le32(bytes: &[u8], offset: usize) -> Option<u32> {
    Some(u32::from_le_bytes(
        bytes.get(offset..offset + 4)?.try_into().ok()?,
    ))
}

fn kernel_offset(header: &[u8]) -> Result<(u64, u32), String> {
    if header.get(..8) != Some(b"ANDROID!") {
        return Err("Not an Android boot image".into());
    }
    let size = le32(header, 8).ok_or("Truncated Android boot header")?;
    let version = le32(header, 40).ok_or("Truncated Android boot version")?;
    let page = if version >= 3 {
        4096
    } else {
        le32(header, 36).ok_or("Truncated Android page size")?
    };
    if !(2048..=65536).contains(&page)
        || !page.is_power_of_two()
        || size == 0
        || size > 64 * 1024 * 1024
    {
        return Err("Invalid Android kernel size or page size".into());
    }
    Ok((page as u64, size))
}

fn extract_kernel(input: &Path, output: &Path) -> Result<(), String> {
    let header = read_at(input, 0, 64)?;
    let (offset, size) = kernel_offset(&header)?;
    let mut source = file(input)?;
    source.seek(SeekFrom::Start(offset)).map_err(error)?;
    let mut target = write_new(output)?;
    let copied = io::copy(&mut source.take(size as u64), &mut target).map_err(error)?;
    if copied != size as u64 {
        drop(target);
        cleanup(output)?;
        return Err("Truncated Android kernel payload".into());
    }
    Ok(())
}

fn raw_system(input: &Path, output: &Path) -> Result<PathBuf, String> {
    let header = read_at(input, 0, 1082)?;
    if header.get(..4) == Some(&SPARSE_MAGIC) {
        if output.exists() {
            if read_at(output, 1080, 2)?.as_slice() == [0x53, 0xef] {
                return Ok(output.to_path_buf());
            }
            return Err("Sparse conversion output already exists and is not raw ext4".into());
        }
        let status = Command::new("simg2img")
            .arg(input)
            .arg(output)
            .status()
            .map_err(error)?;
        if !status.success() {
            cleanup(output)?;
            return Err("simg2img failed".into());
        }
        return raw_system(output, output);
    }
    if header.get(1080..1082) == Some(&[0x53, 0xef]) {
        return Ok(input.to_path_buf());
    }
    if header.get(..2) == Some(&[0x1f, 0x8b]) || read_at(input, 257, 5)?.as_slice() == b"ustar" {
        return Err("This is a filesystem archive, not raw ext4; obtain a raw stock system partition backup".into());
    }
    Err("Stock system is neither Android sparse nor raw ext4".into())
}

fn copy_output(source: &Path, target: &Path) -> Result<(), String> {
    if !source.is_file() {
        return Err(format!("Build did not produce {}", source.display()));
    }
    if target.exists() {
        return Err(format!("Output already exists: {}", target.display()));
    }
    copy_to(source, target)
}

fn run() -> Result<(), String> {
    let Some(options) = options()? else {
        return Ok(());
    };
    if !options.backup.is_dir() {
        return Err("Backup directory does not exist".into());
    }
    fs::create_dir_all(&options.output).map_err(error)?;
    let kernel_backup = backup_files(
        &options.backup,
        &["kernel", "kernel.img", "boot.img", "boot.emmc.win"],
    )?;
    let kernel_input = join_parts(
        &kernel_backup,
        &options.output.join("stock-kernel-parts.img"),
    )?;
    let kernel = options.output.join("stock-kernel.img");
    if kernel.exists() {
        if sha256(&kernel)? != STOCK_KERNEL_SHA256 {
            return Err(
                "Prepared stock kernel exists but does not match; choose a fresh output directory"
                    .into(),
            );
        }
    } else if read_at(&kernel_input, 0, 8)?.as_slice() == b"ANDROID!" {
        extract_kernel(&kernel_input, &kernel)?;
    } else if kernel_input != kernel {
        copy_to(&kernel_input, &kernel)?;
    }
    if sha256(&kernel)? != STOCK_KERNEL_SHA256 {
        return Err(
            "Stock kernel does not match the known XR6P10 payload; no build was started".into(),
        );
    }
    let system_backup = backup_files(
        &options.backup,
        &["system.img", "system.emmc.win", "system.ext4.win"],
    )?;
    let system_input = join_parts(
        &system_backup,
        &options.output.join("stock-system-parts.img"),
    )?;
    let system = raw_system(&system_input, &options.output.join("stock-system.raw.img"))?;
    println!("Verified stock kernel and raw ext4 system input; no data was uploaded.");
    if options.prepare_only {
        return Ok(());
    }
    let build = options
        .build
        .ok_or("--build-root is required unless --prepare-only is set")?;
    let work = options
        .work
        .ok_or("--work-root is required unless --prepare-only is set")?;
    let cross = options
        .cross
        .ok_or("--cross is required unless --prepare-only is set")?;
    let source = Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .and_then(Path::parent)
        .ok_or("Cannot locate repository")?;
    let status = Command::new("bash")
        .arg(source.join("tools/build-rom.sh"))
        .env("XR6P10_BUILD_ROOT", &build)
        .env("XR6P10_WORK_ROOT", &work)
        .env("XR6P10_STOCK_KERNEL", &kernel)
        .env("XR6P10_STOCK_SYSTEM", &system)
        .env("XR6P10_CROSS", cross)
        .status()
        .map_err(error)?;
    if !status.success() {
        return Err("ROM build failed".into());
    }
    let product = build.join("out-xr6p10-primary/target/product/XR6P10");
    for name in ["boot.img", "system.img"] {
        copy_output(&product.join(name), &options.output.join(name))?;
    }
    let mut checksums = write_new(&options.output.join("SHA256SUMS"))?;
    for name in ["boot.img", "system.img"] {
        writeln!(
            checksums,
            "{}  {}",
            sha256(&options.output.join(name))?,
            name
        )
        .map_err(error)?;
    }
    println!("Flashable images and checksums are in the private output directory.");
    Ok(())
}

fn main() {
    if let Err(message) = run() {
        eprintln!("{message}");
        std::process::exit(1);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::atomic::{AtomicU64, Ordering};

    static NEXT: AtomicU64 = AtomicU64::new(0);

    fn temp() -> PathBuf {
        let path = env::temp_dir().join(format!(
            "xr6p10-assembler-{}-{}",
            std::process::id(),
            NEXT.fetch_add(1, Ordering::Relaxed)
        ));
        fs::create_dir_all(&path).unwrap();
        path
    }

    fn header(page: u32, size: u32, version: u32) -> Vec<u8> {
        let mut bytes = vec![0; 64];
        bytes[..8].copy_from_slice(b"ANDROID!");
        bytes[8..12].copy_from_slice(&size.to_le_bytes());
        bytes[36..40].copy_from_slice(&page.to_le_bytes());
        bytes[40..44].copy_from_slice(&version.to_le_bytes());
        bytes
    }

    #[test]
    fn parses_stock_boot_layout() {
        assert_eq!(kernel_offset(&header(2048, 123, 0)).unwrap(), (2048, 123));
        assert_eq!(kernel_offset(&header(0, 123, 3)).unwrap(), (4096, 123));
        assert!(kernel_offset(&header(1000, 123, 0)).is_err());
        assert!(kernel_offset(&header(2048, 0, 0)).is_err());
    }

    #[test]
    fn rejects_truncated_kernel() {
        let dir = temp();
        let input = dir.join("boot.img");
        fs::write(&input, header(2048, 10, 0)).unwrap();
        assert!(extract_kernel(&input, &dir.join("kernel")).is_err());
    }

    #[test]
    fn extracts_only_kernel_payload() {
        let dir = temp();
        let input = dir.join("boot.img");
        let mut image = header(2048, 4, 0);
        image.resize(2048, 0);
        image.extend_from_slice(b"testnot-kernel");
        fs::write(&input, image).unwrap();
        extract_kernel(&input, &dir.join("kernel")).unwrap();
        assert_eq!(fs::read(dir.join("kernel")).unwrap(), b"test");
    }

    #[test]
    fn detects_split_files_and_rejects_gaps() {
        let dir = temp();
        fs::write(dir.join("system.emmc.win000"), b"one").unwrap();
        fs::write(dir.join("system.emmc.win001"), b"two").unwrap();
        assert_eq!(backup_files(&dir, &["system.emmc.win"]).unwrap().len(), 2);
        fs::remove_file(dir.join("system.emmc.win000")).unwrap();
        assert!(backup_files(&dir, &["system.emmc.win"]).is_err());
        fs::write(dir.join("system.emmc.win002"), b"three").unwrap();
        assert!(backup_files(&dir, &["system.emmc.win"]).is_err());
    }

    #[test]
    fn rejects_twrp_filesystem_archive() {
        let dir = temp();
        let input = dir.join("system.ext4.win");
        let mut bytes = vec![0; 512];
        bytes[257..262].copy_from_slice(b"ustar");
        fs::write(&input, bytes).unwrap();
        assert!(raw_system(&input, &dir.join("raw"))
            .unwrap_err()
            .contains("archive"));
    }

    #[test]
    fn accepts_raw_ext4() {
        let dir = temp();
        let input = dir.join("system.img");
        let mut bytes = vec![0; 1082];
        bytes[1080..1082].copy_from_slice(&[0x53, 0xef]);
        fs::write(&input, bytes).unwrap();
        assert_eq!(raw_system(&input, &dir.join("raw")).unwrap(), input);
    }
}
