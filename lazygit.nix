{ eldritch, ... }:
{
  programs.lazygit = {
    enable = true;
    settings = {
      gui.theme = {
        activeBorderColor = [
          eldritch.green
          "bold"
        ];
        inactiveBorderColor = [ eldritch.comment ];
        searchingActiveBorderColor = [ eldritch.cyan ];
        optionsTextColor = [ eldritch.cyan ];
        selectedLineBgColor = [ eldritch.currentline ];
        cherryPickedCommitFgColor = [ eldritch.background ];
        cherryPickedCommitBgColor = [ eldritch.purple ];
        markedBaseCommitFgColor = [ eldritch.background ];
        markedBaseCommitBgColor = [ eldritch.orange ];
        unstagedChangesColor = [ eldritch.red ];
        defaultFgColor = [ eldritch.foreground ];
      };
      git.diffRenderers = [ { command = "delta --paging=never"; } ];
    };
  };
}
