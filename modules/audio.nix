{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    easyeffects
    rnnoise-plugin   # the noise-suppression effect EasyEffects loads
    qpwgraph         # optional: see the PipeWire graph
    android-mic      # Use your Android phone as a microphone for your PC
    pulseaudio       # provides pactl, used to create the null sink below
  ];

  # Create a dedicated null sink for android-mic. The phone mic shows up in
  # apps as the sink's monitor source ("Monitor of AndroidMic").
  # Note: module-virtual-source was removed — pipewire-pulse does not pass the
  # master relation to WirePlumber, which then links the virtual source's
  # capture side to the default capture device (internal mic) instead.
  # Descriptions with spaces don't survive pipewire-pulse's module arg parsing.
  systemd.user.services.androidmic-source = {
    description = "AndroidMic null sink (phone mic input via its monitor)";
    after = [ "pipewire-pulse.service" ];
    wants = [ "pipewire-pulse.service" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "androidmic-source" ''
        # pactl (from pulseaudio) is not in the default systemd user service PATH
        export PATH="${pkgs.pulseaudio}/bin:$PATH"
        # wait for pipewire-pulse to be ready
        for i in $(seq 1 30); do
          pactl info >/dev/null 2>&1 && break
          sleep 1
        done
        pactl list sinks short | grep -q androidmic || \
          pactl load-module module-null-sink sink_name=androidmic sink_properties=device.description="AndroidMic"
      '';
    };
  };

  # Route the android-mic playback stream into the null sink above.
  # The stream otherwise lands on the default sink and is only heard, never
  # exposed as an input.
  services.pipewire.wireplumber.extraConfig."50-androidmic" = {
    "wireplumber.components" = [
      {
        name = "androidmic-routing.lua";
        type = "script/lua";
        provides = "custom.androidmic-routing";
      }
    ];
    "wireplumber.profiles" = {
      main = {
        "custom.androidmic-routing" = "required";
      };
    };
  };

  services.pipewire.wireplumber.extraScripts."androidmic-routing.lua" = ''
    -- Route the android-mic playback stream into the dedicated "androidmic"
    -- null sink, so its monitor can be used as an input source by other apps.
    lutils = require ("linking-utils")
    log = Log.open_topic ("s-androidmic")

    SimpleEventHook {
      name = "androidmic/select-target",
      before = "linking/prepare-link",
      interests = {
        EventInterest {
          Constraint { "event.type", "=", "select-target" },
        },
      },
      execute = function (event)
        local source, om, si, si_props, si_flags, target = lutils:unwrap_select_target_event (event)
        local node_name = si_props ["node.name"] or ""
        local app_name = si_props ["application.name"] or ""
        if node_name == ".android-mic-wrapped" or app_name:match ("android%-mic") then
          for lnkbl in om:iterate { type = "SiLinkable" } do
            local tp = lnkbl.properties
            if tp ["node.name"] == "androidmic"
               and tp ["item.node.direction"] == "input"
               and lutils.canLink (si_props, lnkbl) then
              log:info (si, "routing android-mic stream to null sink 'androidmic'")
              event:set_data ("target", lnkbl)
              return
            end
          end
          log:info (si, "android-mic: null sink 'androidmic' not available, keeping default target")
        end
      end
    }:register ()
  '';
}
