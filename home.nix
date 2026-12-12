{
  pkgs,
  username,
  stateVersion,
  flakePath,
  ...
}:

{
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = stateVersion;
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    # Development tools
    pnpm
    uv
    git
    zellij

    # Networking and Kubernetes tools
    socat
    whois
    bgpq4
    talosctl
    kubectl
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" ];
    };

    shellAliases = {
      rebuild = "sudo nixos-rebuild switch --flake ${flakePath}";
      v = "nvim";
    };

    # Skip auto-starting zellij inside non-interactive shells or VS Code integrated terminals
    initContent = ''
      if [[ -o interactive && -z "$VSCODE_IPC_HOOK_CLI" ]]; then
        eval "$(zellij setup --generate-auto-start zsh)"
      fi
    '';
  };

  programs.zellij.enable = true;

  programs.git = {
    enable = true;
    settings = {
      safe.directory = flakePath;
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    # Mason is disabled in nvim/lua/plugins/disabled.lua, so LSPs and build tools are provided via Nix
    extraPackages = with pkgs; [
      gcc
      fd
      ripgrep
      bash-language-server
      vim-language-server
      pyright
    ];

    plugins = with pkgs.vimPlugins; [
      vim-nix
    ];
  };

  xdg.configFile."nvim".source = ./nvim;
}
