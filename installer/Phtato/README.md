# Phtato PowerToys preview for x64

This is a per-user, unsigned desktop distribution of the fork. It includes
the PowerToys runner, Settings, desktop modules, Command Palette, and the
offline English–Chinese dictionary. See [Preview.txt](Preview.txt) for
installation limitations and settings shared with upstream builds.

## GitHub Actions

On Phtato/PowerToys, open **Actions → Phtato PowerToys preview → Run workflow**.
Select `main` and enter a version such as `0.1.0-preview.1`. Leave **Publish**
unchecked for a draft. Check it to publish a verified prerelease. The workflow
can refresh a draft for the same version and refuses an existing release tag.
It replaces the matching installer and checksum on the draft. The tag points
to the commit used by the workflow. Use a new version for each published build.

The Windows job builds, test-installs and hashes the installer. The Linux job
has release write access and verifies both uploaded files against GitHub's
SHA-256 digests. A successful file check does not test interactive desktop use.

## Build

Use a clean checkout and the standard PowerToys build prerequisites. Open a
Visual Studio 2026 x64 developer shell with Python 3.9+ and Inno Setup 6.7.3
on PATH. Run these commands from the repository root.

```powershell
git submodule update --init --depth 1 -- deps/ECDICT
./tools/build/build-essentials.cmd -Platform x64 -Configuration Release
./installer/Phtato/Build-Preview.ps1
```

Use `-Version X.Y.Z-preview.N` to match a workflow build. Pass `-Compiler`
with the full path to ISCC.exe if needed. The installer is
written to `artifacts/Phtato`. The packaging script reads the entire Release
output directory, so keep private files and unrelated builds out of it.

The build uses `PhtatoDistribution=true` to start the bundled desktop executable
without registering an MSIX or taking over the system's Command Palette protocol.
The Microsoft Visual C++ runtime is copied from the VS 2026 redistributable directory.

## Check the installer

Use an empty destination that does not yet exist. This check runs the installer
in verification mode and compares the installed module files, resources, and
dictionary with the local Release output.

```powershell
./installer/Phtato/Test-Preview.ps1 -Installer (Get-Item ./artifacts/Phtato/*-Setup.exe).FullName -Destination "$PWD/artifacts/verify-preview"
```

On a test machine, exit other instances, launch PowerToys, open Command Palette
and check window switching and dictionary lookup. Verify that disabling the
module exits the bundled process.
