{
  lib,
  rustPlatform,
  rust-jemalloc-sys-unprefixed,
  fetchFromGitHub,
  cacert,
  gitMinimal,
  gitUpdater,
  nix-update-script,
  _experimental-update-script-combinators,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "moq-relay";
  version = "0.22.3";

  src = fetchFromGitHub {
    owner = "moq-dev";
    repo = "moq";
    tag = "moq-relay-v${finalAttrs.version}";
    hash = "sha256-RZkxOYkXf9fbvdR0BxyXXL8zElXDXYcA/34KAxYSS6Q=";
  };

  cargoHash = "sha256-i3LYo9nrmKO3hW/Y4hQQj7FjO3bdMMaIyjNZsYFBcNc=";

  cargoBuildFlags = [
    "-p"
    "moq-relay"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;
  buildFeatures = [ "jemalloc" ];

  buildInputs = [ rust-jemalloc-sys-unprefixed ];

  __darwinAllowLocalNetworking = finalAttrs.finalPackage.doCheck;
  nativeCheckInputs = [
    cacert
    gitMinimal
  ];

  # repository_configs_load uses git ls-files to enumerate the relay fixtures.
  preCheck = ''
    git init -q
    git add -f demo/relay packaging test
  '';

  # GitHub releases can lag behind the relay tags. Let nix-update refresh cargoHash.
  passthru.updateScript = _experimental-update-script-combinators.sequence [
    (gitUpdater {
      rev-prefix = "moq-relay-v";
      allowedVersions = "^[0-9]+[.][0-9]+[.][0-9]+$";
    }).command
    (nix-update-script { extraArgs = [ "--version=skip" ]; })
  ];

  meta = {
    description = "Media over QUIC relay for live streaming";
    homepage = "https://doc.moq.dev/bin/relay/";
    changelog = "https://github.com/moq-dev/moq/blob/${finalAttrs.src.tag}/rs/moq-relay/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        mit
        asl20
      ];
    maintainers = [ lib.maintainers.kixelated ];
    mainProgram = "moq-relay";
  };
})
