{config, ...}: let
  cache = config.xdg.cacheHome;
in {
  imports = [
    ./git.nix
    ./lf.nix
    ./agents.nix
  ];

  home.sessionVariables = {
    BUN_INSTALL = "${cache}/bun";
    CARGO_HOME = "${cache}/cargo";
    DOCKER_CONFIG = "${config.xdg.configHome}/docker";
    GRADLE_USER_HOME = "${cache}/gradle";
    NPM_CONFIG_CACHE = "${cache}/npm";
  };
}
