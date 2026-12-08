{ config, inputs, ... }:
{
  flake =
    let
      mkSystem =
        system: entrypoint:
        inputs.nixpkgs.lib.nixosSystem {
          system = system;
          modules = [
            config.flake.modules.nixos.imports
            entrypoint
          ];
          specialArgs = {
            inherit inputs;
          };
        };
      mkRaspberrypi =
        system: entrypoint:
        inputs.nixos-raspberrypi.lib.nixosSystem {
          system = system;
          modules = [
            config.flake.modules.nixos.imports
            entrypoint
          ];
          specialArgs = {
            inherit inputs;
          };
        };
    in
    {
      nixosConfigurations = {
        aquarius = mkSystem "x86_64-linux" config.flake.modules.nixos."hosts/aquarius";
        wsl = mkSystem "x86_64-linux" config.flake.modules.nixos."hosts/wsl";
        centaurus = mkSystem "x86_64-linux" config.flake.modules.nixos."hosts/centaurus";
        cygnus = mkSystem "x86_64-linux" config.flake.modules.nixos."hosts/cygnus";
        pavo = mkSystem "x86_64-linux" config.flake.modules.nixos."hosts/pavo";
        pyxis = mkRaspberrypi "aarch64-linux" config.flake.modules.nixos."hosts/pyxis";
        equuleus = mkRaspberrypi "aarch64-linux" config.flake.modules.nixos."hosts/equuleus";
      };

      packages.aarch64-linux.equuleus-sd-image =
        (config.flake.nixosConfigurations.equuleus.extendModules {
          modules = [
            inputs.nixos-raspberrypi.nixosModules.sd-image
            {
              boot.supportedFilesystems = inputs.nixpkgs.lib.mkForce [
                "ext4"
                "vfat"
              ];
            }
          ];
        }).config.system.build.sdImage;
    };

  perSystem = {
    topology.modules = [ { nixosConfigurations = config.flake.nixosConfigurations; } ];
  };
}
