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
        {
          alias = "Stairs lights schedule";
          id = "stairs_lights_schedule";
          triggers = [
            { trigger = "time"; at = "07:00:00"; id = "turn_on"; }
            { trigger = "time"; at = "09:00:00"; id = "turn_off"; }
            { trigger = "sun"; event = "sunset"; id = "turn_on"; offset = "-00:15:00"; }
            { trigger = "time"; at = "22:30:00"; id = "turn_off"; }
          ];
          actions = [
            {
              choose = [
                {
                  conditions = [ { condition = "trigger"; id = "turn_on"; } ];
                  sequence = [ { action = "switch.turn_on"; target.entity_id = "switch.stairs_lights"; } ];
                }
              ];
              default = [ { action = "switch.turn_off"; target.entity_id = "switch.stairs_lights"; } ];
            }
          ];
          mode = "single";
        }
      ];


      input_select.leccy_bee_sleep_duration = {
        name = "Leccy Bee sleep timer"; icon = "mdi:timer-outline";
        options = [ "15" "20" "25" "30" "45" "60" ]; initial = "30";
      };

      "script nixos".leccy_bee_sleep_timer = {
      alias = "Leccy Bee sleep timer";
      icon = "mdi:power-sleep";
      mode = "restart";
      sequence = [
      { action = "switch.turn_on"; target.entity_id = "switch.leccy_bee"; }
      { delay.minutes = "{{ states('input_select.leccy_bee_sleep_duration') | int(30) }}"; }
      { action = "switch.turn_off"; target.entity_id = "switch.leccy_bee"; }
      ];
      };

      };


      lovelaceConfig = {
      title = "Home";

      views = [
      {
      title = "Overview";
      path = "overview";
      strategy = {
      type = "original-states";
      };
      }
      {
      title = "Bedroom";
      path = "bedroom";
      icon = "mdi:bed";

      cards = [
      {
      type = "entities";
      title = "Sleep timer";
      entities = [
      {
      entity = "input_select.leccy_bee_sleep_duration";
      name = "Duration";
      }
      ];
      }

      {
      type = "button";
      name = "Start sleep timer";
      icon = "mdi:power-sleep";
      show_state = false;

      tap_action = { action = "perform-action"; perform_action = "script.turn_on";     target.entity_id = "script.leccy_bee_sleep_timer";
      };
      }
      ];
      }
      ];
      };

      };
      }
