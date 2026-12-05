{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  oniguruma,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mdref";
  version = "0.5.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "StudentWeis";
    repo = "mdref";
    tag = finalAttrs.version;
    hash = "sha256-Gk28jQJvd5ulCxYwBWW22SHdyySSXJDrEwtnyCV8o6o=";
  };

  cargoHash = "sha256-7VNSg1lIyuF5CMsrIluW3VYnVaZ8ktxBM2uPgUsxX20=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    oniguruma
  ];

  # doCheck = false;
  checkFlags = [
    # reason for disabling test
    "--skip=test_compare_uses_strict_baseline_mode"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast Markdown file reference finding and migration tool, written in Rust";
    homepage = "https://github.com/StudentWeis/mdref";
    changelog = "https://github.com/StudentWeis/mdref/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ abkein ];
    mainProgram = "mdref";
  };
})
