{ local, ... }:

{
  # Determinate Nix manages the Nix installation and daemon.
  nix.enable = false;

  programs.zsh.enable = true;

  users.users.${local.username}.home = "/Users/${local.username}";
  system.primaryUser = local.username;

  system.defaults = {
    NSGlobalDomain = {
      AppleShowAllExtensions = true;
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
    };

    finder.AppleShowAllFiles = true;

    dock = {
      autohide = true;
      show-recents = false;
      persistent-apps = [
        "/System/Library/CoreServices/Finder.app"
        "/Applications/Google Chrome.app"
        "/Applications/Ghostty.app"
        "/Applications/Visual Studio Code.app"
      ];
    };

    screencapture.location = "/Users/${local.username}/Pictures/Screenshots";
  };

  system.stateVersion = 7;
}
