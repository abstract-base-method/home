{
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    enableGitIntegration = true;
    nix-direnv.enable = true;
  };

  programs.zsh = {
    enable = true;
    shellAliases = {
      ls = "ls -lashG";
      vim = "nvim";
    };

    sessionVariables = {
      EDITOR = "nvim";
      TERM = "xterm-256color";
      COLORTERM = "truecolor";
    };

    defaultKeymap = "emacs";
    initContent = ''
      export GPG_TTY="$(tty)"
      bindkey ";3C" forward-word
      bindkey ";3D" backward-word
    '';

    history = {
      path = "$HOME/.zsh_history";
      size = 10000;
      save = 10000;
      append = true;
      share = false;
    };
  };
}
