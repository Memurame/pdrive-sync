# pdrive-sync: Bun/TypeScript-Agent direkt auf Protons Drive-SDK (inoffiziell).
# Version: ./VERSION. Anpassungen am SDK und Build: ./scripts (gemeinsam mit Arch).
#
# Gebaut wird im Quellbaum des offiziellen Proton Drive CLI (ProtonDriveApps/sdk,
# MIT), das nixpkgs bereits als `proton-drive-cli` paketiert – inklusive der
# fest gehashten node_modules. Unser Code (./src) kommt nach cli/src/sync/ und
# nutzt die Initialisierung des CLI (Anmeldung, HTTP, Krypto, Cache) mit:
#   - eigener App-Kennung (x-pm-appversion: external-drive-pdrive_sync@…),
#   - eigenem Datenverzeichnis (~/.cache|.local/share|.local/state/pdrive-sync),
#   - eigenem Schlüsselbund-Eintrag (getrennte Sitzung vom offiziellen CLI).
{ lib
, proton-drive-cli
, inotify-tools
, makeWrapper
, glib
, libsecret
}:

let
  version = lib.fileContents ./VERSION;
in
proton-drive-cli.overrideAttrs (old: {
  pname = "pdrive-sync";
  inherit version;
  # same SDK source as proton-drive-cli; only our version number differs
  __intentionallyOverridingVersion = true;
  # reuse the (binary-cached) node_modules of proton-drive-cli unchanged –
  # taken from the original package so name and hash stay identical
  passthru = old.passthru // { inherit (proton-drive-cli.passthru) nodeModules; };

  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ makeWrapper ];

  # gemeinsame Anpassungen für alle Pakete (Datenverzeichnisse, Schlüsselbund, src/)
  postPatch = (old.postPatch or "") + ''
    bash ${./scripts/patch-sdk.sh} ${./src}
  '';

  buildPhase = ''
    runHook preBuild
    bash ${./scripts/build.sh} ${version}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 release/main $out/bin/pdrive-sync
    runHook postInstall
  '';

  postInstall = ''
    wrapProgram $out/bin/pdrive-sync \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ glib libsecret ]} \
      --suffix PATH : ${lib.makeBinPath [ inotify-tools ]}
  '';

  # versionCheckHook of the base package expects `proton-drive --version`
  doInstallCheck = false;

  meta = old.meta // {
    description = "Two-way sync agent between local folders and Proton Drive (unofficial, uses the Proton Drive SDK)";
    homepage = "https://github.com/Memurame/pdrive-sync-nixos";
    license = lib.licenses.mit;
    mainProgram = "pdrive-sync";
    platforms = lib.platforms.linux;
  };
})
