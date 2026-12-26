{ config, ... }:
# self hosted anki sync. no host imports this yet, the dedicated server's hosts/<host>/default.nix will.
# anki sends its login over plain http, so only machines on the tailscale network can reach it
{
  sops.secrets.anki-sync-password = {
    format = "binary";
    sopsFile = ../secrets/anki-sync-password;
  };
  services.anki-sync-server = {
    enable = true;
    address = "0.0.0.0";
    users = [
      {
        username = "timeolord";
        passwordFile = config.sops.secrets.anki-sync-password.path;
      }
    ];
  };
  services.tailscale.enable = true;
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ config.services.anki-sync-server.port ];
}
