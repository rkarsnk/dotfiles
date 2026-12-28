{ inputs, ... }:
{
  homebrew = {
    enable = true;
    user = inputs.self.lib.username;
    onActivation = {
      upgrade = true;
      autoUpdate = true;
    };
    global.autoUpdate = true;

    taps = [
         {
	    name = "openai/tools"; 
   	    trusted = true;
	 }
    ];

    brews = [
      "colima"
      "docker"
      "docker-compose"
      "cocot"
      "openai/tools/softnet"
      "openai/tools/tart"
      "ca-certificates"
    ];

    casks = [
      "1password"
      "appcleaner"
      "claude"
      "claude-code@latest"
      "copilot-cli"
      "drawio"
      "etcher"
      "firefox"
      "ghostty"
      "handbrake-app"
      "hhkb-studio"
      "karabiner-elements"
      "macskk"
      "mimestream"
      "moonlight"
      "obsidian"
      "utm"
      "visual-studio-code"
      "vivaldi"
      "xquartz"
      "zed"
      "zoom"
    ];

    # Mac App Store アプリ（mas 経由。事前に App Store へのサインインが必要）
    masApps = {
      "1Password for Safari" = 1569813296;
      "CrystalFetch" = 6454431289;
      "Ghostery AdBlocker for Privacy" = 6504861501;
      "Kindle" = 302584613;
      "LINE" = 539883307;
      "NextDNS" = 1464122853;
      "Slack" = 803453959;
      "Xcode" = 497799835;
    };
  };
}
