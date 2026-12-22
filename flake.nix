{
  description = "Tmux plugin that displays current active VPN connections in the tmux status line";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs, ... }:
    let
      forAllSystems = f: nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (system: f (import nixpkgs { inherit system; }));

      mkPlugin = pkgs: pkgs.tmuxPlugins.mkTmuxPlugin {
        pluginName = "tmux-vpn-status";
        rtpFilePath = "tmux-vpn-status.tmux";
        version = self.shortRev or self.dirtyShortRev or "dev";
        src = pkgs.lib.fileset.toSource {
          root = ./.;
          fileset = pkgs.lib.fileset.unions [ ./tmux-vpn-status.tmux ./LICENSE ./README.md ];
        };

        buildInputs = [ pkgs.bash ];

        postInstall = ''
          patchShebangs $target/tmux-vpn-status.tmux
        '';

        meta = with pkgs.lib; {
          description = "Displays current active VPN connections in the tmux status line";
          homepage = "https://github.com/alexandregv/tmux-vpn-status";
          license = licenses.mit;
          platforms = platforms.unix;
        };
      };
    in
    {
      packages = forAllSystems (pkgs: rec {
        tmux-vpn-status = mkPlugin pkgs;
        default = tmux-vpn-status;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            bash
            bash-language-server
            shellcheck
            shfmt
            tmux
            tree-sitter
            tree-sitter-grammars.tree-sitter-bash
          ];
        };
      });
    };
}
