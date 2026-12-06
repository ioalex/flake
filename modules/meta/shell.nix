{
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShell {
        inputsFrom = [
          config.pre-commit.devShell
          config.treefmt.build.devShell
        ];
        packages = with pkgs; [
          prek
          nil
          just
          # sops
          # age
          # ssh-to-age
        ];
      };
    };
}
