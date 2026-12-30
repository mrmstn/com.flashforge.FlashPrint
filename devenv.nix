{ pkgs, config, ... }:

let
  appId = "com.flashforge.FlashPrint";
  manifest = "${appId}.json";
in
{
  packages = with pkgs; [
    appstream
    flatpak
    flatpak-builder
    jq
  ];

  # Separate installation, so building never touches the FlashPrint in use.
  # Not in devenv.state: `devenv test` starts with an empty one every time and
  # would download the SDK again.
  env.FLATPAK_USER_DIR = "${config.devenv.root}/.flatpak";

  scripts = {
    fp-build = {
      description = "Build the Flatpak and install it into the project's own installation";
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT"
        # Nix sets this to 1980, but Flatpak compares commit dates for updates
        unset SOURCE_DATE_EPOCH
        flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        flatpak-builder --user --install --install-deps-from=flathub \
          --default-branch=stable --force-clean --disable-rofiles-fuse \
          --repo=repo build ${manifest}
      '';
    };

    fp-test = {
      description = "Test the shim and check the installed package";
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT"
        sdk="$(jq -r '.sdk + "//" + ."runtime-version"' ${manifest})"
        flatpak run --user --filesystem="$DEVENV_ROOT" --command=sh "$sdk" \
          "$DEVENV_ROOT/tests/run.sh" "$DEVENV_ROOT/build/files/lib/ifaddrs-shim.so"

        libs="$(flatpak run --user --env=LD_LIBRARY_PATH=/app/extra/lib --command=ldd \
          ${appId}//stable /app/extra/share/FlashPrint5/FlashPrint)"
        if grep 'not found' <<< "$libs"; then
          echo "FAIL: FlashPrint is missing libraries"
          exit 1
        fi
        echo "PASS FlashPrint finds all libraries"
      '';
    };

    fp-bundle = {
      description = "Export the build as an installable FlashPrint.flatpak";
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT"
        flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo \
          repo FlashPrint.flatpak ${appId} stable
      '';
    };

    fp-run = {
      description = "Run the FlashPrint built here";
      exec = ''exec flatpak run --user ${appId}//stable "$@"'';
    };
  };

  # `devenv test`, also used by CI
  enterTest = ''
    fp-build
    fp-test
  '';
}
