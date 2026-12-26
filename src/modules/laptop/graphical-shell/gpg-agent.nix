{ HOME, ... }:
{
  home.file.".gnupg/gpg-agent.conf" = {
    text = "pinentry-program ${HOME}/.nix-profile/bin/pinentry";
  };
}
