# Build and deployment notes

## Backend

The backend module declares Go 1.25.1 (see `ynoserver/go.mod`). The deployed beta executable reported Go 1.27.5, GOOS=linux, GOARCH=amd64, GOAMD64=v1, CGO_ENABLED=0, buildmode=exe, and compiler=gc via `go version -m` on 2026-12-12.

The embedded VCS metadata identifies commit `365f757da357ba3b1a8296b2ea1dc09408066c4d`, with `vcs.modified=false`. This is the account data review build before its merge into main. The module dependency versions are recorded in `go.mod` and `go.sum`. The metadata provides evidence of the build revision, not an independent clean rebuild or binary integrity verification.

```sh
cd ynoserver
GOTOOLCHAIN=auto go build -o ynolarp-server .
```

For a new MariaDB installation, create an empty database and import `ynoserver/schema.sql`. Configure a dedicated database user and copy `config.yml.example` to a private runtime configuration. Never commit production credentials, signing keys or player data. The schema contains table definitions, not player records.

## Web engine

Recorded on 2026-12-12 from the maintainer's local build and VPS.

- Base engine revision: `9aa9a4bca1683ce430cd1fb1353f8b852994d3cb`.
- Modified files relative to the local upstream checkout: `CMakeLists.txt` and `resources/emscripten/emscripten-pre.js`. The maintainer compared both against the repository copy with no differences reported.
- Emscripten reported version: 7.0.5-git.
- CMake reported version: 4.5.1.
- Build type: Release; generator: Ninja.
- The CMake prefix points to the Emscripten dependency prefix produced by an external buildscripts checkout. `liblcf_DIR` points to `lib/cmake/liblcf` within that prefix.
- The toolchain file is `cmake/Modules/Platform/Emscripten.cmake` inside the Emscripten 7.0.5 Homebrew installation's `libexec` directory. Absolute local paths are omitted for portability.

The observed configuration used the following parameters (replace placeholders with actual local paths; this is not yet a complete configure command):

```sh
-G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_PREFIX_PATH="$DEPS_PREFIX" \
  -Dliblcf_DIR="$DEPS_PREFIX/lib/cmake/liblcf" \
  -DCMAKE_TOOLCHAIN_FILE="$EMSCRIPTEN_ROOT/cmake/Modules/Platform/Emscripten.cmake"
```

The maintainer identified the external dependency build checkout as [EasyRPG/buildscripts at 84cf2f449a0d1c09f17d2bbf3d28f4f573aa718a](https://github.com/EasyRPG/buildscripts/tree/84cf2f449a0d1c09f17d2bbf3d28f4f573aa718a). The installed liblcf CMake package version file reports `PACKAGE_VERSION "0.8.1"`, confirmed by the maintainer on 2026-12-12. The dependency checkout contains a liblcf directory under its Emscripten build prefix. The exact liblcf Git revision, any local changes, dependency build options and Emscripten source revision remain unverified.

The following options were recorded from the existing CMake cache (not a complete configure command).

```text
BUILD_SHARED_LIBS:BOOL=ON
CMAKE_EXPORT_BUILD_DATABASE:BOOL=
CMAKE_EXPORT_COMPILE_COMMANDS:BOOL=
CMAKE_FIND_PACKAGE_PREFER_CONFIG:BOOL=ON
CMAKE_SKIP_INSTALL_RPATH:BOOL=NO
CMAKE_SKIP_RPATH:BOOL=NO
CMAKE_VERBOSE_MAKEFILE:BOOL=FALSE
EMSCRIPTEN_FORCE_COMPILERS:BOOL=ON
EMSCRIPTEN_GENERATE_BITCODE_STATIC_LIBRARIES:BOOL=OFF
PLAYER_BUILD_LIBLCF:BOOL=OFF
PLAYER_ENABLE_BENCHMARKS:BOOL=OFF
PLAYER_ENABLE_DRWAV:BOOL=ON
PLAYER_ENABLE_FMMIDI:BOOL=OFF
PLAYER_ENABLE_TESTS:BOOL=ON
PLAYER_FIND_ROOT_PATH_APPEND:BOOL=OFF
PLAYER_JS_AUDIO_WORKLETS:BOOL=OFF
PLAYER_JS_BUILD_SHELL:BOOL=ON
PLAYER_NONFREE:BOOL=OFF
PLAYER_WITH_BAEKMUK:BOOL=ON
PLAYER_WITH_FLUIDLITE:BOOL=OFF
PLAYER_WITH_FLUIDSYNTH:BOOL=ON
PLAYER_WITH_FREETYPE:BOOL=ON
PLAYER_WITH_HARFBUZZ:BOOL=ON
PLAYER_WITH_LHASA:BOOL=ON
PLAYER_WITH_LIBSNDFILE:BOOL=ON
PLAYER_WITH_MPG123:BOOL=ON
PLAYER_WITH_OGGVORBIS:BOOL=ON
PLAYER_WITH_OPUS:BOOL=ON
PLAYER_WITH_SAMPLERATE:BOOL=ON
PLAYER_WITH_SPEEXDSP:BOOL=ON
PLAYER_WITH_WILDMIDI:BOOL=OFF
PLAYER_WITH_WQY:BOOL=ON
PLAYER_WITH_XMP:BOOL=OFF
```

The maintainer built from an already configured directory using:

```sh
cd ynoengine
cmake --build build-web -j 4
cp build-web/ynoengine.9aa9a4bca.js build-web/ynoengine.9aa9a4bca.wasm ../web/
```

### Deployed artifact checksums

The maintainer reported identical SHA-256 values on the Mac and VPS:

```text
05b3fca1ff0242f9e8db7d1335acbb15456783345347acd7d06f86d1e5633ef2  ynoengine.9aa9a4bca.js
9fba83eaa71ab5ed83d6607ff1d6752f6abec7dbf061fbc87ff1cfe5317327fe  ynoengine.9aa9a4bca.wasm
```

## Remaining reproducibility and licensing checks

Matching checksums establish that the two reported copies of the compiled artifacts match; they do not prove that a fresh build from this repository reproduces them. Record the full original configure command, exact Emscripten revision, remaining dependency versions and exact source revisions (including liblcf), toolchain setup and any required build scripts. The external buildscripts checkout revision is recorded above. The deployed backend reports the clean VCS revision recorded above; retain access to that revision and verify the build independently. Review the provenance and license of each web file. A clean rebuild and deployment test have not yet been performed. See NOTICE.md for licensing notes.

Original game data is not provided. Obtain any necessary permissions separately.
