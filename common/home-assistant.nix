{ vars, ... }:
{

  services.home-assistant = {
    enable = true;
    extraComponents = [ "kodi" "tplink" ];
    config = {
      homeassistant = {
        name = "Home";
        time_zone = "Europe/London";
        unit_system = "metric";
        longitude = vars.user.longitude;
        latitude = vars.user.latitude;
      };
      http = { use_x_forwarded_for = true; trusted_proxies = [ "127.0.0.1" ]; };
      default_config = {};

      "automation nixos" = [
        {
          alias = "Plug weekday schedule";
          id = "plug_weekday_schedule";
          triggers = [
            { trigger = "time"; at = "21:45:00"; weekday = [ "mon" "tue" "wed" "thu" "fri" ]; id = "turn_on"; }
            { trigger = "time"; at = "22:30:00"; weekday = [ "mon" "tue" "wed" "thu" "fri" ]; id = "turn_off"; }
          ];
          actions = [
            {
              choose = [
                {
                  conditions = [ { condition = "trigger"; id = "turn_on"; } ];
                  sequence = [ { action = "switch.turn_on"; target.entity_id = "switch.leccy_bee"; } ];
                }
              ];
              default = [ { action = "switch.turn_off"; target.entity_id = "switch.leccy_bee"; } ];
            }
          ];
          mode = "single";
        }
      ];
    };
  };
}
