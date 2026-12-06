{ inputs, ... }:
{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages.rex-pack = pkgs.buildNpmPackage (finalAttrs: {
        pname = "rex-pack";
        version = "${(lib.importJSON "${inputs.rex-pack}/package.json").version}-${inputs.rex-pack.shortRev}";

        src = inputs.rex-pack;
        nodejs = pkgs.nodejs_26;
        npmDeps = pkgs.importNpmLock { npmRoot = inputs.rex-pack; };
        npmConfigHook = pkgs.importNpmLock.npmConfigHook;

        # Keep @anthropic-ai/claude-agent-sdk (optional peerDependency in devDependencies)
        # so Claude workers run via the structured Agent SDK rather than falling back to pane mode.
        dontNpmPrune = true;

        nativeBuildInputs = [ pkgs.makeBinaryWrapper ];

        postPatch = ''
          substituteInPlace libexec/claude-worker \
            --replace-fail /usr/bin/awk ${lib.getExe pkgs.gawk}
          substituteInPlace src/providers/claude-settings.ts \
            --replace-fail '"/usr/bin/git"' '"${lib.getExe pkgs.gitMinimal}"'
        ''
        + lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
          substituteInPlace src/sys/process.ts \
            --replace-fail '"/bin/ps"' '"${lib.getExe' pkgs.procps "ps"}"'
        '';

        postInstall = ''
          mkdir -p "$out/share/skills"
          cp -r "$out/lib/node_modules/rex-pack/skills/rex-pack" "$out/share/skills/rex-pack"
          wrapProgram "$out/bin/rex-pack" \
            --suffix PATH : "${
              lib.makeBinPath [
                pkgs.jq
                pkgs.gitMinimal
              ]
            }"
        '';

        passthru.skill = "${finalAttrs.finalPackage}/share/skills/rex-pack";

        meta = {
          description = "Orchestrate coding agent subagents in Rex panes";
          homepage = "https://github.com/boundsj/rex-pack";
          license = lib.licenses.mit;
          mainProgram = "rex-pack";
        };
      });
    };
}
