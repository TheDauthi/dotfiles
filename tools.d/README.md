# tools.d

One file per optional command-line tool. At install, and on `shellrc update`,
each tool's system copy is used if it's at least `TOOL_MIN_VERSION`;
otherwise the installer offers to fetch the latest GitHub release into
`~/.shellrc/opt/<command>/<version>`, linked from `~/.shellrc/opt/bin`
(which is early on PATH, so a fetched copy beats an old system one).

The logic lives in `.installer/lib/tools.lib.sh`. A tool file is sourced in
a subshell and sets:

| Name | Meaning |
|---|---|
| `TOOL_COMMAND` | command name, e.g. `fzf` |
| `TOOL_REPO` | GitHub `owner/name` |
| `TOOL_MIN_VERSION` | system copies older than this lose to a fetched copy |
| `TOOL_KIND` | `asset-tarball`, `asset-file` or `source` (see the library) |
| `TOOL_PATH` | path of the command inside the unpacked release |
| `tool_version CMD` | print the version of the command at path CMD |
| `tool_asset_name VERSION OS ARCH` | (asset kinds) print the release asset's file name, or return 1 if there's no build for that platform |
| `tool_checksums_name VERSION` | (optional) print the release's sha256 checksum file name |
| `tool_requirements` | (optional) return 1, printing why, if the tool can't run on this machine; nothing is fetched |

OS is `linux`, `darwin`, `freebsd`, `openbsd`; ARCH is `amd64`, `arm64`,
`armv7`, `armv6`, `386`. Cygwin never downloads; it gets an install hint.
