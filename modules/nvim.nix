{
  # TODO: Build nvim config as part of system, or bootstrap an init.lua
  # to clone it.
  parts.nvim = {
    enableIf.tags.basic = true;

    hm = {
      inputs,
      host,
      pkgs,
      lib,
      ...
    }: {
      home.packages = with pkgs; [
        tree-sitter
        nixd
      ];
      # home.sessionPath = ["${config.xdg.dataHome}/bob/nvim-bin"];

      custom.sessionVars = {
        VISUAL = "nvim";
        EDITOR = "nvim";
        MANPAGER = "nvim +Man!";

        # For nixd (see nvim config)
        NVIM_NIX_HOST_NAME = host.name;
        NVIM_NIX_IS_NIXOS = toString host.nixos.enable;
      };

      xdg.configFile."nvim/init.lua".text = let
        configLib = "${
          inputs.nvim-config.packages.${pkgs.stdenv.hostPlatform.system}.config-lib
        }";
      in
        if host.bootstrapNvim
        # lua
        then ''
          local bstrap_dir = vim.fs.joinpath(vim.fn.stdpath("data") --[[@as string]], "bootstrap")

          if not vim.uv.fs_stat(bstrap_dir) then
            local out = vim.system({
              "git",
              "clone",
              "https://github.com/maxdexh/nvim-config.git",
              bstrap_dir,
            }):wait()
            if out.code ~= 0 then
              vim.api.nvim_echo({
                { "Failed to clone bootstrap config\n", "ErrorMsg" },
                { out.stderr or "", "WarningMsg" },
                { "\nPress any key to exit..." },
              }, true, {})
              vim.fn.getchar()
              os.exit(1)
            end
          end

          -- FIXME: Use this instead once possible
          --vim.o.packlockfile = vim.fs.joinpath(bstrap_dir, "nvim-pack-lock.json")
          do
            local config_pack_lock = vim.fs.joinpath(vim.fn.stdpath("config") --[[@as string]], "nvim-pack-lock.json")
            local bstrap_pack_lock = vim.fs.joinpath(bstrap_dir, "nvim-pack-lock.json")

            ---@param err string
            local function notify_err(err)
              vim.defer_fn(function()
                vim.notify(err, vim.log.levels.WARN)
              end, 100)
            end

            local config_pack_lock_real = vim.uv.fs_realpath(config_pack_lock)
            local bstrap_pack_lock_real, err1 = vim.uv.fs_realpath(bstrap_pack_lock)

            if err1 then
              notify_err("Failed to resolve '" .. bstrap_pack_lock .. "'\n" .. err1)
            elseif config_pack_lock_real ~= bstrap_pack_lock_real then
              notify_err("'" .. config_pack_lock .. "'\nshould link to\n'" .. bstrap_pack_lock)
            end
          end

          vim.opt.rtp:prepend(bstrap_dir)
          require("bootstrap.enter").enter_auto_build("${configLib}", bstrap_dir)
        ''
        # lua
        else ''
          vim.opt.rtp:prepend("${inputs.nvim-config}") -- the flake dir contains the lua/ dir
          require("bootstrap.enter").enter_fixed("${configLib}")
        '';

      # FIXME: Use vim.o.packlockfile instead once possible
      xdg.configFile."nvim/nvim-pack-lock.json" = lib.mkIf (!host.bootstrapNvim) {
        source = "${inputs.nvim-config}/nvim-pack-lock.json";
      };
    };
  };
}
