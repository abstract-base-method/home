{ eldritch, pkgs, ... }:
let
  command =
    name: dependencies:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [
        pkgs.coreutils
        pkgs.git
        pkgs.gum
      ]
      ++ dependencies;
      text = ''
        heading() {
          gum style --bold --foreground '${eldritch.cyan}' "◆  $1"
        }

        fail() {
          gum style --foreground '${eldritch.red}' "✗  $1" >&2
          exit 1
        }

        default_remote() {
          local remotes
          remotes=$(git remote)
          if [[ -n $remotes && $remotes != *$'\n'* ]]; then
            printf '%s' "$remotes"
          else
            printf origin
          fi
        }
      ''
      + builtins.readFile (./scripts + "/${name}.sh");
    };
  prepShip = command "prep-ship" [ ];
in
{
  home.packages = [
    prepShip
    (command "ship-it" [ prepShip ])
    (command "update-it" [ ])
    (command "diff-it" [ ])
  ];
}
