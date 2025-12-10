{
  description = "moonlight-android";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = { self, nixpkgs, ... }: let

    system = "x86_64-linux";

    importPkgs = pkgs: import pkgs {
      inherit system;
      config = {
        allowUnfree = true;
        android_sdk.accept_license = true;
      };
    };

    pkgs = importPkgs nixpkgs;

  in rec {

    inherit pkgs;

#    packages.${system} = rec {
#      moonlight-android = pkgs.callPackage ./default.nix { flake = self; };
#      default = moonlight-android;
#    };
#
    devShells.${system}.default = import ./shell.nix {
      inherit pkgs;
#      packages = packages.${system};
    };
  };
}
