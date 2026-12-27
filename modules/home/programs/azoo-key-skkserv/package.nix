# azoo-key-skkserv/package.nix
# Zenzai によるかな漢字変換を提供する skkserv (CLI 版) のプリビルドバイナリをパッケージ化する。
# https://github.com/gitusp/azoo-key-skkserv
{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  makeWrapper,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "azoo-key-skkserv";
  version = "0.4.0";

  # fetchzip は展開後のハッシュになるため、配布 zip そのもののハッシュで固定する。
  src = fetchurl {
    url = "https://github.com/gitusp/azoo-key-skkserv/releases/download/v${finalAttrs.version}/arm64-apple-macosx-${finalAttrs.version}.zip";
    sha256 = "76dd48cedca6f4fca79cf6c16e647b3e43fc084f668e2cc622cecf31a4e9e20a";
  };

  nativeBuildInputs = [
    unzip
    makeWrapper
  ];

  # zip は arm64-apple-macosx/release/ 配下に実行ファイルと .bundle 群を含む。
  sourceRoot = "arm64-apple-macosx/release";

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # 実行ファイルはリソース (.bundle) を自身と同じディレクトリから探すため、
    # release の中身を一式 libexec 配下に隣同士で配置する。
    mkdir -p $out/libexec/azoo-key-skkserv $out/bin
    cp -R . $out/libexec/azoo-key-skkserv/
    chmod +x $out/libexec/azoo-key-skkserv/azoo-key-skkserv

    # $out/bin からは libexec 側の実体を exec するラッパーを置く。
    # (シンボリックリンクだと実行パスの解決次第で .bundle を見失う可能性があるため)
    makeWrapper $out/libexec/azoo-key-skkserv/azoo-key-skkserv $out/bin/azoo-key-skkserv

    runHook postInstall
  '';

  # プリビルドかつ署名済みの Mach-O バイナリなので strip しない
  # (strip するとコード署名が壊れ、Apple Silicon では起動できなくなる)。
  # それ以外の fixup (patchShebangs 等) はバイナリ本体を書き換えないため有効のままにする。
  # もし Mac 側で起動時に署名エラーが出る場合は dontFixup = true; を検討する。
  dontStrip = true;

  meta = {
    description = "Zenzai によるかな漢字変換を提供する skkserv (AzooKeyKanaKanjiConverter ベース)";
    homepage = "https://github.com/gitusp/azoo-key-skkserv";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
    mainProgram = "azoo-key-skkserv";
  };
})
