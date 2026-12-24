{
  programs.ripgrep = {
    enable = true;

    # Match the Eldritch colors used by fzf.
    arguments = [
      "--colors=path:fg:0x04,0xd1,0xf9"
      "--colors=line:fg:0xf7,0xc6,0x7f"
      "--colors=match:fg:0x37,0xf4,0x99"
    ];
  };
}
