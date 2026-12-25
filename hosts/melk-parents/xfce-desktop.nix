{ pkgs, userName, ... }:
let
  # system wide defaults for one xfce settings channel
  xfce_channel = name: source: {
    name = "xdg/xfce4/xfconf/xfce-perchannel-xml/${name}.xml";
    value = { inherit source; };
  };
in
{
  services.xserver = {
    enable = true;
    excludePackages = [ pkgs.xterm ];
    displayManager.lightdm.enable = true;
    desktopManager.xfce = {
      enable = true;
      enableScreensaver = false;
    };
  };
  services.displayManager = {
    defaultSession = "xfce";
    autoLogin = {
      enable = true;
      user = userName;
    };
  };

  # without parole vlc is the only video player, so every video opens in it
  environment.xfce.excludePackages = [ pkgs.parole ];
  environment.systemPackages = with pkgs; [
    windows10-icons
    xfce4-whiskermenu-plugin
    # the icon set only knows the file manager and the battery levels by older names
    (runCommand "windows10-icon-aliases" { } ''
      icon_set=${windows10-icons}/share/icons/windows10
      aliases=$out/share/icons/windows10
      mkdir -p $aliases/48x48/apps $aliases/scalable/status
      ln -s $icon_set/48x48/apps/Thunar.png $aliases/48x48/apps/org.xfce.thunar.png
      ln -s $icon_set/scalable/status/battery-full-charged-symbolic.svg $aliases/scalable/status/battery-level-100-charged-symbolic.svg
      for level in 0:empty 10:caution 20:low 30:low 40:good 50:good 60:good 70:good 80:full 90:full 100:full; do
        for suffix in symbolic charging-symbolic; do
          ln -s $icon_set/scalable/status/battery-''${level#*:}-$suffix.svg $aliases/scalable/status/battery-level-''${level%:*}-$suffix.svg
        done
      done
    '')
  ];

  environment.etc = builtins.listToAttrs [
    (xfce_channel "xfce4-panel" ./xfce4-panel.xml)
    (xfce_channel "xfce4-desktop" ./xfce4-desktop.xml)
    (xfce_channel "xfce4-keyboard-shortcuts" ./xfce4-keyboard-shortcuts.xml)
    (xfce_channel "xfce4-power-manager" ./xfce4-power-manager.xml)
    (xfce_channel "xfwm4" ./xfwm4.xml)
    (xfce_channel "xsettings" ./xsettings.xml)
  ];

  services.libinput.touchpad.tapping = true;
}
