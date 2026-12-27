# azoo-key-skkserv/default.nix
# Zenzai によるかな漢字変換 skkserv をインストールし、LaunchAgent として常駐させる。
# 以前は ~/.local/opt/azoo-key-skkserv に手動展開し、手書き plist で登録していたものを置き換える。
{ pkgs, ... }:
let
  azoo-key-skkserv = pkgs.callPackage ./package.nix { };
in
{
  home.packages = [ azoo-key-skkserv ];

  # 手書き plist (net.rkarsnk.azoo-key-skkserv) と同等の設定。
  # ポートは既定の 1178 を使う。
  launchd.agents.azoo-key-skkserv = {
    enable = true;
    config = {
      Label = "net.rkarsnk.azoo-key-skkserv";
      ProgramArguments = [
        "${azoo-key-skkserv}/bin/azoo-key-skkserv"
        "--incoming-charset"
        "EUC-JP"
      ];
      RunAtLoad = true;
      # 異常終了時のみ再起動する
      KeepAlive = {
        SuccessfulExit = false;
      };
      ThrottleInterval = 10;
      StandardOutPath = "/dev/null";
      StandardErrorPath = "/Users/rkarsnk/Library/Logs/azoo-key-skkserv.log";
    };
  };
}
