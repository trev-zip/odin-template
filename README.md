# odin template

[![check](https://trev.zip/template/odin/actions/workflows/check.yaml/badge.svg?branch=main&logo=forgejo&logoColor=%23bac2de&label=check&labelColor=%23313244)](https://trev.zip/template/odin/actions?workflow=check.yaml)
[![vulnerable](https://trev.zip/template/odin/actions/workflows/vulnerable.yaml/badge.svg?branch=main&logo=forgejo&logoColor=%23bac2de&label=vulnerable&labelColor=%23313244)](https://trev.zip/template/odin/actions?workflow=vulnerable.yaml)
[![nixpkgs](https://nix-shield.trev.zip/?url=https://trev.zip/template/odin/raw/branch/main/flake.lock&input=nixpkgs&logoColor=%23bac2de&labelColor=%23313244&color=%235277C3)](https://nixos.org/)
[![odin](<https://shields.trev.zip/badge/dynamic/regex?url=https://trev.zip/template/odin/raw/branch/main/src/version.odin&search=ODIN_VERSION%20%3E%3D%20%22(.*%3F)%22&replace=%241&logo=odin&logoColor=%23bac2de&label=version&labelColor=%23313244&color=%233882D2>)](https://odin-lang.org/)

template for [odin](https://odin-lang.org/)

to initialize a new project, create a repository from this template and run:

```sh
./init.sh "Title" "Description"
```

or, in a new git repository with an `origin` remote, run:

```sh
nix flake init -t git+https://trev.zip/template/odin
bash init.sh "Title" "Description"
```

part of [trev.zip/template](https://trev.zip/template)

## using

### docker

```sh
docker run trev.zip/template/odin:latest
```

### nix

```sh
nix run git+https://trev.zip/template/odin.git
```

### download

https://trev.zip/template/odin/releases

## contributing

see [CONTRIBUTING.md](CONTRIBUTING.md) for requirements and getting started
