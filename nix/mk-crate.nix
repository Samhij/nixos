{pkgs}: {
  pname,
  version,
  hash,
  cargoHash,
  extraNativeBuildInputs ? [],
  extraBuildInputs ? [],
}:
pkgs.rustPlatform.buildRustPackage {
  inherit pname version cargoHash;

  src = pkgs.fetchCrate {
    inherit pname version hash;
  };

  nativeBuildInputs = extraNativeBuildInputs;
  buildInputs = extraBuildInputs;
}
