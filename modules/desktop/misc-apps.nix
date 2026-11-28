{
  parts.misc-desktop-apps = {
    enableIf.tags.fullDesktop = true;

    nixos = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [openvpn gnumake];

      programs.steam.enable = true;
    };

    hm = {
      pkgs,
      unstable,
      ...
    }: {
      home.packages = with pkgs; [
        vlc

        unstable.brave-origin
        discord

        libreoffice
        zulip
      ];

      programs.thunderbird = {
        enable = true;
        languagePacks = ["en-US" "de"];
      };
      programs.obs-studio.enable = true;
    };
  };
}
