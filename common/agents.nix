{ pkgs, lib, inputs, unstable-pkgs, ... }:

let
  # Workaround: agent-sandbox commit 393fd15 blacklists emSign roots that
  # Mozilla already dropped from certdata.txt, causing buildcatrust to fail.
  raw-agent-sandbox = inputs.agent-sandbox.packages.${pkgs.stdenv.hostPlatform.system}.default;
  agent-sandbox = raw-agent-sandbox.override (orig: {
    pkgs = orig.pkgs.extend (final: prev: {
      # Use the host's podman: podman 6 from unstable can't read the
      # /etc/containers config written by the stable NixOS module (it honors
      # the rootful graphroot and rejects v1 registries.conf).
      podman = pkgs.podman;
      # Use nixpkgs' binary-cached opencode instead: agent-sandbox pins
      # upstream opencode v2.0.22, whose node_modules FOD fails to build with
      # bun >= 1.4.4 ("failed applying patch ... @silvia-odwyer/photon-node").
      # Taken from unstable-small so every host gets the same, current version
      # (26.05's opencode is older than agent-sandbox's pin).
      opencode = unstable-pkgs.opencode;
      codex =
        if lib.functionArgs prev.codex.override ? libz
        then prev.codex.override { libz = final.zlib; }
        else prev.codex;
      cacert = prev.cacert // {
        override = args: prev.cacert.override (
          let origArgs = if builtins.isFunction args then args prev.cacert else args;
          in origArgs // {
            blacklist = builtins.filter (name: !builtins.elem name [
              "emSign ECC Root CA - G3"
              "emSign Root CA - C1"
              "emSign ECC Root CA - C3"
            ]) (origArgs.blacklist or []);
          }
        );
      };
    });
  });
  agent-codespace = inputs.agent-codespace.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  # AI coding agent CLIs, kept fresh from nixos-unstable-small.
  nixpkgs.overlays = [
    (final: prev: {
      claude-code = unstable-pkgs.claude-code;
      pi-coding-agent = unstable-pkgs.pi-coding-agent;
      antigravity-cli = unstable-pkgs.antigravity-cli;
      github-copilot-cli = unstable-pkgs.github-copilot-cli;
      agentsview = unstable-pkgs.callPackage (inputs.teepkgs + "/pkgs/agentsview") { };
    })
  ];

  environment.systemPackages = with pkgs; [
    agent-codespace
    agent-sandbox
    antigravity-cli
    claude-code
    github-copilot-cli
  ];
}
