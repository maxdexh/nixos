{
  parts.zellij = {
    enableIf.tags.cli = true;
    hm = {
      lib,
      host,
      ...
    }: {
      programs.zellij = {
        enable = true;
        enableFishIntegration = false;
        enableBashIntegration = false;
        enableZshIntegration = false;
      };
      xdg.configFile."zellij/config.kdl" = lib.mkForce {
        source = host.mkNixConfigSymlink ./config.kdl;
      };
    };
  };
}
