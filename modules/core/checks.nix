{
  config,
  self,
  inputs,
  ...
}:
let
  lib = inputs.nixpkgs.lib;
  features = config.nixconf.modules.nixos;
in
{
  perSystem =
    { pkgs, system, ... }:
    {
      checks = {
        # CI gate for the same linters the git hooks run, over the whole tree.
        format =
          pkgs.runCommand "nixconf-format-check"
            {
              nativeBuildInputs = with pkgs; [
                nixfmt
                shfmt
                shellcheck
                statix
                deadnix
              ];
              src = self;
            }
            ''
              cp -r "$src" work
              cd work
              chmod -R u+w .

              mapfile -t nix_files < <(find . -name '*.nix' -not -path './.devenv/*')
              nixfmt --check "''${nix_files[@]}"

              mapfile -t sh_files < <(find scripts -name '*.sh')
              shfmt -d -i 2 -s "''${sh_files[@]}"
              shellcheck -S warning "''${sh_files[@]}"

              statix check
              deadnix --fail

              mkdir -p "$out"
            '';

        # Workflows, YAML and secret scanning.
        lint =
          pkgs.runCommand "nixconf-lint-check"
            {
              nativeBuildInputs = with pkgs; [
                actionlint
                shellcheck
                yamllint
                gitleaks
              ];
              src = self;
            }
            ''
              cp -r "$src" work
              cd work
              chmod -R u+w .

              # actionlint only auto-detects a project when the directory has
              # both .github/workflows and .git; the store copy has no .git, so
              # pass the workflows and the config explicitly.
              mapfile -t wf_files < <(find .github/workflows -type f \( -name '*.yml' -o -name '*.yaml' \))
              actionlint -config-file .github/actionlint.yaml "''${wf_files[@]}"

              yamllint -c .yamllint.yml .github/workflows

              # The FIDO2 resident-key allowlist is in .gitleaks.toml.
              gitleaks dir . --no-banner --redact --config .gitleaks.toml

              mkdir -p "$out"
            '';

        # Evaluation-only check: a tier must never reference a feature name
        # that no module exports. Catches typos in the tier lists before a
        # host build does.
        tier-names =
          assert lib.assertMsg (lib.all (name: features ? ${name}) config.nixconf.nixosTierNames)
            "nixconf: unknown NixOS feature in a tier: ${
              builtins.concatStringsSep ", " (
                builtins.filter (name: !(features ? ${name})) config.nixconf.nixosTierNames
              )
            }";
          pkgs.runCommand "nixconf-tier-names" { } ''
            mkdir -p "$out"
          '';
      }
      // lib.optionalAttrs (system == "x86_64-linux") {
        # Boot the server feature set in QEMU and assert the services that make
        # it reachable actually come up. Catches module wiring, not disk layout.
        server-boot = pkgs.testers.nixosTest {
          name = "nixconf-server-boot";
          nodes.machine = {
            imports = [
              features.users
              features.security
              features.ssh
              features.nix
              features.packages
            ];
            modules = {
              users = {
                enable = true;
                userName = "alexis";
                extraGroups = [ "wheel" ];
              };
              security.enable = true;
              ssh.enable = true;
              nix.enable = true;
              packages = {
                enable = true;
                basic = true;
                nixTools = false;
              };
            };
            system.stateVersion = "26.05";
            networking.hostName = "server-test";
            users.users.root.password = "test";
          };
          testScript = ''
            machine.wait_for_unit("multi-user.target")
            machine.wait_for_unit("sshd.service")
            machine.succeed("systemctl is-enabled fail2ban.service")
            machine.succeed("nix --version")
          '';
        };
      };
    };
}
