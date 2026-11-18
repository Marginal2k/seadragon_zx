# Bundled packer (Windows binaries)

| File | Tool | Source / license |
|---|---|---|
| `zx0.exe`, `dzx0.exe` | ZX0 v2.2 compressor / decompressor by Einar Saukas | https://github.com/einar-saukas/ZX0 (BSD 3-Clause) |

On other systems put a native `zx0` into `PATH` (or point the `ZX0` environment variable at it);
otherwise `build.py` runs `zx0.exe` through wine. `dzx0.exe` is not used by the build; it is handy
for checking packed data. MegaLZ (used by the 2010 release) is kept at the git tag `release-2010`.
