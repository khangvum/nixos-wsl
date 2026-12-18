{ username, dotfiles_path, ... }:

{
  services.openssh = {
    enable = true;

    # OpenSSH reads this local public-key file at runtime.
    authorizedKeysFiles = [ "${dotfiles_path}/secrets/ssh" ];

    # Restrict SSH access to this user and public-key authentication.
    settings = {
      AllowUsers = [ username ];
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}