import argparse
import shutil
import tempfile
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile


ROOT = Path(__file__).resolve().parents[1]
SETUP_FILES = (
    "Install-LEK-Bastler-KI.ps1",
    "Install-LEK-Bastler-KI.cmd",
    "Start-LEK-Bastler-KI.ps1",
    "Start-LEK-Bastler-KI.cmd",
    "KI-SETUP-README.txt",
)


def create_ai_setup_package(version, deploy_dir, output_path):
    deploy_dir = Path(deploy_dir)
    output_path = Path(output_path)
    expected_executable = deploy_dir / f"LEK-Bastler_{version}.exe"
    if not expected_executable.is_file():
        raise FileNotFoundError(f"Die Anwendung fehlt im Deploy-Ordner: {expected_executable}")

    setup_sources = [ROOT / "tools" / name for name in SETUP_FILES]
    missing_sources = [path for path in setup_sources if not path.is_file()]
    if missing_sources:
        raise FileNotFoundError(
            "Setup-Datei(en) fehlen: " + ", ".join(str(path) for path in missing_sources)
        )

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(
        prefix="lek-bastler-ki-setup-",
        dir=output_path.parent,
    ) as temporary_directory:
        staging_dir = Path(temporary_directory)
        for source in deploy_dir.iterdir():
            destination = staging_dir / source.name
            if source.is_dir():
                shutil.copytree(source, destination)
            else:
                shutil.copy2(source, destination)

        for source in setup_sources:
            shutil.copy2(source, staging_dir / source.name)

        installer_path = staging_dir / "Install-LEK-Bastler-KI.ps1"
        installer = installer_path.read_text(encoding="utf-8")
        if installer.count("__APP_VERSION__") != 1:
            raise ValueError("Versionsplatzhalter im KI-Setup-Installer fehlt oder ist mehrfach vorhanden.")
        installer_path.write_text(
            installer.replace("__APP_VERSION__", str(version)),
            encoding="utf-8",
            newline="",
        )

        with ZipFile(output_path, "w", compression=ZIP_DEFLATED, compresslevel=9) as package:
            for path in sorted(staging_dir.rglob("*")):
                if path.is_file():
                    package.write(path, path.relative_to(staging_dir).as_posix())


def main():
    parser = argparse.ArgumentParser(description="Erstellt das optionale LEK-Bastler-KI-Setup-ZIP.")
    parser.add_argument("--version", required=True)
    parser.add_argument("--deploy-dir", required=True)
    parser.add_argument("--output", required=True)
    arguments = parser.parse_args()
    create_ai_setup_package(arguments.version, arguments.deploy_dir, arguments.output)


if __name__ == "__main__":
    main()
