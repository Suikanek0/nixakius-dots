
{ config, lib, pkgs, ... }:

{
  specialisation.eac.configuration =
    lib.mkIf (config.eacnix.enable or false) {
      boot.kernelParams = [
        "sysctl.kernel.kexec_load_disabled=1"
      ];
      # Make the EAC binary available in the EAC boot.
      environment.systemPackages = [
        pkgs.easyanticheat_eos
      ];

      # Socket activation.
      systemd.sockets.easyanticheat_eos = {
        description =
          "Easy Anti-Cheat (Epic Online Services) socket";

        documentation = [
          "https://easy.ac"
        ];

        socketConfig.ListenSequentialPacket =
          "@easyanticheat_eos";

        wantedBy = [
          "sockets.target"
        ];

        upheldBy = [
          "sockets.target"
        ];
      };

      # EAC service.
      systemd.services.easyanticheat_eos = {
        description =
          "Easy Anti-Cheat (Epic Online Services)";

        documentation = [
          "https://easy.ac"
        ];

        requires = [
          "easyanticheat_eos.socket"
        ];

        startLimitIntervalSec = 10;
        startLimitBurst = 20;

        environment.EAC_MODE_SERVICE = "1";

        serviceConfig = {
          ExecStart = lib.getExe pkgs.easyanticheat_eos;

          Type = "notify";
          NotifyAccess = "main";
          NonBlocking = true;
          TimeoutStartSec = 10;

          StateDirectory = "easyanticheat_eos";
        };
      };
    };
}

