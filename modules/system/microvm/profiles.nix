# Disposable microVM profiles. Each one is started with `vm-<name> [files...]`:
# the files are copied to /inbox in the guest and nothing survives shutdown.
# net = true gives the guest NAT access to the internet, with DNS from the host dnscrypt-proxy.
{
  # offline: inspect or run untrusted files
  shell = {
    net = false;
    vcpu = 1;
    mem = 512;
    packages = pkgs: with pkgs; [ file binutils strace python3 ];
  };

  # online: fetch and look at untrusted things
  net = {
    net = true;
    vcpu = 1;
    mem = 1024;
    packages = pkgs: with pkgs; [ curl wget git w3m ];
  };

  # online: build or run untrusted projects (npm install, make, pip)
  dev = {
    net = true;
    vcpu = 2;
    mem = 2048;
    packages = pkgs: with pkgs; [ git gcc gnumake python3 nodejs ];
  };
}
