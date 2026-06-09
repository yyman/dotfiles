{ lib, pkgs, local, ... }:

let
  dotfiles = ../dotfiles;
  vscodeSettingsPath = "Library/Application Support/Code/User/settings.json";
  vscodeBinary = "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code";
in
{
  home.username = local.username;
  home.homeDirectory = "/Users/${local.username}";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    git
    ripgrep
    fd
  ];

  programs.home-manager.enable = true;

  programs.zsh = {
    enable = true;
    initContent = lib.mkAfter (builtins.readFile "${dotfiles}/zshrc");
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.mise = {
    enable = true;
    enableZshIntegration = true;
  };

  home.file = {
    ".vimrc".source = "${dotfiles}/vimrc";
    ".gitconfig".source = "${dotfiles}/gitconfig";
    ".gitconfig.local".text = lib.generators.toGitINI {
      user = {
        name = local.gitName;
        email = local.gitEmail;
      };
    };
    "Library/Application Support/com.mitchellh.ghostty/config".source = "${dotfiles}/ghostty/config";
    "${vscodeSettingsPath}".source = "${dotfiles}/vscode/settings.json";
  };

  home.activation = {
    createScreenshotDirectory = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      mkdir -p "$HOME/Pictures/Screenshots"
    '';

    installVSCodeExtensions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -x "${vscodeBinary}" ]; then
        "${vscodeBinary}" --install-extension oderwat.indent-rainbow >/dev/null
        "${vscodeBinary}" --install-extension pkief.material-icon-theme >/dev/null
      else
        echo "VS Code is not installed; skipping extension installation." >&2
      fi
    '';
  };

  home.sessionVariables.EDITOR = "vim";
}
