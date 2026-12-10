with import <nixpkgs> { };
let
  pins = import ./npins;
  hm = import pins.home-manager {};
  unstable = import pins.unstable { };
in
mkShell {
  nativeBuildInputs = [ 
    hm.home-manager
  ];

  buildInputs = [
    unstable.npins
  ];
}
