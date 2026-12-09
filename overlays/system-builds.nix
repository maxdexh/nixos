{inputs, ...}: let
  inherit (inputs) self;
in {
  overlays.systemBuilds = final: prev: {
    systemBuilds = builtins.mapAttrs (_: nixosConfig: nixosConfig.config.system.build.tarball) self.nixosConfigurations;
  };
}
