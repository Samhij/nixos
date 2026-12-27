{...}: {
  nixpkgs.overlays = [
    (_final: _prev: {
      fluxer-bin = _final.callPackage ../pkgs/fluxer-bin/package.nix {};
    })
  ];
}
