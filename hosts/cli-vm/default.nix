{lib, ...}: let
  system-vm = system: {
    inherit system;

    users.max = {
      nixos.user = {
        isNormalUser = true;
        extraGroups = lib.mkForce []; # no wheel
        initialPassword = "a";
      };
    };

    nixos.enable = true;

    nixos.module.imports = [
      ({config, ...}: {
        options.virtualisation.vmAllVariants = lib.mkOption {
          type = lib.types.deferredModule;
        };

        config.virtualisation = {
          vmVariantWithBootLoader = config.virtualisation.vmAllVariants;
          vmVariant = config.virtualisation.vmAllVariants;
        };
      })
      # qemu
      {
        services.qemuGuest.enable = true;

        virtualisation.vmAllVariants.virtualisation = {
          cores = 6;
          memorySize = 12 * 1024;
        };

        virtualisation.vmVariantWithBootLoader = {
          boot.loader.timeout = 0;
          boot.growPartition = true;

          virtualisation = {
            # don't share /nix/store
            useBootLoader = true;
            mountHostNixStore = false; # (implied)

            fileSystems."/".autoResize = true;

            diskSize = 50 * 1024;
          };
        };

        virtualisation.vmVariant = {
          virtualisation = {
            diskSize = 20 * 1024;
          };
        };
      }
      # console
      ({pkgs, ...}: {
        environment.systemPackages = [pkgs.kitty.terminfo]; # To make TERM=xterm-kitty work
        environment.variables.TERM = "xterm-kitty"; # FIXME: Try to auto pass this from host

        virtualisation.vmVariantWithBootLoader = {
          boot.kernelParams = [
            "console=hvc0"
          ];
        };

        virtualisation.vmAllVariants.virtualisation = {
          graphics = false;
          qemu = {
            consoles = ["hvc0"];
            options = [
              "-sandbox"
              "on,elevateprivileges=deny"
              "-no-user-config"

              # Disable the default serial console and QEMU monitor on stdio.
              "-serial"
              "none"
              "-monitor"
              "none"

              # Use a virtio console connected directly to the terminal.
              "-device"
              "virtio-serial"
              "-chardev"
              "stdio,id=console,signal=off"
              "-device"
              "virtconsole,chardev=console"
            ];
          };
        };
      })
      # ssh
      {
        virtualisation.vmAllVariants.virtualisation.forwardPorts = [
          {
            from = "host";
            host.port = 8888;
            guest.port = 22;
          }
        ];

        services.openssh = {
          enable = true;
          settings = {
            PasswordAuthentication = true;
            PermitRootLogin = "no";
            AllowUsers = ["max"];
          };
        };
      }
      # security
      {
        security.sudo.enable = false;
        security.sudo-rs.enable = false;
        users.users.root.hashedPassword = "!";

        # allow poweroff
        security.polkit.enable = true;
        security.polkit.extraConfig = ''
          polkit.addRule(function(action, subject) {
            if (
              action.id == "org.freedesktop.login1.power-off"
            ) {
              return polkit.Result.YES;
            }
          });
        '';
      }
    ];

    tags = {
      basic = true;
      systemd = true;
      cli = true;
      nixos = true;

      fullDesktop = false;
      qwertyPatch = false;
      laptop = false;
      personal = false;
    };
  };
in {
  hosts.cli-vm = system-vm "x86_64-linux";
  hosts.cli-vm-aarch = system-vm "aarch64-linux";
}
