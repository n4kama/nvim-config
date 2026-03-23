{
  description = "LazyVim configuration for Neovim";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: {
    # Export the config directory path for use in other flakes
    configPath = self.outPath;
  };
}
