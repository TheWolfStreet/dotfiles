{
  pkgs,
  config,
  theme,
  ...
}: let
  bookmarks = with config.xdg.userDirs; [
    desktop
    download
    documents
    videos
    music
    pictures
    config.xdg.configHome
    "${config.home.homeDirectory}/Software"
    "${config.home.homeDirectory}/Projects"
  ];
in {
  home = {
    activation.nautilusDirectories = config.lib.dag.entryAfter ["writeBoundary"] ''
      run mkdir -p -- ${pkgs.lib.escapeShellArgs bookmarks}
      run mkdir -p -m 0700 -- "$HOME/.gvfs"
    '';

    packages = with pkgs; [
      font-awesome
      nerd-fonts.symbols-only
      theme.monospaceFont.package
      noto-fonts-cjk-serif
      noto-fonts-cjk-sans
    ];
    pointerCursor =
      theme.cursor
      // {
        enable = true;
        gtk.enable = true;
      };
  };

  fonts.fontconfig = {
    enable = true;
    configFile.sf-pro.text = ''
      <fontconfig>
        <alias>
          <family>SFProDisplay Nerd Font</family>
          <prefer><family>SF Pro Display</family><family>Symbols Nerd Font</family></prefer>
        </alias>
        <alias>
          <family>SF Pro Display Nerd Font</family>
          <prefer><family>SF Pro Display</family><family>Symbols Nerd Font</family></prefer>
        </alias>
        <alias>
          <family>SF Pro Display</family>
          <prefer><family>SF Pro Display</family><family>Symbols Nerd Font</family></prefer>
        </alias>
      </fontconfig>
    '';
  };

  gtk = {
    inherit (theme) font;
    iconTheme = theme.icon;
    cursorTheme = theme.cursor;
    theme = theme.gtk;
    gtk4.theme = null;
    enable = true;
    gtk3.bookmarks = map (dir: "file://${dir}" + pkgs.lib.optionalString (dir == config.xdg.configHome) " Config") bookmarks;
  };

  xdg.configFile."gtk-3.0/settings.ini".force = true;

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  xdg.dataFile."flatpak/overrides/global".text = let
    dirs = [
      "/nix/store:ro"
      "/run/current-system/sw/share/X11/fonts:ro"
      "xdg-config/gtk-3.0:ro"
      "xdg-config/gtk-4.0:ro"
      "xdg-config/fontconfig:ro"
      "${config.xdg.dataHome}/icons:ro"
    ];
  in ''
    [Context]
    filesystems=${builtins.concatStringsSep ";" dirs}
  '';
}
