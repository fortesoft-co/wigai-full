{
  lib,
  stdenv,
  gradle_8,
  jdk21,
  src,
  version,
}:
let
  gradle = gradle_8.override { java = jdk21; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "wigai-full";
  inherit version src;

  nativeBuildInputs = [
    gradle
    jdk21
  ];

  # Nyx derives the version from git history and publishes releases; neither
  # exists in the sandbox, so the version comes from the flake instead.
  postPatch = ''
    echo 'rootProject.name = "wigai"' > settings.gradle.kts
  '';

  # Regenerate after changing dependencies: nix run .#update-deps
  mitmCache = gradle.fetchDeps {
    pkg = finalAttrs.finalPackage;
    data = ./deps.json;
  };

  gradleFlags = [
    "-Pversion=${version}"
    "-Dfile.encoding=utf-8"
  ];
  gradleBuildTask = "bwextension";
  gradleCheckTask = "test";
  doCheck = true;
  __darwinAllowLocalNetworking = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 build/extensions/WigAI.bwextension \
      "$out/share/bitwig-extensions/WigAI.bwextension"
    runHook postInstall
  '';

  meta = {
    description = "Bitwig Studio extension that provides an MCP server for AI agents";
    homepage = "https://github.com/fortesoft-co/wigai-full";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
