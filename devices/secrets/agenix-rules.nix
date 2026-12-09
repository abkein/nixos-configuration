let
  kein = "age1yubikey1q02n4jegke9g9ntr7kcymns0pjpyqfllnr4k5tesa79az7mau8s2gfsnx92";
  jeta = "age1tn9ljj02mvx0mfkw9fzlv8pjpvqpsv72f0darwytuq0ga2x4m5dq8vxk63";
  topc = "age13w5nafulskv8essaz57vk9skuclgryextddesdf5gtp9945rge7s854wc0";
in
{
  "disk-samsung-9100-pro.age" = {
    publicKeys = [
      kein
      jeta
      topc
    ];
    armor = true;
  };
}
