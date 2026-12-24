{ eldritch, pkgs, ... }:
{
  home.packages = [ pkgs.gum ];
  home.sessionVariables = {
    GUM_CHOOSE_HEADER_FOREGROUND = eldritch.purple;
    GUM_CHOOSE_CURSOR_FOREGROUND = eldritch.cyan;
    GUM_CHOOSE_SELECTED_FOREGROUND = eldritch.green;
    GUM_CONFIRM_PROMPT_FOREGROUND = eldritch.purple;
    GUM_CONFIRM_SELECTED_BACKGROUND = eldritch.green;
    GUM_CONFIRM_SELECTED_FOREGROUND = eldritch.background;
    GUM_CONFIRM_UNSELECTED_BACKGROUND = eldritch.currentline;
    GUM_CONFIRM_UNSELECTED_FOREGROUND = eldritch.foreground;
    GUM_FILTER_PROMPT_FOREGROUND = eldritch.cyan;
    GUM_FILTER_INDICATOR_FOREGROUND = eldritch.pink;
    GUM_FILTER_MATCH_FOREGROUND = eldritch.green;
    GUM_INPUT_PROMPT_FOREGROUND = eldritch.cyan;
    GUM_INPUT_CURSOR_FOREGROUND = eldritch.pink;
    GUM_SPIN_SPINNER_FOREGROUND = eldritch.purple;
    GUM_SPIN_TITLE_FOREGROUND = eldritch.foreground;
    GUM_WRITE_PROMPT_FOREGROUND = eldritch.cyan;
    GUM_WRITE_CURSOR_FOREGROUND = eldritch.pink;
  };
}
