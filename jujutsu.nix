{ eldritch, pkgs, ... }:
{
  programs.jujutsu.enable = true;

  # Leave jj/config.toml available for the user's identity and local settings.
  xdg.configFile."jj/conf.d/eldritch.toml".source =
    (pkgs.formats.toml { }).generate "jj-eldritch.toml"
      {
        colors = {
          change_id = eldritch.purple;
          commit_id = eldritch.cyan;
          author = eldritch.orange;
          timestamp = eldritch.comment;
          bookmarks = eldritch.pink;
          conflict = eldritch.red;
          "working_copy change_id" = eldritch.pink;
          "working_copy commit_id" = eldritch.cyan;
          "node working_copy".fg = eldritch.green;
          "diff header" = eldritch.purple;
          "diff hunk_header" = eldritch.cyan;
          "diff added".fg = eldritch.green;
          "diff removed".fg = eldritch.red;
        };
      };
}
