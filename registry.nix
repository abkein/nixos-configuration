let
  home = "age1349d9ags7k4r9tpvzmtmrc4yrt3q2jd6myp2e0cg06tqt87qjp5qzc0nqe";
in
{
  users = {
    kein = {
      public-keys = {
        age = "age1yubikey1q02n4jegke9g9ntr7kcymns0pjpyqfllnr4k5tesa79az7mau8s2gfsnx92";
        ssh = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJF5/M+hRBcahbnuGK+iHB0obByeYzJxsKKRHpO7gxXP";
      };
    };
  };
  hosts = {
    jeta = {
      public-keys = {
        age = "age1tn9ljj02mvx0mfkw9fzlv8pjpvqpsv72f0darwytuq0ga2x4m5dq8vxk63";
        store = "jeta-1:Y2hPvmr9B/krpVcZ2ILBMBVibRVtnr334u5Jjuwo33Y=";
      };
    };
    yun = {
      public-keys = {
        age = "age17aearyq69n484l270x0hh8z7uczpyz57v972xfrwrtcayyfyvaqsrd3s66";
        store = null;
      };
    };
    topc = {
      public-keys = {
        age = "age13w5nafulskv8essaz57vk9skuclgryextddesdf5gtp9945rge7s854wc0";
        store = "topc-1:eEz1crbwgQmKJer418crLyNQWkeZx50eSsdBqCQMPv8=";
      };
    };
  };
  unused = [ home ];
}
