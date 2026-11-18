# Bundled packers (Windows binaries)

| File | Tool | Source / license |
|---|---|---|
| `zx0.exe`, `dzx0.exe` | ZX0 v2.2 compressor / decompressor by Einar Saukas | https://github.com/einar-saukas/ZX0 (BSD 3-Clause) |
| `MegaLZ.exe` | MegaLZ packer v4.89 (used only for the release-identical build, `build.py --verify`) | from the original Sea Dragon source archive |

On other systems put native `zx0` / `megalz` into `PATH` (or point the `ZX0` / `MEGALZ`
environment variables at them); otherwise `build.py` runs these files through wine.
`dzx0.exe` is not used by the build; it is handy for checking packed data.
