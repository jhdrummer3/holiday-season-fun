# Holiday & Seasons Fun for Sona and other Linux systems, packaged with Nix.
# Uses the ready-built Linux version (HolidaySeasonsFun-Linux.tar.gz, made with
# "nvgt -c -plinux holiday_fun.nvgt"), and gives it the libraries it needs.
# Speech goes to the running screen reader: Linda answers the Orca speak
# service the program uses, and so does Orca. With no screen reader running,
# it speaks through speech-dispatcher.
# Also installs holiday-seasons-fun-reminders, which rings reminders while Holiday
# Fun is closed (install-local.sh runs it once a minute with a user timer).
{ lib, stdenv, fetchurl, makeWrapper, python3, bundle ? null
, dbus, libarchive, libx11, libxext, libxcursor, libxi, libxrandr, libxfixes
, libxscrnsaver, libxrender, libxinerama, libxkbcommon, wayland, libGL
, libpulseaudio, alsa-lib, pipewire, speechd-minimal, udev, libdecor }:

let
  version = "1.0.0";
  libs = [ dbus.lib libarchive.lib libx11 libxext libxcursor libxi libxrandr
    libxfixes libxscrnsaver libxrender libxinerama libxkbcommon wayland libGL
    libpulseaudio alsa-lib pipewire speechd-minimal udev.out libdecor ];
in stdenv.mkDerivation {
  pname = "holiday-seasons-fun";
  inherit version;
  src = if bundle != null then bundle else fetchurl {
    url = "https://github.com/sona-groop/holiday-seasons-fun/releases/download/v${version}/HolidaySeasonsFun-Linux.tar.gz";
    hash = "sha256-KGATT023y/6zx606P/+5NNve6WO7XglRNx4xv04rOPQ=";
  };
  sourceRoot = ".";
  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ python3 ];
  # The program keeps its script at the end of the program file: leave it whole.
  dontStrip = true;
  dontPatchELF = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/holiday-seasons-fun $out/bin $out/share/applications
    cp -r HolidaySeasonsFun sounds fonts README.txt $out/share/holiday-seasons-fun/
    chmod +x $out/share/holiday-seasons-fun/HolidaySeasonsFun
    makeWrapper $out/share/holiday-seasons-fun/HolidaySeasonsFun $out/bin/holiday-seasons-fun \
      --chdir $out/share/holiday-seasons-fun \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath libs}
    install -m755 ${../tools/holiday-seasons-fun-reminders} $out/bin/holiday-seasons-fun-reminders
    patchShebangs $out/bin/holiday-seasons-fun-reminders
    install -m644 ${./holiday-seasons-fun.desktop} $out/share/applications/holiday-seasons-fun.desktop
    runHook postInstall
  '';
  meta = {
    description = "Talking calendar with reminders, and a game for every holiday";
    homepage = "https://github.com/sona-groop/holiday-seasons-fun";
    license = lib.licenses.agpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "holiday-seasons-fun";
  };
}
