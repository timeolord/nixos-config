{ pkgs, userName, ... }:
{
  # this host stands alone, the shared layers carry personal settings and secrets
  imports = [ ./xfce-desktop.nix ];

  networking.hostName = userName;
  networking.networkmanager.enable = true;

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "zh_CN.UTF-8";
  i18n.extraLocales = [ "en_CA.UTF-8/UTF-8" ];

  # starts in pinyin like windows does, left shift or control space switches to english
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      qt6Packages.fcitx5-chinese-addons
      fcitx5-gtk
    ];
    fcitx5.settings = {
      inputMethod = {
        GroupOrder."0" = "Default";
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us";
          DefaultIM = "pinyin";
        };
        "Groups/0/Items/0".Name = "keyboard-us";
        "Groups/0/Items/1".Name = "pinyin";
      };
      # stops the login prompt about online pinyin, which would send what they type to a web service
      addons.pinyin.globalSection = {
        FirstRun = "False";
        CloudPinyinEnabled = "False";
      };
      globalOptions.Behavior = {
        ActiveByDefault = "True";
        ShareInputState = "All";
      };
    };
  };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  # the password is set by hand during the install, the repo is public
  users.users.${userName} = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  programs.firefox = {
    enable = true;
    languagePacks = [ "zh-CN" ];
    policies = {
      RequestedLocales = [ "zh-CN" ];
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DontCheckDefaultBrowser = true;
      OverrideFirstRunPage = "";
      GenerativeAI = {
        Enabled = false;
        Locked = true;
      };
      # pages without ads load much faster on old hardware. it updates itself
      ExtensionSettings."uBlock0@raymondhill.net" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
      };
    };
  };

  # firefox does not claim pdf files by itself
  xdg.mime.defaultApplications."application/pdf" = "firefox.desktop";

  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [
    git
    qbittorrent
    vlc
  ];

  # compressed swap in memory instead of on the slow disk
  zramSwap.enable = true;

  # leave out manuals, screen reader voices and big logs
  documentation.enable = false;
  services.speechd.enable = false;
  services.journald.settings.Journal.SystemMaxUse = "100M";
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };

  # starter settings, only copied when an app has none yet, so later changes stick.
  # they skip the first start notices, and reserving the whole file keeps torrents in one piece
  systemd.tmpfiles.settings.starter-settings =
    let
      owner = {
        user = userName;
        group = "users";
      };
      folder.d = owner // { mode = "0700"; };
      starter_file = name: text: { C = owner // { mode = "0600"; argument = "${pkgs.writeText name text}"; }; };
    in
    {
      "/home/${userName}/.config" = folder;
      "/home/${userName}/.config/qBittorrent" = folder;
      "/home/${userName}/.config/vlc" = folder;
      "/home/${userName}/.config/gtk-3.0" = folder;
      "/home/${userName}/.config/qBittorrent/qBittorrent.conf" = starter_file "qBittorrent.conf" ''
        [BitTorrent]
        Session\Preallocation=true

        [LegalNotice]
        Accepted=true
      '';
      "/home/${userName}/.config/vlc/vlcrc" = starter_file "vlcrc" ''
        [qt]
        qt-privacy-ask=0
      '';
      # room around the battery percentage, the taskbar puts it right against its icon
      "/home/${userName}/.config/gtk-3.0/gtk.css" = starter_file "gtk.css" ''
        #xfce4-power-manager-plugin label { margin: 0 6px; }
      '';
    };

  # torrents write in random order, which fragments btrfs files unless copy on write is off.
  # the folder is the downloads folder under its chinese name
  systemd.tmpfiles.rules = [
    "d /home/${userName}/下载 0755 ${userName} users -"
    "h /home/${userName}/下载 - - - - +C"
  ];

  system.stateVersion = "26.05";
}
