{ config, eldritch, ... }:
{
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    # Home Manager exports STARSHIP_CONFIG, leaving any standalone config intact.
    configPath = "${config.xdg.configHome}/starship/home-manager.toml";
    settings = {
      palette = "eldritch";
      palettes.eldritch = eldritch // {
        blue = eldritch.cyan;
        magenta = eldritch.pink;
        text = eldritch.foreground;
      };

      # Keep Starship's default layout, replacing the individual VCS modules
      # with one selector. Using $all here would also render Git separately.
      format =
        "$username$hostname$localip$shlvl$singularity$kubernetes$nats$directory$vcsh$vcs"
        + "$docker_context$package$bun$c$cmake$cobol$cpp$daml$dart$deno$dotnet$elixir$elm"
        + "$erlang$fennel$fortran$gleam$golang$gradle$haskell$haxe$helm$java$julia$kotlin"
        + "$lua$maven$mojo$nim$nodejs$ocaml$odin$opa$perl$php$pulumi$purescript$python"
        + "$quarto$raku$rlang$red$ruby$rust$scala$solidity$swift$terraform$typst$vlang"
        + "$vagrant$xmake$zig$buf$guix_shell$nix_shell$conda$pixi$meson$spack$memory_usage"
        + "$aws$gcloud$openstack$azure$scaleway$direnv$env_var$mise$crystal$custom$sudo"
        + "$cmd_duration$line_break$jobs$battery$time$status$container$netns$os$shell$character";

      vcs = {
        # Colocated workspaces have both .jj and .git.
        order = [
          "jj"
          "git"
          "hg"
          "pijul"
          "fossil"
        ];
        jj_modules = "[jj](bold purple) $jj_bookmark$jj_change$jj_status";
        git_modules = "[git](bold purple) $git_branch$git_commit$git_state$git_status";
      };

      jj_bookmark = {
        format = "[$bookmark(@$remote)$diverged( +$overflow_count)]($style) ";
        style = "bold pink";
      };
      jj_change = {
        prefix_style = "bold purple";
        suffix_style = "comment";
      };
      jj_status = {
        description_empty = "";
        style = "bold orange";
      };

      git_branch = {
        format = "[$branch(:$remote_branch)]($style) ";
        only_attached = true;
        style = "bold pink";
      };
      git_commit = {
        format = "[$hash$tag]($style) ";
        style = "bold cyan";
      };
      git_status.style = "bold orange";
    };
  };
}
