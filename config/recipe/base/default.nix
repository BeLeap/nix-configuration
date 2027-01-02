{host, ...}: {
  system = [
    ({pkgs, ...}: {
      programs = {
        bash.enable = true;

        ssh = {
          knownHosts = {
            "github.com".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
          };
        };
      };

      environment.shells = [pkgs.bash pkgs.zsh];

      users.users."${host.usernameLower}" = {
        openssh.authorizedKeys.keys = [
          "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC3bnaT4TKT50kjBYz1HROC5hbQR4JVbSVSHQHg8jPIW/BB2J2r8PFwGH0CnniDcjX8yBWuPa6BFktgQ27ipFV8yzTAo52v6Wc10OX6BB2ezPJ6o234r4KNtPxlQUyIeroS6I88FgSlRpKWUMtS9wVksP3LC7vvAWrrBT4ZC90evQTSHU3P5VWXGLph5/fdcT5aeBH1RwKrkYoowTShD3vLk7FDGX309yh7RO84kWsU12FBLqeb5OWZ4uuQqEm8BZfSqdiDgSGi+8mWm/S1YfkCshTkK1JBxTxLYXT4Az+Pw95QDXNOJ3CDBHb2nSq5fBKcta3AhC+354ibSU1Z3uAI+Xk6GGbtQYDwGWclZ43ts4Q3vWjtMrbNrfAgO9WuMCHs0jXFYritMp2u4OpVH352QECgtnYmV8/xketZzvCbM12Kc/h1CBZMD4skTgv6zHc7MQXYTSbjQGueus/e/+/S55scX5O2/RIHTmWlLoQu7xx4j6he26BzYnKd3MbXtbhirc1i7zRrwRLyFSgv+DE7Nd5zUm/zCrkYgO1CXOBx0FgA93MjRMj0sBH+0u5qjDBaUoMXP6/pYQSft5UEUToA+nVsz+aEx34fPgr4VTMG2dvJOLrAoI7MJKa5VM7y1tBsMLFrfgkQvLsIt1CkorAd8X81XFwbBp7m+oBmzB7xfQ=="
        ];
      };

      time.timeZone = "Asia/Seoul";

      environment.systemPackages = with pkgs; [
        vim
        curl
        git
      ];
    })
  ];
  home = [
    (
      {pkgs, ...}: {
        home.packages = with pkgs; [
          qbittorrent
        ];

        programs.tealdeer = {
          enable = true;

          settings = {
            updates = {
              tls_backend = "rustls-with-native-roots";
            };
          };
        };
      }
    )
  ];
}
