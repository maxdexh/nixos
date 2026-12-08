{
  parts.fish = {
    enableIf.tags.cli = true;

    hm = {
      config,
      lib,
      pkgs,
      host,
      ...
    }: {
      programs.fish = {
        enable = true;
        interactiveShellInit = /*fish*/ ''
          set fish_greeting
          for mode in (bind -L)
            bind -M $mode ctrl-l 'clear && printf "\\e[3J"' repaint;
          end
          set -q NVIM && fish_default_key_bindings || fish_vi_key_bindings
        '';
        shellAliases = {
          mkcd = "mkdir $argv && cd";
          uvenv = "source ./.venv/bin/activate.fish";
        };
        shellAbbrs =
          {
            py = "uv run python3";
            pypy = "uv run --python=pypy python3";

            mv = "mv -i";
            cp = "cp -i";

            g = "git";
          }
          // (
            lib.concatMapAttrs (alias: command: {
              "g${alias}" =
                if lib.hasPrefix "!" command
                then lib.removePrefix "!" command
                else "git ${command}";
            })
            # TODO: Remove most of the git aliases and only use the abbrs;
            # add aliases with spelled-out `git`
            config.programs.git.settings.alias
          )
          // (
            let
              repeat = n: s: lib.concatStrings (lib.replicate n s);
              genCommands = lib.genList (n: {
                name = repeat (n + 2) ".";
                value = "cd " + repeat (n + 1) "../";
              });
            in
              lib.listToAttrs (genCommands 4)
          );

        functions = {
          fish_prompt = /*fish*/ ''
            set -l last_status $status; set -l last_pipestatus $pipestatus

            set -l login "$(set_color normal)$(prompt_login)"
            set -l pwd "$(type -q fish_is_root_user && fish_is_root_user && set_color $fish_color_cwd_root || set_color $fish_color_cwd || set_color green)$(prompt_pwd)"
            set -l pipe "$(set_color $fish_color_status || set_color red)$(test "$last_status" -eq 0 || echo " [$(string join '|' -- $last_pipestatus)]")"
            set -l vcs "$(set_color normal)$(type -q fish_vcs_prompt && fish_vcs_prompt)" # Includes leading space
            set -l suffix "$(set_color normal)$(type -q fish_is_root_user && fish_is_root_user && echo '#' || echo '>')"

            echo -n "$login:$pwd$pipe$vcs"\n"$suffix "
          '';
          fish_right_prompt = /*fish*/ ''
            set_color normal
            set -l duration (test $CMD_DURATION -gt 100 && echo (math $CMD_DURATION / 1000)s)
            set -l venv (set -q VIRTUAL_ENV && string replace -r '.*/' "" -- "$VIRTUAL_ENV")
            set -l time "$(set_color brgrey)$(date '+%R')$(set_color normal)"
            string join -n " " -- $venv $duration $time
          '';
          show_args = "set --show argv";

          # __fish_list_current_token, but `ls` replaced with `eza`
          __fish_list_current_token = /*fish*/ ''
            set -l val "$(commandline -t | string replace -r '^~' "$HOME")"
            set -l cmd

            if test -d $val
                set cmd eza $val
            else
                set -l dir "$(dirname -- $val)"
                if test $dir != . -a -d $dir
                    set cmd eza $dir
                else
                    set cmd eza
                end
            end

            __fish_echo $cmd
          '';
        };

        plugins = [
          {
            name = "tide";
            src = pkgs.fishPlugins.tide.src;
          }
          {
            name = "autopair";
            src = pkgs.fishPlugins.autopair.src;
          }
        ];
      };

      xdg.configFile."fish/themes/fish-old.theme".source =
        host.mkNixConfigSymlink ./fish-old.theme;
    };
  };
}
