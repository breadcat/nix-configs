{ lib }:

rec {
  hm-version = "26.11";
  user = rec {
    fullname = "Peter";
    username = lib.strings.toLower fullname;
    domain = "domain.com";
    email = "${username}@${domain}";
    timezone = "Europe/London";
    locale = "en_GB.UTF-8";
    address = "${addr.number} ${addr.street}\n${addr.town}\n${addr.county}\n${addr.postcode}";
    addr = {
      number = "123";
      street = "Fake Street";
      town = "Faketown";
      county = "North Fakesburg";
      postcode = "AB1 1CD";
    };
    vidya = "Username";
    longitude = 55;
    latitude = -2;
  };
  secrets = {
    sshkey = "ssh-rsa yourpubkeyhere";
    sshport = 2222;
    htpasswd = "htpasswd -nB username";
    vpnusername = "";
    vpnpassword = "";
    todosecret = "";
    pdfpassword = "";
    privatekey = "path/to/private.key";
    cloudflare = "";
    wireguard ="path/to/wireguard.key";
  };
  syncthing = {
    machine1 = "id-number-1";
    machine2 = "id-number-2";
  };
  wireguard = {
    host1 = "key1";
    host2 = "key2";
  };
}
