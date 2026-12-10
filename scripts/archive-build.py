import pathlib, zipfile
with zipfile.ZipFile("release-assets/CC-Switch-4.0.52-build.zip", "w", zipfile.ZIP_DEFLATED) as archive:
    for path in [pathlib.Path("README.md"), pathlib.Path("LICENSE"), *pathlib.Path("scripts").glob("*")]:
        if path.is_file(): archive.write(path, str(path))
    archive.write(".github/workflows/desktop.yml", ".github/workflows/desktop-installers.yml")
