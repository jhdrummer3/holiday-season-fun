# Holiday Season Fun for Sona and other Linux systems, packaged with Nix.
# Uses the ready-built Linux version (HolidaySeasonFun-Linux.tar.gz, made with
# "nvgt -c -plinux holiday_fun.nvgt"), and gives it the libraries it needs.
# Speech goes to the running screen reader: Linda answers the Orca speak
# service the program uses, and so does Orca. With no screen reader running,
# it speaks through speech-dispatcher.
# Also installs holiday-season-fun-reminders, which rings reminders while Holiday
# Fun is closed (install-local.sh runs it once a minute with a user timer).
{ lib, stdenv, fetchurl, makeWrapper, python3, bundle ? null
, dbus, libarchive, libx11, libxext, libxcursor, libxi, libxrandr, libxfixes
, libxscrnsaver, libxrender, libxinerama, libxkbcommon, wayland, libGL
, libpulseaudio, alsa-lib, pipewire, speechd-minimal, udev, libdecor }:

let
  version = "1.0.1";
  libs = [ dbus.lib libarchive.lib libx11 libxext libxcursor libxi libxrandr
    libxfixes libxscrnsaver libxrender libxinerama libxkbcommon wayland libGL
    libpulseaudio alsa-lib pipewire speechd-minimal udev.out libdecor ];
in stdenv.mkDerivation {
  pname = "holiday-season-fun";
  inherit version;
  src = if bundle != null then bundle else fetchurl {
    url = "https://github.com/sona-groop/holiday-season-fun/releases/download/v${version}/HolidaySeasonFun-Linux.tar.gz";
    hash = "sha256-v1WA7bd+st9OK11lJm3cRsUqeQf0tWCi03B7eDfzmTY=";
  };
  sourceRoot = ".";
  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ python3 ];
  # The program keeps its script at the end of the program file: leave it whole.
  dontStrip = true;
  dontPatchELF = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/holiday-season-fun $out/bin $out/share/applications
    cp -r HolidaySeasonFun sounds fonts README.txt $out/share/holiday-season-fun/
    chmod +x $out/share/holiday-season-fun/HolidaySeasonFun
    makeWrapper $out/share/holiday-season-fun/HolidaySeasonFun $out/bin/holiday-season-fun \
      --chdir $out/share/holiday-season-fun \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath libs}
    install -m755 ${../tools/holiday-season-fun-reminders} $out/bin/holiday-season-fun-reminders
    patchShebangs $out/bin/holiday-season-fun-reminders
    install -m644 ${./holiday-season-fun.desktop} $out/share/applications/holiday-season-fun.desktop
    runHook postInstall
  '';
  meta = {
    description = "Talking calendar with reminders, and a game for every holiday";
    homepage = "https://github.com/sona-groop/holiday-season-fun";
    license = lib.licenses.agpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "holiday-season-fun";
  };
}
