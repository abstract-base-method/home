{ eldritch, lib, ... }:
let
  # jq expects ANSI foreground codes with decimal RGB components.
  foreground =
    hex:
    "38;2;"
    + lib.concatMapStringsSep ";" (i: toString (lib.fromHexString (builtins.substring i 2 hex))) [
      1
      3
      5
    ];
in
{
  programs.jq = {
    enable = true;
    colors = {
      null = foreground eldritch.comment;
      false = foreground eldritch.red;
      true = foreground eldritch.green;
      numbers = foreground eldritch.orange;
      strings = foreground eldritch.green;
      arrays = foreground eldritch.purple;
      objects = foreground eldritch.foreground;
      objectKeys = foreground eldritch.cyan;
    };
  };
}
