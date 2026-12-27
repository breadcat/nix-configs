{ vars, ... }:

{
  networking.wireguard.interfaces.wg0 = {
    ips = [ "10.13.37.1/24" ];
    listenPort = 51820;
    privateKeyFile = vars.secrets.wireguard;
    peers = [
      { publicKey = vars.wireguard.router; allowedIPs = [ "10.13.37.2/32" "192.168.1.0/24" ]; }
      { publicKey = vars.wireguard.phone; allowedIPs = [ "10.13.37.3/32" ]; }
    ];
  };

  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

  networking = {
    nftables.enable = true;
    firewall = {
      allowedUDPPorts = [ 51820 ];
      extraForwardRules = ''
        iifname "wg0" oifname "wg0" accept
      '';
    };
  };
}
