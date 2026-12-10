{
  cask ? pkg,
  extra ? { },
  home ? [ ],
  name,
  pkg ? name,
}:
let
  llm = inputs': inputs'.llm-agents.packages;
in
{
  flake-file.inputs.llm-agents = {
    url = "github:numtide/llm-agents.nix";
    inputs.nixpkgs.autoFollow = false;
  };

  den.aspects.dev.${name} =
    (
      if pkg == null then
        { }
      else
        {
          provides.to-hosts.nixos = { inputs', ... }: {
            environment.systemPackages = [ (llm inputs').${pkg} ];
          };
        }
    )
    // (if cask == null then { } else { brew.casks = [ cask ]; })
    // (
      # omit homeManager block when empty
      if home == [ ] then
        { }
      else
        { homeManager = { inputs', ... }: { home.packages = map (p: (llm inputs').${p}) home; }; }
    )
    # additional attrset merged into aspect
    // extra;
}
