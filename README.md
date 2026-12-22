# tmux-vpn-status

Tmux plugin that displays current active VPN connections in the tmux status line.

Tested and working on Linux with nmcli (NetworkManager), but it can be adapted to other programs or OS.

### Installation with [Tmux Plugin Manager](https://github.com/tmux-plugins/tpm) (recommended)

Add plugin to the list of TPM plugins in `.tmux.conf`:

    set -g @plugin 'alexandregv/tmux-vpn-status'

Hit `prefix + I` to fetch the plugin and source it.

### Manual Installation

Clone the repo:

    $ git clone https://github.com/alexandregv/tmux-vpn-status $HOME/.tmux/plugins/tmux-vpn-status/

Add this line to the bottom of `.tmux.conf`:

    run-shell $HOME/.tmux/plugins/tmux-vpn-status/tmux-vpn-status.tmux

Reload TMUX environment:

    $ tmux source-file ~/.tmux.conf

### Installation with Nix / [Home Manager](https://github.com/nix-community/home-manager)

Add the flake to your inputs:

```nix
inputs.tmux-vpn-status.url = "github:alexandregv/tmux-vpn-status";
```

Then add the plugin to `programs.tmux.plugins`, and reference its script in your status line:

```nix
{ pkgs, inputs, ... }:
let
  tmux-vpn-status = inputs.tmux-vpn-status.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  programs.tmux = {
    enable = true;
    plugins = [
      {
        plugin = tmux-vpn-status;
        extraConfig = ''
          set -g @vpn-status-text-color 'yellow'
        '';
      }
    ];
    extraConfig = ''
      set -g status-right "... #(${tmux-vpn-status.rtp}) ..."
    '';
  };
}
```

A development shell is available with `nix develop`.

### Configuration

Add `#(/bin/bash $HOME/.tmux/plugins/tmux-vpn-status/tmux-vpn-status.tmux)` string to your existing status-right or status-left tmux option.

    set-option -g status-right "... #(/bin/bash $HOME/.tmux/plugins/tmux-vpn-status/tmux-vpn-status.tmux) ..."

Optionally configure the plugin with:

    set -g @vpn-status-cmd 'your_custom_bash_function'
    set -g @vpn-status-symbol-enable 'true'
    set -g @vpn-status-symbol-color 'yellow'
    set -g @vpn-status-text-color 'yellow'

### Changing the vpn status function

If you need to change the VPN status retrieving function, for example to make it work with another network program, export a shell function like so:

```bash
function _tmux_vpn_status_cmd_override() {
  # change the content here, function must print the list on one line
  nmcli -t -f NAME,TYPE con show --active | awk -F: '($2=="vpn"||$2=="wireguard"){print $1}' | tr "\n" , | rev | cut -d, -f2- | rev
}
```

Then add `set -g @vpn-status-cmd '_tmux_vpn_status_cmd_override'` in your `tmux.conf` file.
