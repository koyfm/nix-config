{ config, ... }:
let
  nixosModules = with config.flake.modules.nixos; [
    sops
    ssh
  ];
in
{
  flake.modules.nixos."hosts/equuleus" =
    {
      config,
      nixos-raspberrypi,
      ...
    }:
    {
      imports =
        nixosModules
        ++ (with nixos-raspberrypi.nixosModules; [
          raspberry-pi-02.base
          usb-gadget-ethernet
        ])
        ++ [
          ./_hardware.nix
        ];

      system.stateVersion = "25.11";

      zramSwap.enable = true;

      documentation = {
        enable = false;
        man.enable = false;
        nixos.enable = false;
      };

      sops.secrets = {
        "koi-passwd".neededForUsers = true;
        "wifi-env" = { };
      };

      networking = {
        hostName = "equuleus";
        networkmanager = {
          enable = true;
          wifi.powersave = false;
          ensureProfiles = {
            environmentFiles = [ config.sops.secrets."wifi-env".path ];
            profiles.wifi = {
              connection = {
                id = "wifi";
                type = "wifi";
                autoconnect = true;
              };
              wifi = {
                mode = "infrastructure";
                ssid = "$WIFI_SSID";
              };
              wifi-security = {
                key-mgmt = "wpa-psk";
                psk = "$WIFI_PSK";
              };
              ipv4.method = "auto";
              ipv6.method = "auto";
            };
          };
        };
      };

      time.timeZone = "Asia/Jerusalem";

      i18n.defaultLocale = "en_US.UTF-8";

      nix.settings.trusted-users = [ "koi" ];

      users.users.koi = {
        isNormalUser = true;
        hashedPasswordFile = config.sops.secrets."koi-passwd".path;
        extraGroups = [
          "wheel"
          "networkmanager"
        ];
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINaEhihITQ0cBCoXKbiHoeRoyAW22l9bIPLn97PLeMwm koi@centaurus"
        ];
      };

      services = {
        udev.extraRules = ''
          # Ignore partitions with "Required Partition" GPT partition attribute
          ENV{ID_PART_ENTRY_SCHEME}=="gpt", \
            ENV{ID_PART_ENTRY_FLAGS}=="0x1", \
            ENV{UDISKS_IGNORE}="1"
        '';
      };
    };
}
