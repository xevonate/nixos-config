{ ... }:
{
  users.users.root.hashedPassword = "!";

  users.users.xevonate = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "tor"
      "networkmanager"
    ];
    initialHashedPassword = "$y$j9T$2Igq.QWzBku4/O3zz/TN6.$LptMqM0qtanX9MULJ7YMxgUYLT5KhYWVnUURK/AsUrC";
  };
}
