let
  kein = "age1yubikey1q02n4jegke9g9ntr7kcymns0pjpyqfllnr4k5tesa79az7mau8s2gfsnx92";
  topc = "age13w5nafulskv8essaz57vk9skuclgryextddesdf5gtp9945rge7s854wc0";
in
builtins.mapAttrs
  (
    n: v:
    v
    // {
      armor = true;
      publicKeys = (v.publicKeys or [ ]) ++ [
        kein
        topc
      ];
    }
  )
  {
    "nix-access-tokens.conf.age" = {
      label = "nix-access-tokens";
    };
    "nix-netrc.age" = { };
    "store-sign.age" = { };
    "dnscrypt-doh.topc.age" = {
      label = "dnscrypt-doh";
    };
    "dnscrypt-web.topc.age" = {
      label = "dnscrypt-web";
    };
    "mineru-llm-api.token.age" = { };
    "mineru-huggingface.token.age" = { };
  }
