# YNOLarp

An independent, unofficial fan multiplayer project based on YNOproject and EasyRPG. It is not affiliated with the original projects or the creator of Yume Nikki.

## Components

- `ynoserver/`: modified YNOproject backend (GNU AGPL v3; see `ynoserver/COPYING`).
- `ynoengine/`: EasyRPG-based online engine (GNU GPL v3; see `ynoengine/COPYING` and third-party notices).
- `web/`: project web interface, including the updated HUD, account, social and cloud-save interfaces. See `NOTICE.md` for provenance and outstanding licensing checks.

## Building

The server uses Go 1.25.1 as specified in `ynoserver/go.mod`. From `ynoserver/`, run `GOTOOLCHAIN=auto go build -o ynolarp-server .`. See the example configuration files; do not commit a live configuration. MariaDB is required for the deployed service; a schema-only export is available at [ynoserver/schema.sql](ynoserver/schema.sql).

The engine includes upstream CMake configuration and Emscripten build scripts. They require a separate toolchain and dependencies. This source snapshot does not contain the deployed generated WebAssembly or JavaScript engine bundle. See [BUILD.md](BUILD.md) for the recorded engine revision, toolchain versions, build options and deployed artifact checksums. The precise dependency revisions, complete configuration procedure and corresponding source of the deployed release still require verification.

## Game content

Original game files, production credentials, account data, and player saves are not included. The software licenses do not grant rights to distribute the original game. Use game data only where you have the necessary permission.

## Credits and licenses

See [NOTICE.md](NOTICE.md). Original copyright and license notices are retained. The [account data review procedure](docs/ACCOUNT-ERASURE.md) documents the administrator's read-only data inventory. The closed-beta rules and interim privacy information are in [web/beta-info.html](web/beta-info.html). These are not final legal terms.
