# Docs settings that differ from the org defaults (flakeModules.docs).
_: {
  perSystem.docs = {
    repo = "nixos-cozystack"; # site_url https://nixos-cozystack.external.systems/
    settings = {
      site_name = "nixos-cozystack";
      nav = [
        {Home = "index.md";}
        {Design = "design.md";}
        {"Host requirements" = "host-requirements.md";}
        {Networking = "networking.md";}
        {Testing = "testing.md";}
        {Coverage = "coverage.md";}
        {Upstreaming = "upstreaming.md";}
        {Roadmap = "roadmap.md";}
      ];
    };
    slides.title = "Cozystack on NixOS";
  };
}
