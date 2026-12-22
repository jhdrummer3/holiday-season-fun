# nix-build: builds Holiday Season Fun for Linux from HolidaySeasonFun-Linux.tar.gz
# in this folder if it is here, otherwise from the GitHub release.
{ pkgs ? import <nixpkgs> {} }:
let local = ./HolidaySeasonFun-Linux.tar.gz;
in pkgs.callPackage ./sona/package.nix {
  bundle = if builtins.pathExists local then local else null;
}
