{...}: let
  forSystem = system: {
    inherit system;
    users.max = {};

    nixos.enable = false;

    tags = {
      basic = true;
      systemd = false;
      cli = true;
      nixos = false;

      fullDesktop = false;
      qwertyPatch = false;
      laptop = false;
      personal = false;
    };
  };
in {
  hosts.docker-nix = forSystem "x86_64-linux";
  hosts.docker-nix-aarch = forSystem "aarch64-linux";
}
