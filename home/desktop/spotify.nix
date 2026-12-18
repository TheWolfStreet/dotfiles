{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    inputs.spicetify-nix.homeManagerModules.default
  ];

  home.activation.spotifyCacheLimit = lib.hm.dag.entryAfter ["writeBoundary"] ''
    prefs="${config.xdg.configHome}/spotify/prefs"
    run mkdir -p "$(dirname "$prefs")"
    run touch "$prefs"
    run ${pkgs.gnused}/bin/sed -i '/^storage\.size=/d' "$prefs"
    run ${pkgs.bash}/bin/sh -c 'echo storage.size=1024 >> "$1"' _ "$prefs"
  '';

  programs.spicetify = let
    spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    enable = true;

    enabledExtensions = with spicePkgs.extensions; [
      adblock
      hidePodcasts
      shuffle
    ];
    enabledCustomApps = with spicePkgs.apps; [
      newReleases
    ];

    theme = spicePkgs.themes.defaultDynamic;
  };
}
