{ eldritch, ... }:
{
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      palette = "eldritch";
      palettes.eldritch = eldritch // {
        blue = eldritch.cyan;
        magenta = eldritch.pink;
        text = eldritch.foreground;
      };
    };
  };
}
