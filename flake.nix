{
  description = "odin template";

  nixConfig = {
    extra-substituters = [
      "https://nix.trev.zip"
    ];
    extra-trusted-public-keys = [
      "trev:I39N/EsnHkvfmsbx8RUW+ia5dOzojTQNCTzKYij1chU="
    ];
  };

  inputs = {
    self.submodules = true; # odin dependencies
    systems.url = "github:spotdemo4/systems";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    trevpkgs = {
      url = "github:spotdemo4/trevpkgs";
      inputs.systems.follows = "systems";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      trevpkgs,
      ...
    }:
    trevpkgs.libs.mkFlake (
      system: pkgs: {

        # nix develop [#...]
        devShells = {
          default = pkgs.mkShell {
            shellHook = pkgs.trev.shellhook.ref;
            packages = with pkgs; [
              # odin
              odin
              ols
              lldb

              vscode-json-languageserver # json
              yaml-language-server # yaml
              tombi # toml
              oxfmt # format

              # nix
              nixd
              nixfmt

              # util
              treefmt
              trev.bumper
            ];
          };

          bump = pkgs.mkShell {
            packages = with pkgs; [
              trev.bumper
            ];
          };

          release = pkgs.mkShell {
            packages = with pkgs; [
              trev.flake-release
            ];
          };

          update = pkgs.mkShell {
            packages = with pkgs; [
              trev.renovate
            ];
          };

          vulnerable = pkgs.mkShell {
            packages = with pkgs; [
              osv-scanner # odin
              flake-checker # nix
              zizmor # actions
            ];
          };
        };

        # nix build [#...]
        packages = {
          default = pkgs.stdenv.mkDerivation (
            final: with pkgs.lib; {
              pname = "odin-template";
              version = "0.1.1";

              src = fileset.toSource {
                root = ./.;
                fileset = fileset.unions [
                  ./LICENSE
                  (fileset.maybeMissing ./deps)
                  ./src
                ];
              };

              # Odin only links for the platform it runs on, so it builds an object for
              # $CC to link.
              odinTarget =
                let
                  inherit (pkgs.stdenv.hostPlatform.go) GOOS GOARCH;
                  arch =
                    {
                      "386" = "i386";
                      arm = "arm32";
                    }
                    .${GOARCH} or GOARCH;
                in
                "${GOOS}_${arch}";
              # The libraries of each `foreign import` in the program and its packages
              linkFlags = [
                "-lm"
              ]
              ++ optionals pkgs.stdenv.hostPlatform.isWindows [
                # Odin's entry point is wmain, and its stack probes have MSVC's name
                "-municode"
                "-Wl,--defsym=__chkstk=___chkstk_ms"
                "-lbcrypt"
                "-lntdll"
                "-lsynchronization"
              ];
              canRunTarget = pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform;

              nativeBuildInputs = with pkgs; [
                pkgsBuildBuild.odin
              ];

              dontConfigure = true;

              # Odin stores source paths in the program, which would keep the compiler
              # in its closure
              disallowedReferences = [ pkgs.pkgsBuildBuild.odin ];
              buildPhase = ''
                runHook preBuild
                mkdir build
                odin build src -target:${final.odinTarget} -build-mode:obj -o:speed -out:build/odin_template.o \
                  -path-prefix-map:${pkgs.pkgsBuildBuild.odin}/share=odin -path-prefix-map:"$PWD"=.
                $CC build/odin_template.o -o build/odin_template ${escapeShellArgs final.linkFlags}
                runHook postBuild
              '';

              doCheck = true;
              checkPhase = ''
                runHook preCheck
                ${optionalString final.canRunTarget ''
                  odin test src -out:odin_template_test
                ''}
                runHook postCheck
              '';

              installPhase = ''
                runHook preInstall
                install -Dm755 -t "$out/bin" "build/odin_template${pkgs.stdenv.hostPlatform.extensions.executable}"
                runHook postInstall
              '';

              doInstallCheck = true;
              installCheckPhase = ''
                runHook preInstallCheck
                test "$("$out/bin/odin_template")" = "Hello, world!"
                runHook postInstallCheck
              '';

              meta = {
                mainProgram = "odin_template";
                description = "odin template";
                license = licenses.mit;
                platforms = platforms.all;
                homepage = "https://trev.zip/template/odin";
                downloadPage = "https://trev.zip/template/odin/releases";
                changelog = "https://trev.zip/template/odin/releases/tag/v${final.version}";
                sourceProvenance = [ sourceTypes.fromSource ];
                maintainers = [ maintainers.spotdemo4 ];
              };
            }
          );
        };

        # nix build #images.[...]
        images = {
          default = pkgs.trev.libs.mkImage {
            src = self.packages.${system}.default;
          };
        };

        # nix flake init -t git+https://trev.zip/template/odin
        templates = {
          default = {
            path = ./.;
            description = "odin template";
            welcomeText = ''
              # odin template

              `init.sh` requires a git repository with an `origin` remote:

              ```sh
              git init
              git remote add origin <url>
              bash init.sh "Title" "Description"
              ```
            '';
          };
        };

        # nix fmt
        formatter = pkgs.treefmt.withConfig {
          configFile = ./treefmt.toml;
          runtimeInputs = with pkgs; [
            bash
            ols
            nixfmt
            oxfmt
          ];
        };

        # nix flake check
        checks = pkgs.trev.libs.mkChecks {
          odin-lint = {
            root = ./.;
            files = [
              ./odinfmt.json
              (pkgs.lib.fileset.maybeMissing ./deps)
              ./src
            ];
            packages = with pkgs; [
              odin
              ols
            ];
            script = ''
              # Only vet the project's own packages, not its dependencies
              packages=$(find src -name '*.odin' -exec sed -nE 's/^package[[:space:]]+([[:alnum:]_]+).*/\1/p' {} + | sort -u | paste -sd,)
              odin check src -vet -vet-tabs -strict-style -no-entry-point \
                -vet-packages:"$packages" -strict-style-packages:"$packages"
              for source in $(find src -name '*.odin'); do
                diff --unified "$source" <(odinfmt "$source")
              done
            '';
          };

          init = {
            root = ./.;
            packages = with pkgs; [
              git
              odin
              jq
              shellcheck
              self.formatter.${system}
            ];
            # odin links with the SDK that xcrun finds, and apple-sdk provides both.
            # Checks have no C compiler, which would bring them in.
            buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.apple-sdk ];
            script = ''
              shellcheck init.sh init.test.sh
              bash init.test.sh
            '';
          };

          nix = {
            root = ./.;
            filter = file: file.hasExt "nix";
            ignore = pkgs.lib.fileset.maybeMissing ./deps;
            packages = with pkgs; [
              nixfmt
            ];
            script = ''
              nixfmt --check "$file"
            '';
          };

          actions-gh = {
            root = ./.github/workflows;
            filter = file: file.hasExt "yaml";
            packages = with pkgs; [
              action-validator
              zizmor
            ];
            script = ''
              action-validator "$file"
              zizmor --offline "$file"
            '';
          };

          actions-fj = {
            root = ./.forgejo/workflows;
            filter = file: file.hasExt "yaml";
            packages = with pkgs; [
              forgejo-runner
              zizmor
            ];
            script = ''
              forgejo-runner validate --workflow --path "$file"
              zizmor --offline "$file"
            '';
          };

          actions-gt = {
            root = ./.gitea/workflows;
            filter = file: file.hasExt "yaml";
            packages = with pkgs; [
              action-validator
              gitea-actions-runner
              zizmor
            ];
            script = ''
              gitea-runner exec --list --workflows "$file"
              action-validator "$file"
              zizmor --offline "$file"
            '';
          };

          renovate-gh = {
            root = ./.github;
            files = ./.github/renovate.jsonc;
            packages = with pkgs; [
              trev.renovate
            ];
            script = ''
              renovate-config-validator renovate.jsonc
            '';
          };

          renovate-fj = {
            root = ./.forgejo;
            files = ./.forgejo/renovate.jsonc;
            packages = with pkgs; [
              trev.renovate
            ];
            script = ''
              renovate-config-validator renovate.jsonc
            '';
          };

          renovate-gt = {
            root = ./.gitea;
            files = ./.gitea/renovate.jsonc;
            packages = with pkgs; [
              trev.renovate
            ];
            script = ''
              renovate-config-validator renovate.jsonc
            '';
          };

          config = {
            root = ./.;
            filter =
              file:
              file.hasExt "json"
              || file.hasExt "jsonc"
              || file.hasExt "yaml"
              || file.hasExt "toml"
              || file.hasExt "md";
            ignore = pkgs.lib.fileset.maybeMissing ./deps;
            packages = with pkgs; [
              oxfmt
            ];
            script = ''
              oxfmt --check
            '';
          };
        };
      }
    );
}
