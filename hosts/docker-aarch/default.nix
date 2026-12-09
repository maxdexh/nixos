{...}: {
  hosts.docker-aarch = {
    users.max = {
      nixos.user = {
        isNormalUser = true;
        initialPassword = "";
      };
    };

    nixos.enable = true;
    nixos.module = {modulesPath, ...}: {
      imports = [
        (modulesPath + "/virtualisation/docker-image.nix")
      ];
      boot.isContainer = true;
    };
    system = "aarch64-linux";

    tags = {
      basic = true;
      systemd = false;
      cli = true;
      nixos = true;

      fullDesktop = false;
      qwertyPatch = false;
      laptop = false;
      personal = false;
    };
  };
}
