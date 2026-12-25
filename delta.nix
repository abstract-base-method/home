{
  config,
  eldritch,
  lib,
  ...
}:
{
  programs.git = {
    enable = true;
    settings.core.pager = lib.getExe config.programs.delta.package;
  };
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      dark = true;
      navigate = true;
      line-numbers = true;
      side-by-side = true;
      file-style = "bold ${eldritch.cyan}";
      file-decoration-style = "${eldritch.comment} ul";
      hunk-header-style = "file line-number syntax";
      hunk-header-decoration-style = "${eldritch.purple} box";
      line-numbers-minus-style = eldritch.red;
      line-numbers-plus-style = eldritch.green;
      line-numbers-zero-style = eldritch.comment;
      minus-style = "syntax #42283d";
      minus-emph-style = "syntax #71344b";
      plus-style = "syntax #193b3a";
      plus-emph-style = "syntax #16564b";
    };
  };
}
