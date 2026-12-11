let
  kein = "age1yubikey1q02n4jegke9g9ntr7kcymns0pjpyqfllnr4k5tesa79az7mau8s2gfsnx92";
  yun = "age17aearyq69n484l270x0hh8z7uczpyz57v972xfrwrtcayyfyvaqsrd3s66";
in
builtins.mapAttrs
  (
    n: v:
    v
    // {
      armor = true;
      publicKeys = (v.publicKeys or [ ]) ++ [
        kein
        yun
      ];
    }
  )
  {
    "nix-access-tokens.conf.age" = {
      label = "nix-access-tokens";
    };
    "nix-netrc.age" = { };
  }
