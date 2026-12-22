# contributing

## requirements

- [nix](https://nixos.org/)

## getting started

```sh
nix develop
```

with [direnv](https://direnv.net/):

```sh
direnv allow
```

### dependencies

add an odin library as a git submodule in `deps`:

```sh
git submodule add <url> deps/<name>
```

then import it from a package in `src`:

```odin
import "../deps/<name>"
```

if it links a library with `foreign import`, add the library to `linkFlags` in `flake.nix`, under `isWindows` if it's only for windows

renovate updates submodules to the latest commit of their default branch, or to the latest version if `branch` in `.gitmodules` is a version tag. only minor and patch updates to tagged versions merge automatically

the `vulnerable` workflow checks submodules, and c libraries bundled with them, for known vulnerabilities every week

after cloning, fetch the submodules with:

```sh
git submodule update --init --recursive
```

### run

```sh
nix run
```

with [odin](https://odin-lang.org/):

```sh
odin run src
```

### format

```sh
nix fmt
```

with [odin](https://odin-lang.org/):

```sh
odinfmt -w src
```

### check

```sh
nix flake check
```

with [odin](https://odin-lang.org/):

```sh
odin check src -vet -vet-tabs -strict-style -no-entry-point
odin test src
```

### build

```sh
nix build
```

with [odin](https://odin-lang.org/):

```sh
mkdir -p build
odin build src -out:build/odin_template
```

### release

with [bumper](https://trev.zip/llc/bumper):

```sh
bumper
```

releases are created automatically for [significant](https://www.conventionalcommits.org/en/v1.0.0/#summary) changes
