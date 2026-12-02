# hadolint is still omitted: its Haskell deps fail to build with GHC 9.12
# (Cabal-8010). dockerfile-language-server is Node and works again;
# docker-compose-language-service is Node too.
{ pkgs, ... }:
{
  packages = with pkgs; [
    docker-compose-language-service
    dockerfile-language-server
    # hadolint
  ];
}
