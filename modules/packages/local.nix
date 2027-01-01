{ ... }:

{
  # Hand-packaged apps (see ../../packages), reachable as pkgs.local.<name>.
  flake.overlays.local = final: prev: {
    # nixpkgs' khal sets sphinxBuilders as a list; with structuredAttrs that
    # becomes a bash array and sphinx-hook only sees "html", so the declared
    # "man" output is never produced. A plain string survives as one word list.
    khal = prev.khal.overrideAttrs { sphinxBuilders = "html man"; };

    # Upstream's project is named streamdeck-linux-gui and its v4.1.4 tag still
    # says 4.1.3 in pyproject.toml, so nixpkgs' metadata check rejects both the
    # name and the version. Drop this once nixpkgs' package passes the check.
    streamdeck-ui = prev.streamdeck-ui.overrideAttrs { dontCheckPythonMetadata = true; };

    # For some accounts Apple refuses the first sign-in request to iCloud with -900007 and accepts a
    # second one; rclone 1.76.1 stops at the first. icloudpd fixed the same in its issue 1499.
    # Drop this once rclone retries by itself.
    rclone = prev.rclone.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ../../packages/rclone-icloud-signin-retry.patch ];
    });

    local = {
      claude-desktop = final.callPackage ../../packages/claude-desktop.nix { };
    };
  };
}
