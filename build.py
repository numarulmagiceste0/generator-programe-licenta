from __future__ import annotations

import os
import platform
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
BUILD = ROOT / "build"
DIST = ROOT / "dist"
RELEASE = ROOT / "release"
APP_NAME = "DemonstratorLicenta"
RELEASE_TAG = "v2026_07_02_5formule_negatie_fix2"
BACKEND_NAME = "test_multime_vida_backend"


def run(command: list[str], cwd: Path | None = None) -> None:
    print("\n>", " ".join(command))
    subprocess.run(command, cwd=str(cwd) if cwd else None, check=True)


def require_program(name: str, message: str) -> str:
    result = shutil.which(name)
    if result is None:
        raise SystemExit(message)
    return result


def ensure_pyinstaller() -> None:
    try:
        import PyInstaller  # noqa: F401
    except ImportError:
        print("PyInstaller nu este instalat. Îl instalez acum...")
        run([sys.executable, "-m", "pip", "install", "pyinstaller"])


def compile_backend(system: str) -> Path:
    ghc = require_program(
        "ghc",
        "GHC nu este instalat sau nu este în PATH. Instalează GHCup/GHC și rulează din nou build.py.",
    )
    BUILD.mkdir(parents=True, exist_ok=True)
    extension = ".exe" if system == "Windows" else ""
    backend = BUILD / f"{BACKEND_NAME}{extension}"

    command = [
        ghc,
        "-O2",
        "-threaded",
        "-rtsopts",
        "-with-rtsopts=-K1G",
        "FisierDeTest.hs",
        "Algoritm.hs",
        "NBG.hs",
        "-o",
        str(backend),
    ]
    run(command, cwd=SRC)
    return backend


def build_gui(system: str, backend: Path) -> Path:
    ensure_pyinstaller()
    shutil.rmtree(DIST, ignore_errors=True)
    work = BUILD / "pyinstaller"
    spec = BUILD / "spec"
    shutil.rmtree(work, ignore_errors=True)
    shutil.rmtree(spec, ignore_errors=True)
    work.mkdir(parents=True, exist_ok=True)
    spec.mkdir(parents=True, exist_ok=True)

    command = [
        sys.executable,
        "-m",
        "PyInstaller",
        "--noconfirm",
        "--clean",
        "--windowed",
        "--onedir",
        "--name",
        APP_NAME,
        "--distpath",
        str(DIST),
        "--workpath",
        str(work),
        "--specpath",
        str(spec),
    ]

    icon = ROOT / "assets" / ("icon.ico" if system == "Windows" else "icon.png")
    if icon.exists():
        command.extend(["--icon", str(icon)])

    command.append(str(ROOT / "DemonstratorLicenta.py"))
    run(command, cwd=ROOT)

    if system == "Darwin":
        package_root = DIST / f"{APP_NAME}.app"
        runtime_dir = package_root / "Contents" / "MacOS"
        if not runtime_dir.exists():
            raise SystemExit(f"Nu am găsit pachetul macOS: {package_root}")
    else:
        package_root = DIST / APP_NAME
        runtime_dir = package_root
        runtime_dir.mkdir(parents=True, exist_ok=True)

    shutil.copy2(backend, runtime_dir / backend.name)
    if system != "Windows":
        os.chmod(runtime_dir / backend.name, 0o755)

    assets = ROOT / "assets"
    if assets.exists():
        shutil.copytree(assets, runtime_dir / "assets", dirs_exist_ok=True)

    readme = ROOT / "README.md"
    if readme.exists():
        shutil.copy2(readme, runtime_dir / "README.md")

    return package_root


def create_archive(system: str, package_root: Path) -> Path:
    RELEASE.mkdir(exist_ok=True)
    platform_name = {"Windows": "Windows", "Linux": "Linux", "Darwin": "macOS"}.get(system, system)
    folder_name = f"{APP_NAME}_{RELEASE_TAG}_{platform_name}"
    staging_root = BUILD / "release_staging"
    staging = staging_root / folder_name
    shutil.rmtree(staging_root, ignore_errors=True)
    staging_root.mkdir(parents=True, exist_ok=True)

    if system == "Darwin":
        staging.mkdir(parents=True, exist_ok=True)
        shutil.copytree(package_root, staging / package_root.name)
    else:
        shutil.copytree(package_root, staging)

    base = RELEASE / folder_name
    if system == "Linux":
        archive = shutil.make_archive(str(base), "gztar", root_dir=staging.parent, base_dir=staging.name)
    else:
        archive = shutil.make_archive(str(base), "zip", root_dir=staging.parent, base_dir=staging.name)
    return Path(archive)


def main() -> None:
    system = platform.system()
    if system not in {"Windows", "Linux", "Darwin"}:
        raise SystemExit(f"Sistem neacceptat automat: {system}")

    backend = compile_backend(system)
    package_root = build_gui(system, backend)
    archive = create_archive(system, package_root)
    print("\nBuild terminat.")
    print(f"Pachet aplicație: {package_root}")
    print(f"Arhivă release: {archive}")


if __name__ == "__main__":
    main()
