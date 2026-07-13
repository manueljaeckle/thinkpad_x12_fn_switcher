{
  lib,
  stdenv,
  libusb1,
  udevSupport ? true,
}:
stdenv.mkDerivation (finalAttrs: {
  name = "thinkpad_x12_fn_switcher";
  src = lib.cleanSource ./.;

  buildInputs = [ libusb1 ];

  buildPhase = ''
    runHook preBuild
    $CC x12_fn_switcher.c -o x12_fn_switcher -I${libusb1.dev}/include/libusb-1.0 -lusb-1.0
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp x12_fn_switcher $out/bin/
  '' + lib.optionalString udevSupport ''
    mkdir -p $out/etc/udev/rules.d
    cat > $out/etc/udev/rules.d/99-thinkpad-fn.rules << 'UDEV'
ACTION=="add", ATTRS{idVendor}=="17ef", ATTRS{idProduct}=="60fe", RUN+="$out/bin/x12_fn_switcher"
UDEV
  '' + ''
    runHook postInstall
  '';

  meta = {
    mainProgram = "x12_fn_switcher";
    maintainers = [ lib.maintainers.lillecarl ];
    description = "Toggle Fn/Ctrl swap on ThinkPad X12 Detachable Keyboard";
    platforms = lib.platforms.linux;
    license = lib.licenses.unlicense;
  };
})
