{ config, lib, ... }:
let
  mkColmenaHive =
    metaConfig: nodes:
    # https://github.com/nix-community/colmena/blob/main/src/nix/hive/eval.nix
    with builtins; rec {
      __schema = "v0.5";
      inherit metaConfig nodes;

      toplevel = lib.mapAttrs (_: v: v.config.system.build.toplevel) nodes;
      deploymentConfig = lib.mapAttrs (_: v: v.config.deployment) nodes;
      deploymentConfigSelected = names: lib.filterAttrs (name: _: elem name names) deploymentConfig;
      evalSelected = names: lib.filterAttrs (name: _: elem name names) toplevel;
      evalSelectedDrvPaths = names: lib.mapAttrs (_: v: v.drvPath) (evalSelected names);
      introspect =
        f:
        f {
          inherit lib nodes;
          pkgs = (head (attrValues nodes)).pkgs;
        };
    };
in {
  # https://colmena.cli.rs/0.5/tutorial/flakes.html
  flake.colmenaHive = lib.optionalAttrs
    config.flamework.profiles.enableColmenaHive
    (mkColmenaHive
      {
        name = "hive";
        description = "A Colmena Hive";
        machinesFile = null;
        allowApplyAll = false;
      }
      config.flake.nixosConfigurations);
}
