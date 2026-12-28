{ lib, ... }:
let
  confs = builtins.fromJSON (builtins.readFile ../../shadow/xray.json);
  outbounds_raw = lib.flatten (map (conf: conf.outbounds) confs);
  filtered_raw = lib.filter (outbound: (outbound.protocol == "vless")) outbounds_raw;
  fixed = map (
    outbound:
    let
      settings = builtins.elemAt outbound.settings.vnext 0;
      new-settings = (removeAttrs settings [ "users" ]) // (builtins.elemAt settings.users 0);
    in
    if ((builtins.length outbound.settings.vnext) > 1) then
      throw "Outbound ${outbound.tag} has more than 1 `vnext` objects: ${toString (builtins.length outbound.settings.vnext)}"
    else
      (outbound // { settings = new-settings; })
  ) filtered_raw;
  filtered = lib.filter (
    outbound:
    ((builtins.match "^proxy-.{8}$" outbound.tag) == null)
    && ((builtins.match "^ir-.*$" outbound.settings.address) == null)
    && ((builtins.match "^ru-.*$" outbound.settings.address) == null)
  ) fixed;
  unique = lib.attrValues (
    lib.listToAttrs (
      map (
        outbound:
        let
          tag = "${outbound.settings.address}-${toString outbound.settings.port}";
        in
        {
          name = tag;
          value = outbound // {
            tag = "ussr-" + tag;
          };
        }
      ) filtered
    )
  );
in
{
  services.xray.settings.outbounds = [
    {
      tag = "fragment";
      protocol = "freedom";
      settings = {
        userLevel = 0;
        fragment = {
          length = "80-250";
          interval = "10-100";
          packets = "tlshello";
        };
      };
    }
    {
      tag = "direct";
      protocol = "freedom";
    }
    {
      tag = "block";
      protocol = "blackhole";
    }
    {
      tag = "httpblock";
      protocol = "blackhole";
      settings = {
        responce = {
          type = "http";
        };
      };
    }
  ]
  ++ unique;
}
