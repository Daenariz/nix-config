{
  config,
  outputs,
  ...
}:
{
  imports = [ outputs.nixosModules.donetick ];

  services.donetick = {
    enable = true;
    image = "docker.io/donetick/donetick:v0.1.91";
    dataDir = "/data/donetick";
    environmentFile = config.sops.templates."donetick-env".path;
    environment = {
      DONETICK_DISABLE_SIGNUP = "true";
    };
    reverseProxy = {
      enable = true;
      subdomain = "tick";
      forceSSL = false;
    };
  };
}
