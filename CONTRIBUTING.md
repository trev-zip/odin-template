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
