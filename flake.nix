{
  nixConfig.allow-import-from-derivation = false;

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports =
        (inputs.import-dir ./flake { collect = true; })._all
        ++ (inputs.import-dir ./hosts { collect = true; })._all
        ++ (inputs.import-dir ./modules { collect = true; })._all
        ++ (inputs.import-dir ./nixvim { collect = true; })._all
        ++ (inputs.import-dir ./packages { collect = true; })._all
        ++ (inputs.import-dir ./profiles { collect = true; })._all
        ++ (inputs.import-dir ./shells { collect = true; })._all
        ++ (inputs.import-dir ./services { collect = true; })._all;
    };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixarr = {
      url = "github:nix-media-server/nixarr";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-dir = {
      url = "path:./import-dir";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    systems = {
      url = "path:./flake.systems.nix";
      flake = false;
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.systems.follows = "systems";
    };
    nvim-99 = {
      url = "github:ThePrimeagen/99";
      flake = false;
    };
    nvim-osc7577 = {
      url = "github:jeffrom/nvim-osc7577";
      flake = false;
    };
    pi-bifrost-provider = {
      url = "github:lxdlam/pi-bifrost-provider";
      flake = false;
    };
    pi-compact-tools = {
      url = "github:nedleeds/pi-compact-tools";
      flake = false;
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.systems.follows = "systems";
      inputs.nur.follows = "nur";
    };
    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-alien = {
      url = "github:thiagokokada/nix-alien";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-index-database.follows = "nix-index-database";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.utils.inputs.systems.follows = "systems";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    jj-starship = {
      url = "github:dmmulroy/jj-starship";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.inputs.systems.follows = "systems";
    };
    gitoui = {
      url = "github:NayJi7/gitoui";
      flake = false;
    };
    monaco = {
      url = "github:thep0y/monaco-nerd-font";
      flake = false;
    };
    cloudflare-ips = {
      url = "https://api.cloudflare.com/client/v4/ips";
      flake = false;
    };
    NixVirt = {
      url = "https://flakehub.com/f/AshleyYakeley/NixVirt/*.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # no nixpkgs follows so cache.numtide.com hits
    llm-agents.url = "github:numtide/llm-agents.nix";
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex-pack = {
      url = "github:boundsj/rex-pack";
      flake = false;
    };
    session-migrate = {
      url = "github:xhluca/session-migrate";
      flake = false;
    };
    codex-web = {
      url = "github:0xcaff/codex-web";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
      inputs.flake-utils.inputs.systems.follows = "systems";
    };
    claude-code-wakatime = {
      url = "github:wakatime/claude-code-wakatime";
      flake = false;
    };
    codex-cli-wakatime = {
      url = "github:wakatime/codex-cli-wakatime";
      flake = false;
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-apple-container = {
      url = "github:halfwhey/nix-apple-container";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    homebrew-orca = {
      url = "github:stablyai/homebrew-orca";
      flake = false;
    };
    system-manager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.userborn.inputs.systems.follows = "systems";
      inputs.userborn.inputs.flake-parts.follows = "flake-parts";
    };
    zsh-bench = {
      url = "github:romkatv/zsh-bench";
      flake = false;
    };
    zig2nix = {
      url = "github:Cloudef/zig2nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.inputs.systems.follows = "systems";
    };
    zig-flake = {
      url = "github:silversquirl/zig-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zls = {
      url = "github:zigtools/zls";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.zig-flake.follows = "zig-flake";
    };
  };

}
