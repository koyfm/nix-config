{
  flake = {
    modules.nixos.audio = {
      config = {
        security.rtkit.enable = true;

        services = {
          pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
          };
          pulseaudio.enable = false;
        };
      };
    };
    modules.homeManager.audio =
      { pkgs, ... }:
      {
        config = {
          home.packages = with pkgs; [
            qpwgraph
          ];

          services.easyeffects.enable = true;
        };
      };
  };
}
